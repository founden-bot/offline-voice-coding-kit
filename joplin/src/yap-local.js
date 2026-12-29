'use strict';

const fs = require('fs');
const os = require('os');
const path = require('path');
const { execFileSync } = require('child_process');

const DOWNLOAD_URL = 'https://yapapp.cc/download?utm_source=joplin-plugin&utm_medium=store&utm_campaign=joplin-dictation';
const SUPPORT_URL = 'https://yapapp.cc/support';

const STOP_WORDS = new Set([
  'the', 'and', 'for', 'with', 'that', 'this', 'from', 'have', 'your', 'into',
  'about', 'notes', 'note', 'todo', 'done', 'true', 'false', 'null', 'none',
  'http', 'https', 'www', 'com', 'org', 'net', 'summary', 'overview', 'date',
  'title', 'section', 'chapter', 'table', 'list', 'item', 'items', 'status',
  'draft', 'final', 'update', 'updated', 'created', 'meeting', 'project'
]);

function candidateDataDirs(env = process.env, platform = process.platform, homeDir = os.homedir()) {
  const dirs = [];
  if (env.YAP_DATA_DIR) {
    dirs.push(env.YAP_DATA_DIR);
  }
  if (platform === 'darwin') {
    dirs.push(
      path.join(homeDir, 'Library', 'Application Support', 'Yap'),
      path.join(homeDir, 'Library', 'Group Containers', 'group.cc.yapapp.yap', 'Library', 'Application Support', 'Yap'),
      path.join(homeDir, 'Library', 'Containers', 'cc.yapapp.yap', 'Data', 'Library', 'Application Support', 'Yap'),
      path.join(homeDir, 'Library', 'Application Support', 'Yap Setapp')
    );
  } else if (platform === 'win32') {
    const appData = env.APPDATA || path.join(homeDir, 'AppData', 'Roaming');
    const localAppData = env.LOCALAPPDATA || path.join(homeDir, 'AppData', 'Local');
    dirs.push(path.join(appData, 'Yap'));
    const pkgDir = path.join(localAppData, 'Packages');
    try {
      if (fs.existsSync(pkgDir)) {
        for (const entry of fs.readdirSync(pkgDir)) {
          if (/yap/i.test(entry)) {
            dirs.push(path.join(pkgDir, entry, 'LocalCache', 'Roaming', 'Yap'));
          }
        }
      }
    } catch (_) {
      // Ignore permission errors scanning Windows Packages directory.
    }
  } else {
    const xdg = env.XDG_CONFIG_HOME || path.join(homeDir, '.config');
    dirs.push(path.join(xdg, 'Yap'), path.join(homeDir, '.yap'));
  }
  return Array.from(new Set(dirs));
}

function findHistoryDb(options = {}) {
  if (options.dbPath && fs.existsSync(options.dbPath)) {
    return options.dbPath;
  }
  const dirs = candidateDataDirs(options.env, options.platform, options.homeDir);
  const candidates = [];
  for (const dir of dirs) {
    const p = path.join(dir, 'dictation-history', 'history.sqlite');
    try {
      if (fs.existsSync(p)) {
        const st = fs.statSync(p);
        candidates.push({ path: p, mtimeMs: st.mtimeMs });
      }
    } catch (_) {
      // Ignore unreadable paths.
    }
  }
  candidates.sort((a, b) => b.mtimeMs - a.mtimeMs);
  return candidates.length ? candidates[0].path : null;
}

function findCustomWordsPath(options = {}) {
  if (options.wordsPath) {
    return options.wordsPath;
  }
  const dirs = candidateDataDirs(options.env, options.platform, options.homeDir);
  for (const dir of dirs) {
    const p = path.join(dir, 'custom-words.json');
    if (fs.existsSync(p)) {
      return p;
    }
  }
  for (const dir of dirs) {
    if (fs.existsSync(dir)) {
      return path.join(dir, 'custom-words.json');
    }
  }
  return path.join(dirs[0], 'custom-words.json');
}

