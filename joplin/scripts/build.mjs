import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const root = path.dirname(path.dirname(fileURLToPath(import.meta.url)));
const repoRoot = path.dirname(root);
const distDir = path.join(root, 'dist');
const publishDir = path.join(root, 'publish');

const manifestPath = path.join(root, 'src', 'manifest.json');
const pkgPath = path.join(root, 'package.json');
const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
const pkg = JSON.parse(fs.readFileSync(pkgPath, 'utf8'));

if (manifest.version !== pkg.version) {
  throw new Error(`manifest.version (${manifest.version}) !== package.json version (${pkg.version})`);
}
if (!pkg.keywords || !pkg.keywords.includes('joplin-plugin')) {
  throw new Error('package.json keywords must include "joplin-plugin"');
}

fs.rmSync(distDir, { recursive: true, force: true });
fs.rmSync(publishDir, { recursive: true, force: true });
fs.mkdirSync(path.join(distDir, 'icons'), { recursive: true });
fs.mkdirSync(publishDir, { recursive: true });

// Copy real Yap brand icons from extension/src/icons/ (or keep existing src/icons if standalone)
const iconSrcDir = fs.existsSync(path.join(repoRoot, 'extension', 'src', 'icons'))
  ? path.join(repoRoot, 'extension', 'src', 'icons')
  : path.join(root, 'src', 'icons');
for (const size of ['16', '32', '48', '128']) {
  const file = `icon-${size}.png`;
  const src = path.join(iconSrcDir, file);
  if (!fs.existsSync(src)) {
    throw new Error(`Missing icon: ${src}`);
  }
  fs.copyFileSync(src, path.join(distDir, 'icons', file));
}

// Copy manifest.json and plugin runtime files
const manifestJson = JSON.stringify(manifest, null, 2) + '\n';
fs.writeFileSync(path.join(distDir, 'manifest.json'), manifestJson);
fs.copyFileSync(path.join(root, 'src', 'yap-local.js'), path.join(distDir, 'yap-local.js'));
fs.copyFileSync(path.join(root, 'src', 'index.js'), path.join(distDir, 'index.js'));

// Build POSIX tar (.jpl) matching official joplin/plugins ingestor format
const jplName = `${manifest.id}.jpl`;
const jsonName = `${manifest.id}.json`;
const jplPath = path.join(publishDir, jplName);
const pubManifestPath = path.join(publishDir, jsonName);

execFileSync('tar', [
  '--format', 'ustar',
  '-cf', jplPath,
  '-C', distDir,
  'manifest.json',
  'index.js',
  'yap-local.js',
  'icons/icon-16.png',
  'icons/icon-32.png',
  'icons/icon-48.png',
  'icons/icon-128.png'
]);
fs.writeFileSync(pubManifestPath, manifestJson);

const size = fs.statSync(jplPath).size;
console.log(`Built ${jplName} (${size} bytes) + ${jsonName} in publish/`);
