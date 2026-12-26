# macOS Built-In AppleScript & Shortcuts Actions for Yap

Zero-install macOS automation for writers, clinicians, lawyers, and RSI/accessibility users who use Apple's built-in **Shortcuts**, **Automator Quick Actions**, **Keyboard Maestro**, or **BetterTouchTool** (no Raycast, Neovim, or Hammerspoon required).

## Scripts (100% local, zero network access)

- `paste-last-yap.applescript`: reads the newest entry from Yap's local `history.sqlite` (read-only) and places it on the clipboard (or returns it to a Shortcut "Insert Text" action).
- `add-word-to-yap.applescript`: adds the selected/copied term directly to Yap's local `custom-words.json` across Direct, Setapp, and Mac App Store editions (`0600` atomic write).

## Get Yap for Mac

- Try free local browser transcription first (zero upload): https://yapapp.cc/audio-to-text?utm_source=github&utm_medium=applescript&utm_campaign=yap-kit
- Hands-Free RSI & Privacy Playbooks: https://yapapp.cc/playbooks?utm_source=github&utm_medium=applescript&utm_campaign=yap-kit
- Own Yap Pro Lifetime ($99 launch through Jan 7, zero-login Stripe checkout): https://yapapp.cc/pricing?utm_source=github&utm_medium=applescript&utm_campaign=yap-kit#prepaid
