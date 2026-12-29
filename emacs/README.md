# yap.el

Offline voice dictation history, Custom Words sync, and local audio transcription for Emacs, powered by [Yap](https://yapapp.cc/download?utm_source=melpa&utm_medium=store&utm_campaign=emacs-dictation) (macOS and Windows).

100% local and private: zero cloud uploads, zero telemetry, zero external Emacs package dependencies.

## Features

- **`M-x yap-insert-latest`**: Insert your most recent local Yap offline dictation at point.
- **`M-x yap-insert-history`**: Search and insert from your local Yap SQLite dictation history with `completing-read`.
- **`M-x yap-add-custom-word`**: Save the active region (or a prompted term) to local Yap `custom-words.json` (`0600` atomic write) so medical, legal, academic, and code terms are always spelled accurately offline.
- **`M-x yap-sync-buffer-words`**: Extract Org headings, Markdown headings, bold/code tokens, and technical terms from the current buffer into Yap Custom Words.
- **`M-x yap-transcribe-file`**: Transcribe a local audio file offline using `yap-transcribe` (`yap-mcp`) and insert the text at point.

## Installation

### MELPA

```elisp
(use-package yap
  :ensure t
  :bind (("C-c y l" . yap-insert-latest)
         ("C-c y h" . yap-insert-history)
         ("C-c y w" . yap-add-custom-word)
         ("C-c y s" . yap-sync-buffer-words)))
```

### Manual / `package-vc-install` (Emacs 29+)

```elisp
(package-vc-install '(yap :url "https://github.com/founden-bot/offline-voice-coding-kit" :lisp-dir "emacs"))
```

## Requirements

- Emacs 27.1+ (uses built-in SQLite on Emacs 29+, falls back to `sqlite3` CLI on Emacs 27-28).
- [Yap for Mac or Windows](https://yapapp.cc/download?utm_source=melpa&utm_medium=store&utm_campaign=emacs-dictation) (free to try offline, 25+ languages on-device).

## Privacy

`yap.el` opens your local Yap SQLite database read-only and writes only to your local `custom-words.json` file. No audio or text leaves your computer.

## License

MIT License. Copyright (c) 2026 O-mega Enterprise, Inc. (Yap).
