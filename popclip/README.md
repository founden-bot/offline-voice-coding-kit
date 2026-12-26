# Yap for PopClip (macOS)

A lightweight, 100% offline PopClip extension for [Yap](https://yapapp.cc/from/popclip), the on-device voice dictation app for Apple Silicon Macs.

## What it does

1. **Add to Yap Words:** Highlight any technical term, client name, medication, or codebase symbol in any Mac app and click **Add to Yap Words** in PopClip. It writes straight to Yap's local `custom-words.json` (preserving your existing corrections and declined suggestions) so Yap spells that term accurately on every future dictation.
2. **Paste Last Yap:** Click **Paste Last Yap** to paste your most recent local dictation directly from Yap's `history.sqlite` (read-only), handy if focus shifted while dictating.

## Privacy and compatibility

- **100% local, zero network calls:** Reads and writes only Yap's own local files (`custom-words.json` and `dictation-history/history.sqlite`) with `0600` permissions.
- **Supports every Mac edition of Yap:** Automatically finds Direct download, Setapp, and Mac App Store (`cc.yapapp.mac`) containers.

## Install

1. Download **`Yap.popclipextz`** from the [latest GitHub Release](https://yapapp.cc/downloads/Yap-PopClip-1.0.0.popclipextz).
2. Double-click `Yap.popclipextz` to install it into PopClip.
3. Need Yap for Mac? Start with 3 free days (no card), or own Lifetime Pro once (no subscription) at [yapapp.cc/from/popclip](https://yapapp.cc/from/popclip).

## Verify locally

Run the isolated test suite (uses temporary directories, never touches your real `~/Library`):

```zsh
./test.sh
```

## Links

- [Yap for Mac (PopClip welcome & Lifetime Pro)](https://yapapp.cc/from/popclip)
- [Yap for Mac benchmarks & Setapp/Homebrew](https://yapapp.cc/mac)
- [16 offline voice-to-prompt workflows](https://yapapp.cc/workflows)
- [Team Lifetime Bundles (3/5/10 seats, one Stripe invoice)](https://yapapp.cc/teams/lifetime)