function runSqliteJson(dbPath, sql) {
  // Prefer Node's built-in sqlite (Node 22.5+) when available; fall back to sqlite3 CLI.
  try {
    const { DatabaseSync } = require('node:sqlite');
    const db = new DatabaseSync(dbPath, { readOnly: true });
    try {
      const stmt = db.prepare(sql);
      return stmt.all();
    } finally {
      db.close();
    }
  } catch (_) {
    // Fallback to sqlite3 command-line tool (preinstalled on macOS, optional on Windows/Linux).
  }
  try {
    const out = execFileSync('sqlite3', ['-readonly', '-json', dbPath, sql], {
      encoding: 'utf8',
      timeout: 5000,
      maxBuffer: 4 * 1024 * 1024
    });
    const trimmed = (out || '').trim();
    return trimmed ? JSON.parse(trimmed) : [];
  } catch (_) {
    return [];
  }
}

function queryDictations(query = '', limit = 30, options = {}) {
  const dbPath = findHistoryDb(options);
  if (!dbPath) {
    return { foundDb: false, dbPath: null, items: [] };
  }
  const safeLimit = Math.max(1, Math.min(200, Number(limit) || 30));
  const tables = runSqliteJson(dbPath, "SELECT name FROM sqlite_master WHERE type='table';");
  const tableNames = new Set(tables.map((t) => String(t.name || '').toLowerCase()));
  const table = tableNames.has('dictations') ? 'dictations' : (tableNames.has('history') ? 'history' : null);
  if (!table) {
    return { foundDb: true, dbPath, items: [] };
  }
  const colsInfo = runSqliteJson(dbPath, `PRAGMA table_info(${table});`);
  const cols = new Set(colsInfo.map((c) => String(c.name || '').toLowerCase()));
  const textCol = cols.has('text') ? 'text' : (cols.has('transcript') ? 'transcript' : null);
  if (!textCol) {
    return { foundDb: true, dbPath, items: [] };
  }
  const tsCol = cols.has('created_at') ? 'created_at' : (cols.has('timestamp') ? 'timestamp' : 'rowid');
  const idCol = cols.has('id') ? 'id' : 'rowid';
  const rows = runSqliteJson(
    dbPath,
    `SELECT ${idCol} AS id, ${textCol} AS text, ${tsCol} AS created_at FROM ${table} WHERE ${textCol} IS NOT NULL AND TRIM(${textCol}) != '' ORDER BY ${tsCol} DESC LIMIT 500;`
  );
  const needle = String(query || '').trim().toLowerCase();
  const filtered = needle
    ? rows.filter((r) => String(r.text || '').toLowerCase().includes(needle))
    : rows;
  return {
    foundDb: true,
    dbPath,
    items: filtered.slice(0, safeLimit).map((r) => ({
      id: String(r.id ?? ''),
      text: String(r.text || '').trim(),
      createdAt: String(r.created_at ?? '')
    }))
  };
}

function getLatestDictation(options = {}) {
  const res = queryDictations('', 1, options);
  return {
    foundDb: res.foundDb,
    dbPath: res.dbPath,
    latest: res.items.length ? res.items[0] : null
  };
}

function readCustomWordsFile(wordsPath) {
  if (!fs.existsSync(wordsPath)) {
    return { words: [], raw: null };
  }
  const raw = JSON.parse(fs.readFileSync(wordsPath, 'utf8'));
  if (Array.isArray(raw)) {
    return { words: raw.map((w) => String(w).trim()).filter(Boolean), raw };
  }
  if (raw && typeof raw === 'object' && Array.isArray(raw.words)) {
    return { words: raw.words.map((w) => String(w).trim()).filter(Boolean), raw };
  }
  return { words: [], raw };
}

