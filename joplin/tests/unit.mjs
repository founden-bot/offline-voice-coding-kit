import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const require = createRequire(import.meta.url);
const root = path.dirname(path.dirname(fileURLToPath(import.meta.url)));

const yapLocal = require(path.join(root, 'src', 'yap-local.js'));
const pluginMod = require(path.join(root, 'src', 'index.js'));

const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'yap-joplin-test-'));

try {
  // 1. Create a real temporary SQLite history DB
  const dbDir = path.join(tmp, 'dictation-history');
  fs.mkdirSync(dbDir, { recursive: true });
  const dbPath = path.join(dbDir, 'history.sqlite');
  execFileSync('sqlite3', [
    dbPath,
    `CREATE TABLE dictations (id INTEGER PRIMARY KEY, text TEXT, created_at TEXT);
     INSERT INTO dictations (text, created_at) VALUES
       ('Patient presents with atrial fibrillation and prescribed apixaban.', '2026-12-29T18:00:00Z'),
       ('Draft motion for summary judgment in Delaware Chancery Court.', '2026-12-29T19:30:00Z');`
  ]);

  // 2. Test queryDictations + getLatestDictation
  const latest = yapLocal.getLatestDictation({ dbPath });
  assert.equal(latest.foundDb, true);
  assert.equal(latest.latest.text, 'Draft motion for summary judgment in Delaware Chancery Court.');

  const filtered = yapLocal.queryDictations('apixaban', 10, { dbPath });
  assert.equal(filtered.items.length, 1);
  assert.match(filtered.items[0].text, /atrial fibrillation/);

  // 3. Test extractNoteTerms
  const terms = yapLocal.extractNoteTerms(
    'Cardiology Consult',
    '## Atrial Fibrillation\nStart **apixaban** and monitor `ECG_QTC` with HIPAA-compliant notes.',
    [{ title: 'cardiology' }]
  );
  assert.ok(terms.includes('cardiology'));
  assert.ok(terms.includes('Atrial Fibrillation'));
  assert.ok(terms.includes('apixaban'));
  assert.ok(terms.includes('ECG_QTC'));
  assert.ok(terms.includes('HIPAA-compliant'));

  // 4. Test atomic Custom Words merge & deduplication & permissions
  const wordsPath = path.join(tmp, 'custom-words.json');
  const first = yapLocal.mergeCustomWords(['apixaban', 'HIPAA', 'apixaban'], { wordsPath });
  assert.deepEqual(first.added, ['apixaban', 'HIPAA']);
  assert.equal(first.total, 2);

  const second = yapLocal.mergeCustomWords(['Apixaban', 'Chancery'], { wordsPath });
  assert.deepEqual(second.added, ['Chancery']);
  assert.equal(second.total, 3);
  const mode = fs.statSync(wordsPath).mode & 0o777;
  assert.equal(mode, 0o600);

  // 5. Simulate full Joplin plugin lifecycle
  const registeredCommands = new Map();
  const insertedTexts = [];
  const copiedTexts = [];
  let panelHtml = '';
  let panelHandler = null;
  let onStartFn = null;

  const mockJoplin = {
    plugins: {
      register: ({ onStart }) => { onStartFn = onStart; }
    },
    commands: {
      register: async (cmd) => { registeredCommands.set(cmd.name, cmd); },
      execute: async (name, arg) => {
        if (name === 'insertText') insertedTexts.push(arg);
        if (name === 'selectedText') return 'Metoprolol';
      }
    },
    workspace: {
      selectedNote: async () => ({
        id: 'note-1',
        title: 'Clinic Notes',
        body: 'Prescribed **Eliquis** for `AFib`.'
      })
    },
    data: {
      get: async () => ({ items: [{ title: 'cardiology' }] })
    },
    clipboard: {
      writeText: async (txt) => copiedTexts.push(txt)
    },
    views: {
      toolbarButtons: { create: async () => {} },
      menuItems: { create: async () => {} },
      dialogs: { showToast: async () => {} },
      panels: {
        create: async () => 'panel-1',
        setHtml: async (_id, html) => { panelHtml = html; },
        visible: async () => true,
        show: async () => {},
        onMessage: async (_id, fn) => { panelHandler = fn; }
      }
    }
  };

  pluginMod.registerYapPlugin(mockJoplin, { dbPath, wordsPath });
  assert.ok(onStartFn);
  await onStartFn();

  assert.ok(registeredCommands.has('yapInsertLatestDictation'));
  assert.ok(registeredCommands.has('yapTogglePanel'));
  assert.ok(registeredCommands.has('yapSyncNoteTerms'));
  assert.ok(registeredCommands.has('yapAddSelectedWord'));
  assert.match(panelHtml, /Delaware Chancery Court/);

  await registeredCommands.get('yapInsertLatestDictation').execute();
  assert.equal(insertedTexts[0], 'Draft motion for summary judgment in Delaware Chancery Court.');

  await registeredCommands.get('yapSyncNoteTerms').execute();
  await registeredCommands.get('yapAddSelectedWord').execute();
  const savedWords = JSON.parse(fs.readFileSync(wordsPath, 'utf8')).words;
  assert.ok(savedWords.includes('Eliquis'));
  assert.ok(savedWords.includes('AFib'));
  assert.ok(savedWords.includes('Metoprolol'));

  await panelHandler({ name: 'copy', index: 0 });
  assert.equal(copiedTexts[0], 'Draft motion for summary judgment in Delaware Chancery Court.');

  // 6. Validate publish/cc.yapapp.joplin.jpl and .json
  const jplPath = path.join(root, 'publish', 'cc.yapapp.joplin.jpl');
  const pubJsonPath = path.join(root, 'publish', 'cc.yapapp.joplin.json');
  assert.ok(fs.existsSync(jplPath), 'publish/cc.yapapp.joplin.jpl must exist');
  assert.ok(fs.existsSync(pubJsonPath), 'publish/cc.yapapp.joplin.json must exist');

  const tarList = execFileSync('tar', ['-tf', jplPath], { encoding: 'utf8' }).trim().split('\n');
  for (const reqFile of ['manifest.json', 'index.js', 'yap-local.js', 'icons/icon-16.png', 'icons/icon-32.png', 'icons/icon-48.png', 'icons/icon-128.png']) {
    assert.ok(tarList.includes(reqFile), `Missing ${reqFile} in .jpl`);
  }

  console.log('ALL JOPLIN PLUGIN TESTS PASSED (6/6 assertions)');
} finally {
  fs.rmSync(tmp, { recursive: true, force: true });
}
