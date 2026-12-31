/**
 * Offline dictionary converter for dictation switchers.
 * Supports MacWhisper JSON, VoiceInk JSON, Aqua Voice JSON, Superwhisper JSON,
 * Dragon Professional TXT (@version=Plato-UTF8, written\\spoken), CSV/TSV,
 * and plain word lists ("misheard -> spelling" or one term per line).
 */

function clean(value) {
  return String(value ?? "").trim().replace(/\s+/g, " ");
}

function addEntry(map, word, heard = []) {
  const canonical = clean(word);
  if (!canonical) return;
  const key = canonical.toLowerCase();
  if (!map.has(key)) {
    map.set(key, { word: canonical, heard: [] });
  }
  const target = map.get(key);
  for (const raw of heard) {
    const alias = clean(raw);
    if (!alias || alias.toLowerCase() === key) continue;
    if (!target.heard.some((h) => h.toLowerCase() === alias.toLowerCase())) {
      target.heard.push(alias);
    }
  }
}

function parseJsonPayload(parsed, map) {
  if (Array.isArray(parsed)) {
    for (const item of parsed) {
      if (typeof item === "string") {
        addEntry(map, item);
      } else if (item && typeof item === "object") {
        const word = item.word ?? item.replacement ?? item.replace ?? item.to ?? item.text ?? item.written;
        const heardList = [];
        if (Array.isArray(item.heard)) heardList.push(...item.heard);
        if (typeof item.original === "string") heardList.push(item.original);
        if (typeof item.find === "string") heardList.push(item.find);
        if (typeof item.from === "string") heardList.push(item.from);
        if (typeof item.spoken === "string") heardList.push(item.spoken);
        if (typeof item.misheard === "string") heardList.push(item.misheard);
        if (word) addEntry(map, word, heardList);
      }
    }
    return;
  }

  if (parsed && typeof parsed === "object") {
    // Yap custom-words.json ({ words: [...] }) or nested dictionary arrays
    for (const key of ["words", "dictionary", "replacements", "entries", "vocabulary", "customWords"]) {
      if (Array.isArray(parsed[key])) {
        parseJsonPayload(parsed[key], map);
        return;
      }
      if (parsed[key] && typeof parsed[key] === "object") {
        for (const [k, v] of Object.entries(parsed[key])) {
          if (typeof v === "string") addEntry(map, v, [k]);
        }
        return;
      }
    }
    // Flat map: { "misheard": "Corrected" }
    for (const [k, v] of Object.entries(parsed)) {
      if (typeof v === "string") addEntry(map, v, [k]);
    }
  }
}

export function parseDictionary(rawText) {
  const text = String(rawText ?? "").replace(/^\uFEFF/, "").trim();
  const map = new Map();
  if (!text) return [];

  if (text.startsWith("{") || text.startsWith("[")) {
    try {
      parseJsonPayload(JSON.parse(text), map);
      return [...map.values()];
    } catch {
      // Fall through to line-based parser
    }
  }

  const lines = text.split(/\r?\n/);
  for (const rawLine of lines) {
    const line = rawLine.trim();
    if (!line || line.startsWith("#") || line.startsWith("@version=")) continue;

    // Dragon TXT format: written\\spoken
    if (line.includes("\\\\")) {
      const [written, spoken] = line.split("\\\\", 2);
      addEntry(map, written, spoken ? [spoken] : []);
      continue;
    }

    // Arrow syntax: misheard -> canonical
    if (line.includes("->")) {
      const [heard, word] = line.split("->", 2);
      addEntry(map, word, heard ? [heard] : []);
      continue;
    }

    // TSV or 2-column CSV (skip header row if present)
    const sep = line.includes("\t") ? "\t" : (line.includes(",") && !line.includes(", ") ? "," : null);
    if (sep) {
      const parts = line.split(sep).map((s) => s.trim().replace(/^"|"$/g, ""));
      if (parts.length >= 2) {
        const first = parts[0].toLowerCase();
        if (["word", "written", "term", "from", "misheard", "original"].includes(first)) continue;
        // Treat col1=word, col2=heard (or col1=heard, col2=word when using from/to? Keep word, heard standard)
        addEntry(map, parts[0], parts.slice(1));
        continue;
      }
    }

    addEntry(map, line);
  }

  return [...map.values()];
}

export function formatOutput(entries, format = "yap") {
  if (format === "txt") {
    return entries.map((e) => (e.heard.length ? `${e.heard[0]} -> ${e.word}` : e.word)).join("\n") + "\n";
  }
  if (format === "csv") {
    const esc = (s) => `"${String(s).replace(/"/g, '""')}"`;
    const rows = ["word,heard"];
    for (const e of entries) {
      rows.push(`${esc(e.word)},${esc(e.heard.join("; "))}`);
    }
    return rows.join("\n") + "\n";
  }
  return JSON.stringify({ version: 1, words: entries }, null, 2) + "\n";
}
