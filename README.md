# Offline Voice Coding Kit (100% Local Mac Dictation)

**Languages:** [English](README.md) · [Deutsch (DACH / DSGVO)](README.de.md) · [Português (Brasil & Portugal / LGPD)](README.pt-BR.md)


Open-source voice-to-prompt workflows, Raycast Script Commands, Claude Code & Cursor skills, custom local Words vocabulary packs, verified local-vs-cloud latency & privacy benchmarks, and printable B2B IT/HIPAA/GDPR/ABA Rule 1.6 procurement kits built for **[Yap](https://yapapp.cc/voice-coding)** (100% on-device speech recognition for Apple Silicon Mac, Windows, iPhone, and Android).

> **Why this repo exists:** Cloud dictation tools like Wispr Flow and Aqua Voice upload microphone audio to vendor servers (and capture screen/cursor context by default) while charging $120 to $180/seat/year forever. Engineering teams, medical clinics, law firms, and therapy practices need strictly local dictation they can verify offline and own outright.

> **Live 2027 Hubs:** [GitHub Pages Kit Hub](https://founden-bot.github.io/offline-voice-coding-kit/) · [2027 Mac Dictation Switcher & TCO Guide](https://founden-bot.github.io/dictation-switcher/) · [25-Language Mac ASR Benchmark](https://founden-bot.github.io/on-device-asr-benchmark/) · [Internet Archive Vertical Playbook](https://archive.org/details/yapapp-privacy-accessibility-writer-dictation-2027)

## Quick Install on Mac (Homebrew or Direct)

```bash
brew tap founden-bot/tap
brew trust --cask founden-bot/tap/yap
brew install --cask founden-bot/tap/yap
```

- **Interactive hotkey & conflict checker (Mac & Windows):** [yapapp.cc/setup](https://yapapp.cc/setup?utm_source=github&utm_medium=readme&utm_campaign=offline-voice-coding-kit&utm_content=setup)
- **Compare Yap vs whisper.cpp, mlx-whisper, Handy, and Talon:** [yapapp.cc/mac-cli-dictation](https://yapapp.cc/mac-cli-dictation?utm_source=github&utm_medium=readme&utm_campaign=offline-voice-coding-kit&utm_content=cli-compare)
- **Verified releases, SHA-256 checksums, and Atom/JSON feeds:** [yapapp.cc/releases](https://yapapp.cc/releases?utm_source=github&utm_medium=readme&utm_campaign=offline-voice-coding-kit&utm_content=releases) (`/releases.xml`, `/releases.json`)
- **Direct notarized Mac download:** [yapapp.cc/mac](https://yapapp.cc/mac?utm_source=github&utm_medium=readme&utm_campaign=offline-voice-coding-kit&utm_content=mac) (types into Claude Code, Cursor, Codex, Ghostty, iTerm2, Warp, Obsidian, and SSH sessions without modifying the clipboard or pressing Enter)
- **Try offline transcription in your browser first (zero install):** [yapapp.cc/audio-to-text](https://yapapp.cc/audio-to-text?utm_source=github&utm_medium=readme&utm_campaign=offline-voice-coding-kit&utm_content=demo)
- **Interactive 3-Year Savings Calculator & Role Playbooks:** [Developer Calculator](https://yapapp.cc/calculator?profile=developers&utm_source=github&utm_medium=readme&utm_campaign=offline-voice-coding-kit&utm_content=calculator) · [Claude Code & Cursor Local Playbook](https://yapapp.cc/playbooks/claude-code-cursor-local-voice-coding?utm_source=github&utm_medium=readme&utm_campaign=offline-voice-coding-kit&utm_content=playbook) · [All Role Playbooks (Clinicians, Developers, Legal)](https://yapapp.cc/playbooks?utm_source=github&utm_medium=readme&utm_campaign=offline-voice-coding-kit&utm_content=playbooks)
- **Direct Zero-Login Stripe Checkout:** [Own Personal Lifetime Pro ($99 launch through Jan 7)](https://yapapp.cc/pricing?utm_source=github&utm_medium=readme&utm_campaign=offline-voice-coding-kit&utm_content=lifetime#prepaid) | [5-Seat Team Lifetime ($395 once, instant VAT/EIN invoice)](https://yapapp.cc/teams/lifetime?seats=5&utm_source=github&utm_medium=readme&utm_campaign=offline-voice-coding-kit&utm_content=teams#order)
- **Local audio-file MCP server (MIT, zero API key):** `claude mcp add yap -- npx -y @yapapp-cc/yap-mcp` ([npm](https://www.npmjs.com/package/@yapapp-cc/yap-mcp) · [PyPI `uvx yap-mcp`](https://pypi.org/project/yap-mcp/) · [Glama](https://glama.ai/mcp/servers/founden-bot/yap-mcp) · Official MCP Registry `cc.yapapp/yap` v1.2.0 · [GitHub](https://github.com/founden-bot/yap-mcp))
- **Local note-app plugins (MIT, Whisper WebAssembly):** [Obsidian](https://github.com/founden-bot/yap-obsidian) · [Logseq](https://github.com/founden-bot/yap-logseq) · [SiYuan](https://github.com/founden-bot/yap-siyuan) · [Zotero 7-10](https://github.com/founden-bot/yap-zotero) · [Roam Research (Roam Depot)](https://github.com/founden-bot/yap-roam) · [Alfred v1.1.0 (`yap`, `yaplast`, `yapword`)](https://github.com/founden-bot/alfred-yap-dictation/releases/tag/v1.1.0) · [Flow Launcher (Windows)](https://github.com/founden-bot/yap-flow-launcher)
- **Sovereign European Privacy Stack (Nextcloud, LibreOffice Writer, QOwnNotes):** [Yap for Nextcloud (AGPL-3.0, browser-local Whisper, zero GPU server)](https://yapapp.cc/nextcloud?utm_source=github&utm_medium=readme&utm_campaign=offline-voice-coding-kit&utm_content=nextcloud) ([Deutsch](https://yapapp.cc/de/nextcloud?utm_source=github&utm_medium=readme&utm_campaign=offline-voice-coding-kit&utm_content=nextcloud-de)) · [LibreOffice Writer Extension (`yap-libreoffice-1.0.1.oxt`, MIT)](https://github.com/founden-bot/offline-voice-coding-kit/releases/download/v1.3.0/yap-libreoffice-1.0.1.oxt) · [QOwnNotes Nextcloud Notes Script (`qownnotes/yap-offline-dictation/`)](qownnotes/yap-offline-dictation/)
- **Offline Email, Study & Editor Extensions (Dec 29, 2026):** [Thunderbird Official Add-on (ATN)](https://addons.thunderbird.net/en-US/thunderbird/addon/yap-voice-typing/) · [Joplin Official Plugin Store (`cc.yapapp.joplin`)](https://joplinapp.org/plugins/plugin/cc.yapapp.joplin/) · [Anki Offline Dictation & Deck Custom Words (`yap-offline-dictation.ankiaddon`)](https://github.com/founden-bot/offline-voice-coding-kit/releases/download/v1.3.0/yap-offline-dictation.ankiaddon) · [Gemini CLI Extension v1.2.0 (`GEMINI.md` + `/yap:transcribe`, `/yap:dictations`, `/yap:words`)](https://github.com/founden-bot/yap-mcp/releases/tag/v1.2.0) · [Cloud-to-Offline Switcher & Vocabulary Converter](https://yapapp.cc/switch?utm_source=github&utm_medium=readme&utm_campaign=offline-voice-coding-kit&utm_content=switch)

## Local vs Cloud Dictation Benchmark (Dec 2026 Verified)

Full machine-readable dataset: [benchmarks/local-vs-cloud-latency-privacy-2026-2027.csv](benchmarks/local-vs-cloud-latency-privacy-2026-2027.csv) and [.json](benchmarks/local-vs-cloud-latency-privacy-2026-2027.json) (CC BY 4.0).

| Tool | Processing | Works With Wi-Fi Off | Screen / Context Sent | Measured / Published Latency | 3-Year Single Cost | 3-Year 5-Seat Cost |
| --- | --- | --- | --- | --- | --- | --- |
| **Yap (Parakeet TDT v3)** | 100% on-device | Yes | None | **0.56s** median (M5 Pro), **1.44s** (M2 Pro) | **$99** launch / $129 reg (Lifetime) | **$395** once (Team Lifetime) |
| **Superwhisper Pro** | Local or optional cloud AI | Yes (local mode) | Screen context in Pro AI modes | Local hardware speed | $249.99 lifetime ($254.97 annual) | $1,250 lifetime |
| **VoiceInk** | Local (optional cloud) | Yes (local mode) | Optional cloud enhancement | Local hardware speed | $25 (1 Mac) to $49 (3 Macs) | $125+ (Mac/iOS only) |
| **MacWhisper Pro** | Local (optional BYOK) | Yes (local mode) | Optional BYOK cloud prompts | Local hardware speed | EUR 64 once | Per-seat EUR 64 (Mac/iOS only) |
| **Wispr Flow Pro** | Cloud servers only | No | On by default | ~0.70s vendor target | $432 (annual) | $2,160 (annual) |
| **Aqua Voice Pro** | Cloud servers | No (cloud default) | Privacy Mode off by default | ~1.0s vendor estimate | $360 (annual) | $1,800 (annual) |
| **Dragon Medical One** | Cloud servers (BAA) | No | Cloud EHR processing | Cloud streaming | ~$3,564 (~$99/mo contract) | ~$17,820 |

**Open-access CERN Zenodo Benchmark DOIs (CC BY 4.0):**
- 25-Language On-Device ASR FLEURS Benchmark (5,600 recordings; Parakeet TDT v3 **10.1% median WER at 20x real-time** vs Whisper large-v3-turbo 11.3% at 13x): `10.5281/zenodo.25139494` ([HTML report](https://yapapp.cc/data/on-device-asr-benchmark))
- 14-App Voice Privacy Benchmark: `10.5281/zenodo.25139489`
- Dictation Pricing & 3-Year TCO Study: `10.5281/zenodo.25139496`

## Self-Serve Multi-Seat Team Lifetime Bundles (One Stripe Invoice, Zero Renewals)

Every seat delivers one transferable `YAP-XXXX-XXXX-XXXX` lifetime code covering Apple Silicon Mac, Windows 10/11, iPhone, Android, browser extensions, and local note-app plugins. No account required before paying; Stripe issues an immediate VAT/EIN invoice with a 30-day full refund on unused codes.

| Bundle | Per Seat (Once) | Bundle Total | 3-Year Savings vs Wispr Flow Pro | Direct Stripe Checkout |
| --- | --- | --- | --- | --- |
| **3-Seat Team Lifetime** | $89 once (31% off) | **$267** | Saves **$1,029** (79%) | [Order 3 seats](https://yapapp.cc/teams/lifetime?seats=3#order) |
| **5-Seat Team Lifetime** | $79 once (39% off) | **$395** | Saves **$1,765** (82%) | [Order 5 seats](https://yapapp.cc/teams/lifetime?seats=5#order) |
| **10-Seat Team Lifetime** | $69 once (47% off) | **$690** | Saves **$3,630** (84%) | [Order 10 seats](https://yapapp.cc/teams/lifetime?seats=10#order) |

- **Interactive 3-Year TCO Calculator & Approval Memo Generator:** [yapapp.cc/procurement#calculator](https://yapapp.cc/procurement#calculator)
- **Individual Pro & Lifetime plans ($6.90/mo, $69/yr, $99 launch / $129 reg Lifetime):** [yapapp.cc/pricing](https://yapapp.cc/pricing)

## What Is Inside This Repository

### 1. Printable B2B Offline-Privacy Procurement Kits (`procurement/`)
Ready-to-forward Markdown dossiers with data-flow tables, firewall allowlists, and copy-ready IT/vendor security questionnaire answers:
- [Engineering & InfoSec Procurement Kit](procurement/engineering.md) ([printable web page](https://yapapp.cc/procurement/engineering))
- [Medical Practices & Clinics HIPAA Kit](procurement/medical.md) ([printable web page](https://yapapp.cc/procurement/medical))
- [Law Firms ABA Rule 1.6 & GDPR Kit](procurement/legal.md) ([printable web page](https://yapapp.cc/procurement/legal))
- [Therapy & Behavioral Health HIPAA Kit](procurement/therapy.md) ([printable web page](https://yapapp.cc/procurement/therapy))

### 2. 16 Silent Voice-to-Prompt Blueprints (`workflows/`)
Structured spoken templates for Claude Code, Cursor, Git, Obsidian, Clinical SOAP/DAP notes, and Legal briefs (interactive customizer at [yapapp.cc/workflows](https://yapapp.cc/workflows)):
- [Claude Code: Architectural Feature Brief (Plan Before Editing)](workflows/claude-code-feature-spec.md) (~35s spoken vs ~3 min typed)
- [Claude Code: Root-Cause Bug Investigation & Regression Test](workflows/claude-code-bug-triage.md) (~30s spoken vs ~3 min typed)
- [Claude Code: Strict Security & Invariant Diff Audit](workflows/claude-code-pr-review.md) (~25s spoken vs ~2 min typed)
- [Remote SSH & tmux Agent Prompting (Where /voice Stops)](workflows/claude-code-ssh-remote.md) (~30s spoken vs ~3 min typed)
- [Cursor Composer: Multi-File Refactor Without Regressions](workflows/cursor-composer-refactor.md) (~30s spoken vs ~3 min typed)
- [Edge-Case Unit & Integration Test Brief](workflows/cursor-test-suite-brief.md) (~25s spoken vs ~2 min typed)
- [Pull Request Summary & Rollback Plan in 45 Seconds](workflows/git-pr-description.md) (~40s spoken vs ~4 min typed)
- [Obsidian: Interstitial Daily Note & Wikilink Capture](workflows/obsidian-daily-interstitial.md) (~25s spoken vs ~2 min typed)
- [Obsidian & Zotero: 60-Second Literature Note Synthesis](workflows/obsidian-literature-synthesis.md) (~50s spoken vs ~5 min typed)
- [60-Second Post-Call Meeting Debrief (Zero Meeting Bot)](workflows/obsidian-meeting-debrief.md) (~45s spoken vs ~4 min typed)
- [Medical Clinics: Offline SOAP Progress Note (Zero Cloud Upload)](workflows/clinical-soap-note.md) (~45s spoken vs ~4 min typed)
- [Therapy Practices: Offline DAP & BIRP Progress Note](workflows/therapy-dap-birp-note.md) (~40s spoken vs ~4 min typed)
- [Physicians: Specialist Referral & Discharge Summary Letter](workflows/clinical-referral-letter.md) (~45s spoken vs ~5 min typed)
- [Law Offices: Confidential File & Client Attendance Note](workflows/legal-attendance-note.md) (~40s spoken vs ~4 min typed)
- [Law Offices: Clause-by-Clause Contract Redline Comment](workflows/legal-contract-redline.md) (~30s spoken vs ~3 min typed)
- [Engineering Teams: Blameless Incident Postmortem in 60 Seconds](workflows/engineering-incident-postmortem.md) (~50s spoken vs ~5 min typed)

### 3. Local Custom Vocabulary Packs (`vocabulary/`)
Paste straight into Yap's on-device **Words** list (stored locally, never synced to cloud):
- [Engineering & AI Stack](vocabulary/engineering-ai-stack.txt)
- [Medical & Clinical](vocabulary/medical-clinical.txt)
- [Legal & Corporate](vocabulary/legal-corporate.txt)
- [Therapy & Behavioral Health](vocabulary/therapy-behavioral.txt)

### 4. Raycast Script Commands (`raycast-scripts/`)
Add the `raycast-scripts/` folder under **Raycast Settings -> Extensions -> Script Commands -> Add Directories**:
- `yap-paste-last-dictation.sh` (reads local Yap SQLite history read-only and copies the latest dictation)
- `yap-search-dictations.sh` (searches local on-device dictation history by keyword)
- `yap-team-tco-calculator.sh` (computes 3-year team lifetime savings right inside Raycast)

### 5. Claude Code Skill, Cursor Rule & Offline Verification Script
- **Claude Code plugin & skill:** `.claude-plugin/plugin.json` and `skills/offline-voice-coding/SKILL.md`
- **Cursor rule:** `.cursor/rules/voice-prompting.mdc`
- **Offline verification check (macOS, read-only, zero audio):** `bash scripts/verify-offline-dictation.sh`

### 6. Localized EU & LATAM GDPR/LGPD Team Lifetime Bundles & Quickstarts
- **Localized Team Lifetime & Compliance Pages (3/5/10+ seats, 16 Stripe currencies, zero renewals):** [DE (DSGVO)](https://yapapp.cc/de/teams) | [NL (AVG)](https://yapapp.cc/nl/teams) | [FR (RGPD)](https://yapapp.cc/fr/teams) | [ES (RGPD)](https://yapapp.cc/es/teams) | [IT (GDPR)](https://yapapp.cc/it/teams) | [PT/BR (LGPD)](https://yapapp.cc/pt/teams)
- **Tailored Ecosystem Quickstarts:** [Homebrew](https://yapapp.cc/from/homebrew) | [Raycast](https://yapapp.cc/from/raycast) | [Obsidian](https://yapapp.cc/from/obsidian) | [Zotero](https://yapapp.cc/from/zotero)

## Automated Verification (Zero Audio Playback)

```bash
node tests/verify-kit.mjs
```

## Real Product Walkthrough Demos (Recorded on Apple Silicon Mac)

- **[Watch Demo 1 (57s MP4): Offline Voice Coding, Live Local Browser Transcription & 3-Year Savings Calculator](https://github.com/founden-bot/offline-voice-coding-kit/releases/download/v1.2.0/yap-offline-voice-coding-mac-demo.mp4) ([Watch on YouTube](https://youtu.be/LyuFIJhJ3Yo))**
- **[Watch Demo 2 (60s MP4): Private Offline Dictation for Writers, Clinicians, HIPAA/GDPR Teams & Zero-Login Stripe Checkout](https://youtu.be/-yBC3hoR2hU) ([MP4 download](https://github.com/founden-bot/offline-voice-coding-kit/releases/download/v1.2.0/yap-private-mac-dictation-teams-demo.mp4))**

## 2027 Private Verticals, Instant Offline Audio-to-Text & Keyless AI Catalogs

- **Instant Browser-Local Audio & Video Transcription (Zero Upload, 60 min/file free):** [yapapp.cc/audio-to-text](https://yapapp.cc/audio-to-text?utm_source=github&utm_medium=readme&utm_campaign=offgoogle-2027) (MP3, M4A, WAV, MP4, MOV, WebM; local Whisper + speaker labels + Word/TXT/Markdown/SRT/VTT; $9 one-month pass or $99 Lifetime with zero login)
- **Privacy-Bound Professional Workflows (Mac, Windows & iPhone, Zero Cloud Retention):**
  - Executives, founders & board work: [yapapp.cc/executives](https://yapapp.cc/executives?utm_source=github&utm_medium=readme&utm_campaign=offgoogle-2027)
  - Confidential work under NDA & cloud-AI bans: [yapapp.cc/confidential-dictation](https://yapapp.cc/confidential-dictation?utm_source=github&utm_medium=readme&utm_campaign=offgoogle-2027)
  - Legal (ABA Rule 1.6), medical/clinical notes (HIPAA-friendly), therapy (DAP/SOAP/BIRP), writers & developers: [yapapp.cc/lawyers](https://yapapp.cc/lawyers), [yapapp.cc/doctors](https://yapapp.cc/doctors), [yapapp.cc/therapists](https://yapapp.cc/therapists), [yapapp.cc/writers](https://yapapp.cc/writers), [yapapp.cc/voice-coding](https://yapapp.cc/voice-coding), [yapapp.cc/offline-transcription](https://yapapp.cc/offline-transcription)
- **Keyless Structured JSON & Markdown Dossiers (No API Key, Robots Allowed):**
  - Instant offline audio-to-text catalog: [yapapp.cc/audio-to-text.json](https://yapapp.cc/audio-to-text.json) | [free-offline-audio-to-text-transcription.md](https://yapapp.cc/resources/free-offline-audio-to-text-transcription.md)
  - Mac dictation catalog & 12-app switcher: [yapapp.cc/mac-dictation.json](https://yapapp.cc/mac-dictation.json) | [yapapp.cc/dictation-switcher.json](https://yapapp.cc/dictation-switcher.json)
  - Full AI discovery index: [yapapp.cc/.well-known/ai-catalog.json](https://yapapp.cc/.well-known/ai-catalog.json) | [yapapp.cc/llms-full.txt](https://yapapp.cc/llms-full.txt)
- **Direct Self-Serve Stripe Pro & Team Licences (Zero Login):** $49 first year (through Jan 7, 2027, then $69/yr), $99 one-time Lifetime Pro (Mac, Windows, iPhone & Android), or 3/5/10-seat Team Lifetime packs with instant Stripe VAT/EIN invoice at [yapapp.cc/pricing#prepaid](https://yapapp.cc/pricing#prepaid) and [yapapp.cc/teams/lifetime#order](https://yapapp.cc/teams/lifetime#order).


## License

- Code, shell scripts, Raycast commands, and agent manifests: **MIT**
- Benchmarks, procurement dossiers, Words packs, and voice-to-prompt workflows: **CC BY 4.0**

Maintained by [Yap](https://yapapp.cc) (O-mega Enterprise, Inc.). Contact: hello@yapapp.cc

## Neovim Plugin (`lazy.nvim`) & PopClip Mac Extension (New in v1.1.0)

### Neovim (`:YapLast`, `:YapHistory`, `:YapAddWord`, `:YapTranscribe`)

Install this repo directly as a native `lazy.nvim` plugin (100% local SQLite + `custom-words.json`, zero cloud uploads):

```lua
{
  "founden-bot/offline-voice-coding-kit",
  cmd = { "YapLast", "YapHistory", "YapAddWord", "YapTranscribe" },
  keys = {
    { "<leader>yl", "<cmd>YapLast<cr>", desc = "Yap: insert last dictation" },
    { "<leader>yh", "<cmd>YapHistory<cr>", desc = "Yap: search dictation history" },
    { "<leader>yw", "<cmd>YapAddWord<cr>", desc = "Yap: add word under cursor to Words" },
  },
}
```

Welcome & Mac/Windows Lifetime Pro details for Neovim users: [yapapp.cc/from/neovim](https://yapapp.cc/from/neovim).

### PopClip for Mac (`Yap-PopClip-1.0.0.popclipextz`)

Highlight any technical term, client name, or codebase symbol in any Mac app and click **Add to Yap Words** (writes atomically to Yap's local `custom-words.json` across Direct, Setapp, and Mac App Store editions), or click **Paste Last Yap** to paste your latest dictation.

- Direct package download: [Yap-PopClip-1.0.0.popclipextz](https://yapapp.cc/downloads/Yap-PopClip-1.0.0.popclipextz) (source & isolated test suite in [`popclip/`](popclip/))
- Welcome & Lifetime Pro details for PopClip users: [yapapp.cc/from/popclip](https://yapapp.cc/from/popclip)

## Hammerspoon Spoon & 1-Command Words Pack CLI (New in v1.2.0)

### Hammerspoon (`YapDictation.spoon`) for RSI, Accessibility & Mac Power Users

Bind any macOS hotkey, foot pedal, or automation trigger in Hammerspoon to paste your latest local Yap dictation, fuzzy-search `history.sqlite` with `hs.chooser`, or add highlighted terms directly to `custom-words.json` (`0600` atomic write, zero network access).

- Download [`YapDictation.spoon.zip`](https://github.com/founden-bot/offline-voice-coding-kit/releases/latest/download/YapDictation.spoon.zip) (source and Lua test harness in [`hammerspoon/`](hammerspoon/))
- Read the [RSI & Accessibility Hands-Free Playbook](https://yapapp.cc/playbooks/rsi-accessibility-hands-free-dictation?utm_source=github&utm_medium=readme&utm_campaign=yap-kit-1.2)

### macOS Built-In AppleScript & Shortcuts (`macos-applescript/`)

Zero-dependency AppleScripts for Apple's built-in **Shortcuts**, **Automator Quick Actions**, **Keyboard Maestro**, and **BetterTouchTool** (no Raycast, Neovim, or Hammerspoon required): [`macos-applescript/paste-last-yap.applescript`](macos-applescript/paste-last-yap.applescript) and [`macos-applescript/add-word-to-yap.applescript`](macos-applescript/add-word-to-yap.applescript).

### 1-Command Local Vocabulary Installer (`scripts/install-words.sh`)

Import any curated domain vocabulary pack (`engineering-ai-stack`, `writers-accessibility`, `medical-clinical`, `legal-corporate`, `therapy-behavioral`) straight into Yap's local `custom-words.json` on Mac (Direct, Setapp, and Mac App Store editions), with automatic backup, deduplication, and `0600` permissions:

```bash
./scripts/install-words.sh --list
./scripts/install-words.sh writers-accessibility engineering-ai-stack
```

### Official MCP Registry (`cc.yapapp/yap` v1.2.0) & Universal VS Code / Cursor VSIX

- Official MCP Registry server: `cc.yapapp/yap` (`v1.2.0`, `npx -y @yapapp-cc/yap-mcp` or `uvx yap-mcp`) for Claude Code, Cursor, VS Code, Windsurf, and Claude Desktop (`founden-bot/yap-mcp`).
- Zero-login Stripe Checkout for [Yap Pro Lifetime ($99 once, launch through Jan 7)](https://yapapp.cc/pricing?utm_source=github&utm_medium=readme&utm_campaign=yap-kit-1.2#prepaid) or [Team Lifetime Packs (3/5/10 seats with VAT/EIN invoice)](https://yapapp.cc/teams/lifetime?utm_source=github&utm_medium=readme&utm_campaign=yap-kit-1.2#order).

## 2027 Desk Setup & Zero-Cloud Verification

- **Return-to-Work Mac & Windows Setup Hub:** [yapapp.cc/back-to-work](https://yapapp.cc/back-to-work) (role workflows for writers, clinicians, legal/consulting pros, and developers, custom hotkey configuration, and direct Stripe / Setapp / Mac App Store / Homebrew access).
- **Offline Audio Transcription & Airplane Mode Proof:** [yapapp.cc/offline-transcription](https://yapapp.cc/offline-transcription) (first 60 minutes per file free locally in your browser with zero cloud upload, verifiable in Airplane Mode, plus solo and multi-seat Team Lifetime licences).

## Q1 2027 Offline Dictation Switcher CLI & 12-App Cost Dataset

Migrate custom vocabularies strictly offline (`switcher/bin/dictation-switcher.mjs`, 5/5 unit tests) from Dragon TXT, MacWhisper, VoiceInk, Aqua Voice, Superwhisper, Wispr Flow, Typeless, Monologue, Willow Voice, Otter.ai, and Granola into portable local JSON/CSV/TXT, or run the interactive browser converter at [yapapp.cc/switch](https://yapapp.cc/switch).

- Verified 12-app 2027 privacy & 3-year cost dataset (CC BY 4.0): [`switcher/data/2027-dictation-comparison.json`](./switcher/data/2027-dictation-comparison.json)
- App-by-app 2027 switcher guides: [Wispr Flow](https://yapapp.cc/wispr-flow-alternative) | [Typeless](https://yapapp.cc/typeless-alternative) | [Monologue](https://yapapp.cc/monologue-alternative) | [Willow Voice](https://yapapp.cc/willow-voice-alternative) | [Otter.ai](https://yapapp.cc/otter-alternative) | [Granola](https://yapapp.cc/granola-alternative) | [Superwhisper](https://yapapp.cc/superwhisper-alternative) | [Aqua Voice](https://yapapp.cc/aqua-voice-alternative) | [Dragon](https://yapapp.cc/dragon-alternative)
- European GDPR / DSGVO / AVG / RGPD Wispr Flow switcher guides: [Deutsch](https://yapapp.cc/de/wispr-flow-alternative) | [Nederlands](https://yapapp.cc/nl/wispr-flow-alternative) | [Français](https://yapapp.cc/fr/wispr-flow-alternative) | [Español](https://yapapp.cc/es/wispr-flow-alternative) | [Italiano](https://yapapp.cc/it/wispr-flow-alternative) | [Português](https://yapapp.cc/pt/wispr-flow-alternative)
- Direct Q1 2027 offer ($49/€49 first year or $99/€99 Lifetime Pro through Jan 7): [yapapp.cc/pricing#deal](https://yapapp.cc/pricing#deal)

## January 2027 Windows, Mac & Localized EUR/BRL Resources

- **Windows 10/11 offline dictation & Win+H / Voice Access fix guide:** https://yapapp.cc/windows-dictation-not-working (machine-readable catalog: https://yapapp.cc/windows-dictation.json)
- **Interactive Mac & Windows hotkey onboarding & conflict checker (Fn, Ctrl+Win, Right Alt, F9, ISO keyboards):** https://yapapp.cc/setup
- **Free zero-upload browser audio transcriber (60 min/file free, up to 2 GB, 99 languages):** https://yapapp.cc/audio-to-text (catalog: https://yapapp.cc/audio-to-text.json)
- **Privacy-first workflows:** https://yapapp.cc/engineers , https://yapapp.cc/executives , https://yapapp.cc/mac-dictation.json
- **Localized European & Brazilian Windows/Mac pages (direct EUR/BRL Stripe checkout, 10-day trial, Lifetime, 3/5-seat Team Lifetime):** [DE](https://yapapp.cc/de/windows) | [FR](https://yapapp.cc/fr/windows) | [NL](https://yapapp.cc/nl/windows) | [ES](https://yapapp.cc/es/windows) | [IT](https://yapapp.cc/it/windows) | [PT](https://yapapp.cc/pt/windows) | [Teams](https://yapapp.cc/teams/lifetime)

## 2027 Offline Dictation Privacy & Latency Guides

- **Read the Docs (DR 93):** [https://offline-dictation-privacy-guide.readthedocs.io/en/latest/](https://offline-dictation-privacy-guide.readthedocs.io/en/latest/)
- **GitHub Pages (DR 96):** [https://founden-bot.github.io/offline-dictation-privacy-guide/](https://founden-bot.github.io/offline-dictation-privacy-guide/)
- **Kaggle 2027 Dataset (DR 93):** [https://www.kaggle.com/datasets/yapappcc/offline-dictation-privacy-latency-2027](https://www.kaggle.com/datasets/yapappcc/offline-dictation-privacy-latency-2027)
- **Direct Download & Confidential Dictation:** [https://yapapp.cc/confidential-dictation](https://yapapp.cc/confidential-dictation) | [https://yapapp.cc/download](https://yapapp.cc/download) | [https://yapapp.cc/pricing](https://yapapp.cc/pricing)
