'use strict';

const {
  DOWNLOAD_URL,
  SUPPORT_URL,
  queryDictations,
  getLatestDictation,
  mergeCustomWords,
  extractNoteTerms,
  escapeHtml
} = require('./yap-local');

const MENU_TOOLS = 'tools';
const TOOLBAR_EDITOR = 'editorToolbar';

function renderPanelHtml(state) {
  const query = state.query || '';
  const status = state.status || '';
  const items = state.items || [];
  const foundDb = Boolean(state.foundDb);

  let listHtml = '';
  if (!foundDb) {
    listHtml = `
      <div class="yap-empty">
        <p><strong>No local Yap dictation history found yet.</strong></p>
        <p>Install Yap on your Mac or Windows PC to dictate 100% offline in 25+ languages with zero cloud uploads.</p>
        <p><a href="${DOWNLOAD_URL}">Download Yap (Mac &amp; Windows)</a></p>
      </div>`;
  } else if (!items.length) {
    listHtml = `<div class="yap-empty">No matching dictations found.</div>`;
  } else {
    listHtml = items.map((item, idx) => `
      <div class="yap-item">
        <div class="yap-text">${escapeHtml(item.text)}</div>
        <div class="yap-meta">
          <span>${escapeHtml(item.createdAt || '')}</span>
          <div class="yap-actions">
            <button type="button" data-action="insert" data-index="${idx}">Insert</button>
            <button type="button" data-action="copy" data-index="${idx}">Copy</button>
          </div>
        </div>
      </div>`).join('');
  }

  return `
    <style>
      .yap-root { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; padding: 12px; color: var(--joplin-color, #1f2328); background: var(--joplin-background-color, #ffffff); font-size: 13px; line-height: 1.45; }
      .yap-head { display: flex; align-items: center; justify-content: space-between; margin-bottom: 10px; gap: 8px; }
      .yap-title { font-weight: 600; font-size: 14px; margin: 0; }
      .yap-btn-row { display: flex; flex-wrap: wrap; gap: 6px; margin-bottom: 10px; }
      .yap-root button { border: 1px solid rgba(128,128,128,0.35); background: transparent; color: inherit; border-radius: 6px; padding: 5px 9px; cursor: pointer; font-size: 12px; }
      .yap-root button:hover { background: rgba(128,128,128,0.12); }
      .yap-search { width: 100%; box-sizing: border-box; padding: 7px 9px; border-radius: 6px; border: 1px solid rgba(128,128,128,0.35); background: transparent; color: inherit; margin-bottom: 10px; font-size: 13px; }
      .yap-status { font-size: 12px; padding: 6px 8px; border-radius: 6px; background: rgba(128,128,128,0.1); margin-bottom: 10px; }
      .yap-item { border: 1px solid rgba(128,128,128,0.22); border-radius: 8px; padding: 9px; margin-bottom: 8px; }
      .yap-text { white-space: pre-wrap; word-break: break-word; margin-bottom: 6px; }
      .yap-meta { display: flex; align-items: center; justify-content: space-between; gap: 8px; font-size: 11px; opacity: 0.8; }
      .yap-actions { display: flex; gap: 6px; }
      .yap-empty { padding: 12px; border: 1px solid rgba(128,128,128,0.22); border-radius: 8px; }
      .yap-footer { margin-top: 12px; padding-top: 10px; border-top: 1px solid rgba(128,128,128,0.2); font-size: 11px; opacity: 0.85; display: flex; justify-content: space-between; gap: 8px; flex-wrap: wrap; }
      .yap-footer a { color: inherit; }
    </style>
    <div class="yap-root">
      <div class="yap-head">
        <h3 class="yap-title">Yap Offline Dictation</h3>
        <button type="button" data-action="refresh">Refresh</button>
      </div>
      <div class="yap-btn-row">
        <button type="button" data-action="insertLatest">Insert Latest</button>
        <button type="button" data-action="syncWords">Sync Note Terms</button>
      </div>
      <input class="yap-search" id="yapSearchInput" type="search" value="${escapeHtml(query)}" placeholder="Search local Yap dictations..." />
      ${status ? `<div class="yap-status">${escapeHtml(status)}</div>` : ''}
      <div class="yap-list">${listHtml}</div>
      <div class="yap-footer">
        <a href="${DOWNLOAD_URL}">Get Yap for Mac &amp; Windows</a>
        <a href="${SUPPORT_URL}">Support</a>
      </div>
    </div>
    <script>
      (function () {
        var input = document.getElementById('yapSearchInput');
        if (input) {
          var timer = null;
          input.addEventListener('input', function () {
            clearTimeout(timer);
            timer = setTimeout(function () {
              webviewApi.postMessage({ name: 'search', query: input.value });
            }, 220);
          });
        }
        document.addEventListener('click', function (ev) {
          var btn = ev.target && ev.target.closest ? ev.target.closest('button[data-action]') : null;
          if (!btn) return;
          webviewApi.postMessage({
            name: btn.getAttribute('data-action'),
            index: btn.getAttribute('data-index') ? Number(btn.getAttribute('data-index')) : undefined
          });
        });
      })();
    </script>`;
}

