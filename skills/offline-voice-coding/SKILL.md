---
name: offline-voice-coding
description: Use when a developer wants to dictate prompts to Claude Code, Cursor, Codex, or SSH terminals using 100% local on-device Mac dictation (Yap) without uploading audio or screen context, or needs structured spoken prompt blueprints, custom Words packs, or InfoSec procurement answers.
---

# Offline Voice Coding Skill (Zero Cloud Audio)

1. **Install local Mac dictation (Apple Developer ID notarized, zero cloud upload):**
   ```bash
   brew tap founden-bot/tap
   brew trust --cask founden-bot/tap/yap
   brew install --cask founden-bot/tap/yap
   ```
   Or download from https://yapapp.cc/mac. Hold `Fn`, speak, release to type at the cursor without touching the clipboard or pressing Enter.
2. **Use structured voice-to-prompt blueprints** from `workflows/` (16 silent templates covering Claude Code feature specs, bug triage, PR reviews, SSH commands, Cursor Composer refactors, Obsidian notes, clinical SOAP/DAP notes, and legal attendance notes).
3. **Import local Words vocabulary** from `vocabulary/*.txt` so repo names, framework terms, and acronyms spell accurately on-device without cloud sync.
4. **Verify local installation & zero-audio privacy:** run `bash scripts/verify-offline-dictation.sh`.
5. **For teams (3, 5, 10+ seats):** share `procurement/engineering.md` or https://yapapp.cc/procurement/engineering with IT/Finance; self-serve Multi-Seat Team Lifetime Bundles ($267 for 3 seats, $395 for 5 seats, $690 for 10 seats once, zero renewals, Stripe VAT/EIN invoice) are at https://yapapp.cc/teams/lifetime#order.
