import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const root = path.dirname(path.dirname(fileURLToPath(import.meta.url)));
const pluginDir = path.join(root, 'yap-voice-typing');
const distDir = path.join(root, 'dist');

// 1. PHP lint
const phpFile = path.join(pluginDir, 'yap-voice-typing.php');
const phpOut = execFileSync('php', ['-l', phpFile], { encoding: 'utf8' });
assert.match(phpOut, /No syntax errors detected/);

// 2. JS syntax check
const jsFile = path.join(pluginDir, 'assets', 'editor-sidebar.js');
execFileSync('node', ['--check', jsFile]);

// 3. Validate WP.org headers & readme.txt consistency
const phpSrc = fs.readFileSync(phpFile, 'utf8');
const readmeSrc = fs.readFileSync(path.join(pluginDir, 'readme.txt'), 'utf8');

assert.match(phpSrc, /if\s*\(\s*!\s*defined\(\s*'ABSPATH'\s*\)\s*\)/, 'Missing ABSPATH guard');
assert.match(phpSrc, /License:\s+GPLv2 or later/);
assert.match(phpSrc, /Text Domain:\s+yap-voice-typing/);
assert.doesNotMatch(phpSrc + readmeSrc, /—/, 'Zero em-dashes allowed');

const tagsMatch = readmeSrc.match(/^Tags:\s*(.+)$/m);
assert.ok(tagsMatch, 'Missing Tags header in readme.txt');
const tags = tagsMatch[1].split(',').map((t) => t.trim()).filter(Boolean);
assert.ok(tags.length >= 1 && tags.length <= 5, `WP.org allows at most 5 tags, got ${tags.length}`);

const stableMatch = readmeSrc.match(/^Stable tag:\s*(.+)$/m);
const verMatch = phpSrc.match(/Version:\s*([0-9.]+)/);
assert.equal(stableMatch[1].trim(), verMatch[1].trim(), 'Stable tag must match Version');

// 4. Build clean ZIP for WordPress.org upload
fs.mkdirSync(distDir, { recursive: true });
const zipPath = path.join(distDir, 'yap-voice-typing.zip');
fs.rmSync(zipPath, { force: true });
execFileSync('zip', ['-r', '-X', zipPath, 'yap-voice-typing'], { cwd: root });

const zipList = execFileSync('unzip', ['-Z1', zipPath], { encoding: 'utf8' }).trim().split('\n');
assert.ok(zipList.includes('yap-voice-typing/yap-voice-typing.php'));
assert.ok(zipList.includes('yap-voice-typing/readme.txt'));
assert.ok(zipList.includes('yap-voice-typing/assets/editor-sidebar.js'));
assert.ok(zipList.includes('yap-voice-typing/assets/editor-sidebar.css'));

console.log(`ALL WORDPRESS PLUGIN CHECKS PASSED (${fs.statSync(zipPath).size} bytes zip, ${tags.length} tags)`);
