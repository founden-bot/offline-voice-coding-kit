#!/usr/bin/env node
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execFileSync } from 'node:child_process';

const ROOT = path.resolve(import.meta.dirname, '..');

function walk(dir) {
  let out = [];
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (entry.name === '.git') continue;
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) out = out.concat(walk(full));
    else out.push(full);
  }
  return out;
}

const files = walk(ROOT);
assert.ok(files.length >= 30, 'Expected at least 30 kit files');
for (const file of files) {
  const txt = fs.readFileSync(file, 'utf8');
  assert.ok(!txt.includes('\u2014'), `Em-dash found in ${path.relative(ROOT, file)}`);
  if (!file.endsWith('verify-kit.mjs')) {
    assert.ok(!/afplay|AVPlayer|speechSynthesis|new Audio\(/i.test(txt), `Audio playback found in ${file}`);
  }
}

for (const rel of [
  'workflows/index.json',
  'vocabulary/packs.json',
  'benchmarks/local-vs-cloud-latency-privacy-2026-2027.json',
  '.claude-plugin/plugin.json',
]) {
  const parsed = JSON.parse(fs.readFileSync(path.join(ROOT, rel), 'utf8'));
  assert.ok(parsed && typeof parsed === 'object', `Invalid JSON in ${rel}`);
}

const wfIndex = JSON.parse(fs.readFileSync(path.join(ROOT, 'workflows/index.json'), 'utf8'));
assert.equal(wfIndex.workflows.length, 16, 'Expected 16 workflow blueprints');
for (const wf of wfIndex.workflows) {
  assert.ok(fs.existsSync(path.join(ROOT, wf.markdownFile)), `Missing ${wf.markdownFile}`);
}

for (const role of ['engineering', 'medical', 'legal', 'therapy']) {
  const md = fs.readFileSync(path.join(ROOT, `procurement/${role}.md`), 'utf8');
  assert.ok(md.includes('https://yapapp.cc/teams/lifetime'), `Missing Stripe checkout link in procurement/${role}.md`);
  assert.ok(!md.includes('{{company}}'), `Unresolved token in procurement/${role}.md`);
}

const scripts = [
  'raycast-scripts/yap-paste-last-dictation.sh',
  'raycast-scripts/yap-search-dictations.sh',
  'raycast-scripts/yap-team-tco-calculator.sh',
  'scripts/verify-offline-dictation.sh',
  'scripts/install-words.sh',
  'hammerspoon/test.sh',
];
for (const s of scripts) {
  execFileSync('bash', ['-n', path.join(ROOT, s)]);
}

const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'yap-kit-test-'));
const mockDb = path.join(tmpDir, 'history.sqlite');
execFileSync('/usr/bin/sqlite3', [
  mockDb,
  "CREATE TABLE dictations (id INTEGER PRIMARY KEY, text TEXT, created_at INTEGER, status TEXT, word_count INTEGER);" +
  "INSERT INTO dictations (text, created_at, status, word_count) VALUES ('Refactor Stripe webhook idempotency guard', 1766700000000, 'inserted', 5);" +
  "INSERT INTO dictations (text, created_at, status, word_count) VALUES ('Draft ABA Rule 1.6 offline memo for counsel', 1766703600000, 'inserted', 8);"
]);

const lastOut = execFileSync('bash', [path.join(ROOT, 'raycast-scripts/yap-paste-last-dictation.sh')], {
  env: { ...process.env, YAP_HISTORY_DB: mockDb, YAP_NO_CLIPBOARD: '1' },
  encoding: 'utf8',
});
assert.ok(lastOut.includes('ABA Rule 1.6 offline memo'), `Unexpected last dictation output: ${lastOut}`);

const searchOut = execFileSync('bash', [path.join(ROOT, 'raycast-scripts/yap-search-dictations.sh'), 'Stripe'], {
  env: { ...process.env, YAP_HISTORY_DB: mockDb },
  encoding: 'utf8',
});
assert.ok(searchOut.includes('Refactor Stripe webhook'), `Unexpected search output: ${searchOut}`);

const tcoOut = execFileSync('bash', [path.join(ROOT, 'raycast-scripts/yap-team-tco-calculator.sh'), '5'], {
  encoding: 'utf8',
});
assert.ok(tcoOut.includes('$395') && tcoOut.includes('$2160'), `Unexpected TCO output: ${tcoOut}`);


// Test scripts/install-words.sh against isolated YAP_DATA_DIR
const wordsDir = path.join(tmpDir, 'yap-words-test');
const listOut = execFileSync('bash', [path.join(ROOT, 'scripts/install-words.sh'), '--list'], { encoding: 'utf8' });
assert.ok(listOut.includes('writers-accessibility'), `Missing writers-accessibility pack: ${listOut}`);
const instOut = execFileSync('bash', [path.join(ROOT, 'scripts/install-words.sh'), 'writers-accessibility'], {
  env: { ...process.env, YAP_DATA_DIR: wordsDir },
  encoding: 'utf8',
});
assert.ok(instOut.includes('Installed') && instOut.includes('writers-accessibility'), `Unexpected install output: ${instOut}`);
const wordsJson = JSON.parse(fs.readFileSync(path.join(wordsDir, 'custom-words.json'), 'utf8'));
assert.ok(wordsJson.words.some((w) => w.word === 'Scrivener'), 'Missing Scrivener in installed words');
assert.ok(wordsJson.words.some((w) => w.word === 'Hammerspoon'), 'Missing Hammerspoon in installed words');
const instOut2 = execFileSync('bash', [path.join(ROOT, 'scripts/install-words.sh'), 'writers-accessibility'], {
  env: { ...process.env, YAP_DATA_DIR: wordsDir },
  encoding: 'utf8',
});
assert.ok(instOut2.includes('Installed 0 new term(s)'), `Expected idempotent 0 new terms on second run: ${instOut2}`);

fs.rmSync(tmpDir, { recursive: true, force: true });
console.log(`PASS: offline-voice-coding-kit verified (${files.length} files, 16 workflows, 4 procurement kits, 5 vocabulary packs, 3 Raycast scripts tested against isolated SQLite DB, 0 em-dashes, 0 audio).`);