function mergeCustomWords(newWords, options = {}) {
  const wordsPath = findCustomWordsPath(options);
  const dir = path.dirname(wordsPath);
  fs.mkdirSync(dir, { recursive: true });
  const existing = readCustomWordsFile(wordsPath);
  const seen = new Set(existing.words.map((w) => w.toLowerCase()));
  const added = [];
  const merged = existing.words.slice();

  for (const w of newWords || []) {
    const clean = String(w || '').replace(/\s+/g, ' ').trim();
    if (!clean || clean.length < 2 || clean.length > 80) continue;
    const key = clean.toLowerCase();
    if (seen.has(key)) continue;
    seen.add(key);
    merged.push(clean);
    added.push(clean);
  }

  let payload;
  if (existing.raw && !Array.isArray(existing.raw) && typeof existing.raw === 'object') {
    payload = Object.assign({}, existing.raw, { words: merged });
  } else {
    payload = { version: 1, words: merged };
  }

  const tmpPath = `${wordsPath}.${process.pid}.${Date.now()}.tmp`;
  fs.writeFileSync(tmpPath, JSON.stringify(payload, null, 2) + '\n', { mode: 0o600 });
  fs.renameSync(tmpPath, wordsPath);
  try {
    fs.chmodSync(wordsPath, 0o600);
  } catch (_) {
    // chmod is a no-op on Windows.
  }

  return {
    wordsPath,
    added,
    total: merged.length
  };
}

function extractNoteTerms(title, body, tags = []) {
  const candidates = [];
  const add = (term) => {
    const clean = String(term || '')
      .replace(/^[`*_~#\[\](){}"'.,:;!?<>/-]+|[`*_~#\[\](){}"'.,:;!?<>/-]+$/g, '')
      .replace(/\s+/g, ' ')
      .trim();
    if (!clean || clean.length < 2 || clean.length > 60) return;
    if (/^\d+$/.test(clean)) return;
    if (STOP_WORDS.has(clean.toLowerCase())) return;
    candidates.push(clean);
  };

  for (const tag of tags || []) {
    add(typeof tag === 'string' ? tag : tag && tag.title);
  }

  const text = `${title || ''}\n${body || ''}`;

  // Markdown headings (1-4 words)
  for (const m of text.matchAll(/^#{1,6}\s+([^\n]{2,60})$/gm)) {
    const heading = m[1].trim();
    if (heading.split(/\s+/).length <= 4) add(heading);
  }

  // Bold terms (**term** or __term__)
  for (const m of text.matchAll(/(?:\*\*|__)([^*\n_]{2,50})(?:\*\*|__)/g)) {
    const phrase = m[1].trim();
    if (phrase.split(/\s+/).length <= 4) add(phrase);
  }

  // Inline code identifiers (`MySymbol`, `foo_bar`, `K8s`)
  for (const m of text.matchAll(/`([^`\n]{2,40})`/g)) {
    const code = m[1].trim();
    if (!/\s/.test(code) && /[A-Za-z]/.test(code)) add(code);
  }

  // Acronyms, camelCase, and hyphenated technical/medical/legal terms
  for (const m of text.matchAll(/\b(?:[A-Z]{2,}[A-Za-z0-9-]*|[a-z]+[A-Z][A-Za-z0-9]*|[A-Za-z]{2,}-[A-Za-z0-9-]{2,})\b/g)) {
    add(m[0]);
  }

  // Deduplicate case-insensitively while preserving order
  const seen = new Set();
  const unique = [];
  for (const term of candidates) {
    const k = term.toLowerCase();
    if (!seen.has(k)) {
      seen.add(k);
      unique.push(term);
    }
  }
  return unique.slice(0, 60);
}

function escapeHtml(str) {
  return String(str || '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

module.exports = {
  DOWNLOAD_URL,
  SUPPORT_URL,
  candidateDataDirs,
  findHistoryDb,
  findCustomWordsPath,
  queryDictations,
  getLatestDictation,
  mergeCustomWords,
  extractNoteTerms,
  escapeHtml
};
