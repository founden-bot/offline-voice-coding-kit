# Yap Offline Dictation for Joplin

Private, 100% on-device voice dictation companion for [Joplin](https://joplinapp.org/) on macOS and Windows. Search your local [Yap](https://yapapp.cc/download?utm_source=joplin-plugin&utm_medium=store&utm_campaign=joplin-dictation) dictation history, insert spoken notes at the cursor in one click, and sync specialized terms from your Joplin notes into Yap Custom Words so medical, legal, academic, and engineering vocabulary is always spelled right offline.

## Features

- **Insert Latest Offline Dictation** (Editor toolbar & Tools menu): inserts your most recent local Yap dictation directly at the cursor in the active Joplin note.
- **Yap Dictation History Panel** (Editor toolbar & Tools menu): live search across your local Yap SQLite dictation history with one-click insert into the current note or copy to clipboard.
- **Sync Note Terms to Yap Custom Words** (Tools menu & panel): extracts headings, bold terms, inline code tokens, tags, and technical terms from the active Joplin note and merges them atomically into Yap's local `custom-words.json` (`0600` permissions).
- **Add Selected Text to Yap Custom Words** (Tools menu): saves the highlighted word or phrase in your note directly to Yap Custom Words.
- **Works across all Yap editions**: automatically detects Direct Mac, Mac App Store, Setapp, Direct Windows, and Microsoft Store local data folders.

## Privacy

- **100% local and offline**: reads your local Yap SQLite dictation history in read-only mode and writes only to your local `custom-words.json` file.
- **Zero cloud uploads, zero telemetry, zero API keys, zero external network requests.**

## Requirements

- Joplin Desktop 3.0+ (macOS or Windows).
- [Yap for Mac or Windows](https://yapapp.cc/download?utm_source=joplin-plugin&utm_medium=store&utm_campaign=joplin-dictation) (free to try offline, 100% on-device speech recognition in 25+ languages).

## Support

- Download Yap: [yapapp.cc/download](https://yapapp.cc/download?utm_source=joplin-plugin&utm_medium=store&utm_campaign=joplin-dictation)
- Support: [yapapp.cc/support](https://yapapp.cc/support)
- Source code: [github.com/founden-bot/offline-voice-coding-kit](https://github.com/founden-bot/offline-voice-coding-kit)
