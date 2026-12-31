import test from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { formatOutput, parseDictionary } from "../lib/converter.mjs";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const cli = path.join(__dirname, "..", "bin", "dictation-switcher.mjs");

test("parses Dragon Professional TXT format with spoken forms", () => {
  const raw = "@version=Plato-UTF8\nKrstić\\\\ker stitch\nR&D\\\\research and development\nKowalczyk\n";
  const out = parseDictionary(raw);
  assert.equal(out.length, 3);
  assert.deepEqual(out[0], { word: "Krstić", heard: ["ker stitch"] });
  assert.deepEqual(out[1], { word: "R&D", heard: ["research and development"] });
  assert.deepEqual(out[2], { word: "Kowalczyk", heard: [] });
});

test("parses arrow syntax and deduplicates case-insensitively", () => {
  const raw = "whisper flow -> Wispr Flow\npostgres ql -> PostgreSQL\npostgress -> PostgreSQL\nHbA1c\n";
  const out = parseDictionary(raw);
  assert.equal(out.length, 3);
  assert.deepEqual(out[1], { word: "PostgreSQL", heard: ["postgres ql", "postgress"] });
});

test("parses MacWhisper / VoiceInk / Aqua JSON payloads", () => {
  const raw = JSON.stringify([
    { original: "cube control", replacement: "kubectl" },
    { from: "a pixaban", to: "apixaban" },
    { word: "Szczęsny", heard: ["Szesny"] }
  ]);
  const out = parseDictionary(raw);
  assert.equal(out.length, 3);
  assert.deepEqual(out[0], { word: "kubectl", heard: ["cube control"] });
  assert.deepEqual(out[1], { word: "apixaban", heard: ["a pixaban"] });
  assert.deepEqual(out[2], { word: "Szczęsny", heard: ["Szesny"] });
});

test("formats yap JSON, csv, and txt cleanly", () => {
  const entries = [{ word: "Krstić", heard: ["Kirstitsch"] }];
  const yap = JSON.parse(formatOutput(entries, "yap"));
  assert.equal(yap.version, 1);
  assert.equal(yap.words[0].word, "Krstić");
  assert.match(formatOutput(entries, "csv"), /"Krstić","Kirstitsch"/);
  assert.equal(formatOutput(entries, "txt").trim(), "Kirstitsch -> Krstić");
});

test("CLI compare --json returns all 12 verified 2027 apps", () => {
  const out = execFileSync(process.execPath, [cli, "compare", "--seats", "1", "--years", "3", "--json"], { encoding: "utf8" });
  const parsed = JSON.parse(out);
  assert.equal(parsed.rows.length, 12);
  const wispr = parsed.rows.find((r) => r.id === "wispr-flow");
  const typeless = parsed.rows.find((r) => r.id === "typeless");
  const monologue = parsed.rows.find((r) => r.id === "monologue");
  assert.equal(wispr.totalSubUsd, 432);
  assert.equal(typeless.totalSubUsd, 432);
  assert.equal(monologue.totalSubUsd, 432);
});