function registerYapPlugin(joplinApi, options = {}) {
  joplinApi.plugins.register({
    onStart: async function () {
      const panel = await joplinApi.views.panels.create('yapOfflineDictationPanel');
      let currentQuery = '';
      let currentItems = [];
      let currentFoundDb = false;

      async function notify(message) {
        if (joplinApi.views.dialogs && joplinApi.views.dialogs.showToast) {
          await joplinApi.views.dialogs.showToast({ message });
        }
      }

      async function refreshPanel(statusMessage = '') {
        const result = queryDictations(currentQuery, 25, options);
        currentFoundDb = result.foundDb;
        currentItems = result.items;
        await joplinApi.views.panels.setHtml(
          panel,
          renderPanelHtml({
            query: currentQuery,
            items: currentItems,
            foundDb: currentFoundDb,
            status: statusMessage
          })
        );
      }

      async function insertLatest() {
        const res = getLatestDictation(options);
        if (!res.foundDb) {
          const msg = 'Yap local dictation history not found. Install Yap from yapapp.cc/download.';
          await notify(msg);
          await refreshPanel(msg);
          return false;
        }
        if (!res.latest) {
          const msg = 'No Yap dictations recorded yet.';
          await notify(msg);
          await refreshPanel(msg);
          return false;
        }
        await joplinApi.commands.execute('insertText', res.latest.text);
        await refreshPanel('Inserted latest Yap dictation.');
        return true;
      }

      async function syncActiveNoteTerms() {
        const note = await joplinApi.workspace.selectedNote();
        if (!note) {
          const msg = 'Select a note first to sync its terms to Yap Custom Words.';
          await notify(msg);
          await refreshPanel(msg);
          return { added: [], total: 0 };
        }
        let tags = [];
        try {
          const tagRes = await joplinApi.data.get(['notes', note.id, 'tags']);
          tags = (tagRes && tagRes.items) || [];
        } catch (_) {
          tags = [];
        }
        const terms = extractNoteTerms(note.title || '', note.body || '', tags);
        const result = mergeCustomWords(terms, options);
        const msg = result.added.length
          ? `Added ${result.added.length} Custom Words to Yap (${result.total} total).`
          : `All ${terms.length} extracted note terms are already in Yap Custom Words (${result.total} total).`;
        await notify(msg);
        await refreshPanel(msg);
        return result;
      }

      async function addSelectedTextWord() {
        let selected = '';
        try {
          selected = String((await joplinApi.commands.execute('selectedText')) || '').trim();
        } catch (_) {
          selected = '';
        }
        if (!selected) {
          const msg = 'Highlight a word or phrase in your note first.';
          await notify(msg);
          await refreshPanel(msg);
          return { added: [], total: 0 };
        }
        const result = mergeCustomWords([selected], options);
        const msg = result.added.length
          ? `Saved "${result.added[0]}" to Yap Custom Words (${result.total} total).`
          : `"${selected}" is already in Yap Custom Words.`;
        await notify(msg);
        await refreshPanel(msg);
        return result;
      }

      await joplinApi.commands.register({
        name: 'yapInsertLatestDictation',
        label: 'Yap: Insert Latest Offline Dictation',
        iconName: 'fas fa-microphone',
        execute: insertLatest
      });

      await joplinApi.commands.register({
        name: 'yapTogglePanel',
        label: 'Yap: Toggle Offline Dictation Panel',
        iconName: 'fas fa-comment-dots',
        execute: async () => {
          const visible = await joplinApi.views.panels.visible(panel);
          await joplinApi.views.panels.show(panel, !visible);
          if (!visible) {
            await refreshPanel();
          }
        }
      });

      await joplinApi.commands.register({
        name: 'yapSyncNoteTerms',
        label: 'Yap: Sync Note Terms to Custom Words',
        iconName: 'fas fa-book',
        execute: syncActiveNoteTerms
      });

      await joplinApi.commands.register({
        name: 'yapAddSelectedWord',
        label: 'Yap: Add Selected Text to Custom Words',
        iconName: 'fas fa-plus',
        execute: addSelectedTextWord
      });

      await joplinApi.views.toolbarButtons.create(
        'yapInsertLatestBtn',
        'yapInsertLatestDictation',
        TOOLBAR_EDITOR
      );
      await joplinApi.views.toolbarButtons.create(
        'yapTogglePanelBtn',
        'yapTogglePanel',
        TOOLBAR_EDITOR
      );

      await joplinApi.views.menuItems.create('yapMenuInsertLatest', 'yapInsertLatestDictation', MENU_TOOLS);
      await joplinApi.views.menuItems.create('yapMenuTogglePanel', 'yapTogglePanel', MENU_TOOLS);
      await joplinApi.views.menuItems.create('yapMenuSyncTerms', 'yapSyncNoteTerms', MENU_TOOLS);
      await joplinApi.views.menuItems.create('yapMenuAddWord', 'yapAddSelectedWord', MENU_TOOLS);

      await joplinApi.views.panels.onMessage(panel, async (msg) => {
        if (!msg || typeof msg !== 'object') return;
        if (msg.name === 'search') {
          currentQuery = String(msg.query || '');
          await refreshPanel();
        } else if (msg.name === 'refresh') {
          await refreshPanel('Refreshed local Yap history.');
        } else if (msg.name === 'insertLatest') {
          await insertLatest();
        } else if (msg.name === 'syncWords') {
          await syncActiveNoteTerms();
        } else if (msg.name === 'insert') {
          const item = currentItems[msg.index];
          if (item) {
            await joplinApi.commands.execute('insertText', item.text);
            await refreshPanel('Inserted dictation into note.');
          }
        } else if (msg.name === 'copy') {
          const item = currentItems[msg.index];
          if (item && joplinApi.clipboard && joplinApi.clipboard.writeText) {
            await joplinApi.clipboard.writeText(item.text);
            await refreshPanel('Copied dictation to clipboard.');
          }
        }
      });

      await refreshPanel();
    }
  });
}

if (typeof joplin !== 'undefined' && joplin && joplin.plugins) {
  registerYapPlugin(joplin);
}

module.exports = {
  registerYapPlugin,
  renderPanelHtml
};
