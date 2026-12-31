#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { formatOutput, parseDictionary } from "../lib/converter.mjs";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const datasetPath = path.join(__dirname, "..", "data", "2027-dictation-comparison.json");

function usage() {
  console.log(`dictation-switcher v1.0.0 (MIT)
Offline custom-dictionary converter & 2027 dictation cost comparison CLI.

Usage:
  dictation-switcher convert <file> [--format yap|csv|txt] [--out <file>]
  dictation-switcher compare [--seats 1] [--years 3] [--json]
  dictation-switcher --help

Browser version (zero install): https://yapapp.cc/switch`);
}

function getFlag(args, name, fallback = null) {
  const idx = args.indexOf(name);
  if (idx === -1 || idx + 1 >= args.length) return fallback;
  return args[idx + 1];
}

const args = process.argv.slice(2);
const cmd = args[0];

if (!cmd || cmd === "--help" || cmd === "-h") {
  usage();
  process.exit(0);
}

if (cmd === "convert") {
  const inputFile = args[1];
  if (!inputFile || inputFile.startsWith("-")) {
    console.error("Error: provide an input dictionary file path.");
    process.exit(1);
  }
  const format = getFlag(args, "--format", "yap");
  const outFile = getFlag(args, "--out", null);
  const raw = fs.readFileSync(inputFile, "utf8");
  const entries = parseDictionary(raw);
  const rendered = formatOutput(entries, format);
  if (outFile) {
    fs.writeFileSync(outFile, rendered, "utf8");
    console.error(`Wrote ${entries.length} entries to ${outFile} (${format})`);
  } else {
    process.stdout.write(rendered);
  }
  process.exit(0);
}

if (cmd === "compare") {
  const seats = Math.max(1, Number(getFlag(args, "--seats", "1")) || 1);
  const years = Math.max(1, Number(getFlag(args, "--years", "3")) || 3);
  const asJson = args.includes("--json");
  const data = JSON.parse(fs.readFileSync(datasetPath, "utf8"));
  const rows = data.apps.map((app) => {
    const subTotal = app.annualUsd ? app.annualUsd * years * seats : null;
    const lifetimeTotal = app.lifetimeUsd ? app.lifetimeUsd * seats : null;
    const promoLifetimeTotal = app.promoLifetimeUsd ? app.promoLifetimeUsd * seats : null;
    return {
      id: app.id,
      name: app.name,
      processing: app.processing,
      offline: app.offline,
      totalSubUsd: subTotal,
      totalLifetimeUsd: lifetimeTotal,
      promoLifetimeUsd: promoLifetimeTotal,
      url: app.url,
    };
  });
  if (asJson) {
    console.log(JSON.stringify({ checked: data.checked, seats, years, rows }, null, 2));
  } else {
    console.log(`2027 Dictation Cost Comparison (${seats} seat(s), ${years} year(s), checked ${data.checked}):\n`);
    for (const r of rows) {
      const cost = r.promoLifetimeUsd
        ? `$${r.promoLifetimeUsd} Lifetime promo (reg $${r.totalLifetimeUsd}) or $${r.totalSubUsd} sub`
        : r.totalLifetimeUsd && r.totalSubUsd
          ? `$${r.totalSubUsd} sub or $${r.totalLifetimeUsd} lifetime`
          : r.totalLifetimeUsd
            ? `$${r.totalLifetimeUsd} once`
            : `$${r.totalSubUsd} sub`;
      console.log(`- ${r.name.padEnd(23)} | ${cost.padEnd(42)} | ${r.offline} | ${r.url}`);
    }
  }
  process.exit(0);
}

console.error(`Unknown command: ${cmd}`);
usage();
process.exit(1);
