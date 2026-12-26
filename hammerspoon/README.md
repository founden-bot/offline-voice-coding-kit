# YapDictation.spoon (Hammerspoon for macOS)

Hands-free macOS automation for [Yap](https://yapapp.cc/playbooks/rsi-accessibility-hands-free-dictation?utm_source=github&utm_medium=hammerspoon&utm_campaign=yap-kit), built for Mac RSI/accessibility users, writers, and developers who automate macOS with Hammerspoon.

## What it does (100% local, zero cloud requests)

- **Paste Last Dictation**: pastes your newest local Yap dictation into the focused app.
- **Fuzzy Search History**: opens a native `hs.chooser` over Yap's local `history.sqlite` (Enter pastes, Cmd+Enter copies).
- **Add Clipboard to Yap Words**: writes names, acronyms, and codebase terms atomically (`0600`) to Yap's local `custom-words.json` across Direct, Setapp, and Mac App Store editions.
- **Open Yap**: brings Yap to the front (or opens the Mac download page if not installed).

## Install

1. Download `YapDictation.spoon.zip` from the [latest release](https://github.com/founden-bot/offline-voice-coding-kit/releases/latest) and double-click to install into `~/.hammerspoon/Spoons/`.
2. Add to `~/.hammerspoon/init.lua`:

```lua
hs.loadSpoon("YapDictation")
spoon.YapDictation:bindHotkeys({
  pasteLast = { { "ctrl", "alt", "cmd" }, "v" },
  chooseHistory = { { "ctrl", "alt", "cmd" }, "y" },
  addClipboardToWords = { { "ctrl", "alt", "cmd" }, "w" },
  openYap = { { "ctrl", "alt", "cmd" }, "o" },
})
```

## Get Yap for Mac

- Try free local browser transcription first (zero upload): https://yapapp.cc/audio-to-text?utm_source=github&utm_medium=hammerspoon&utm_campaign=yap-kit
- RSI & Accessibility Hands-Free Playbook: https://yapapp.cc/playbooks/rsi-accessibility-hands-free-dictation?utm_source=github&utm_medium=hammerspoon&utm_campaign=yap-kit
- Own Yap Pro Lifetime ($99 launch through Jan 7, zero-login Stripe checkout): https://yapapp.cc/pricing?utm_source=github&utm_medium=hammerspoon&utm_campaign=yap-kit#prepaid
