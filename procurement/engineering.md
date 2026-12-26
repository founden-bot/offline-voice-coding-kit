# Engineering & InfoSec Offline Dictation Procurement Kit

> Voice coding for Claude Code, Cursor, and SSH terminals with zero cloud audio or screen capture.

- **Audience:** VPs of Engineering, Staff Engineers, CISOs, and IT Procurement
- **Canonical printable page:** https://yapapp.cc/procurement/engineering
- **Full IT security specification:** https://yapapp.cc/security
- **Direct self-serve Stripe checkout (5 lifetime seats, $395 once):** https://yapapp.cc/teams/lifetime?seats=5#order
- **Legal operator:** O-mega Enterprise, Inc. (Delaware C corporation, file 5303497)

## Executive Summary

Cloud dictation tools like Wispr Flow upload audio to vendor servers and read on-screen code context by default. Yap runs speech recognition 100% locally on each engineer's Apple Silicon Mac (0.56s median latency on M5 Pro, 1.44s on M2 Pro), works over SSH without pressing Enter, and ships as a one-time Multi-Seat Team Lifetime Bundle.

## Key Reasons Teams Switch

- Zero screen-capture or clipboard snooping: safe for pre-release codebases, customer tickets, and internal architecture specs.
- Works over SSH, tmux, Ghostty, iTerm2, Warp, Claude Code, Cursor, VS Code, and JetBrains without auto-submitting prompts.
- One-time Stripe invoice ($267 for 3 seats, $395 for 5 seats, $690 for 10 seats) replaces $2,160+ in 3-year Wispr Flow subscriptions.
- Includes local Words custom vocabulary and MIT-licensed local MCP server (founden-bot/yap-mcp) for offline audio file transcription.

## Compliance & Risk Posture (Source-Code IP Protection, SOC 2 Vendor Minimalism & Zero-Upload Architecture)

Because audio, transcripts, custom Words (repo and symbol names), and screen pixels never leave the workstation, Yap introduces zero third-party AI subprocessor exposure for proprietary code or architecture discussions. Direct Mac builds are signed with Apple Developer ID and notarized by Apple; Homebrew installation is reproducible via brew install --cask founden-bot/tap/yap.

## Deployment & Licence Delivery

Install via Homebrew Cask (brew tap founden-bot/tap && brew install --cask founden-bot/tap/yap) or direct notarized Mac build; Windows teams can deploy the Microsoft Store build via Intune. Each engineer redeems one transferable YAP-XXXX lifetime code under their work email.

## Data-Flow & Network Allowlist

| Data Category | Behavior | Destination |
| --- | --- | --- |
| Spoken audio & dictated text | Recognized 100% locally on Apple Silicon (NVIDIA Parakeet TDT 0.6B v3) or Windows CPU. Never uploaded, logged, or sent to any AI provider. | On-device only (zero network transfer) |
| Custom vocabulary (Words) & history | Stored strictly in local device storage until deleted by the user. Never synced to vendor servers. | Local device storage only |
| Screen content & clipboard | Never read or uploaded. Direct Mac and Windows editions insert text at the cursor without reading open windows. | Not accessed |
| Speech model download (one-time) | Downloaded once during initial setup (~670 MB) with SHA-256 verification. Dictation runs fully offline afterward. | huggingface.co / *.hf.co (one-time) |
| Account & licence check (direct edition) | Email address, plan status, device OS/model, and daily dictation count only. Zero-server Mac App Store and Setapp editions make no account checks at all. | yapapp.cc (HTTPS; AWS us-east-2 Neon DB) |
| Billing & VAT/EIN invoices | Processed by Stripe Checkout with company name, billing address, and VAT/tax ID collected directly on Stripe. | stripe.com (card details never touch Yap) |

## 3-Year TCO Snapshot (5 Seats, USD)

- **Yap Team Lifetime (5 seats):** $395 once ($79/seat, zero renewals)
- **Wispr Flow Pro (5 seats, 3 years):** $2,160 ($12/seat/mo billed annually ($15/mo monthly))
- **3-year savings:** $1,765 (82%, break-even in month 7)

## IT & Vendor Security Questionnaire (Copy-Ready Answers)

### Does Yap capture screenshots, active editor text, or clipboard contents like cloud voice tools?

No. Yap never reads screen pixels, active window text, or clipboard contents. It converts microphone audio into text locally on the Mac or Windows machine and types the result at the active cursor.

### Can we verify offline operation before approving a team rollout?

Yes. Complete the one-time speech model download, turn Wi-Fi and Ethernet completely off, and dictate into a local editor or terminal. Recognition continues with zero network traffic and zero errors.

### Which outbound domains does the desktop app need on a corporate firewall?

During first setup, huggingface.co (*.hf.co) for the one-time speech model download, and yapapp.cc for licence verification and signed updates (github.com for Windows installer updates). No audio or transcript bytes ever travel over any endpoint.

### Does Yap hold SOC 2 Type II or ISO 27001 certification?

Yap itself holds no SOC 2 or ISO 27001 certificate because it does not process or store customer content on its servers. Its account database provider (Neon on AWS us-east-2) is SOC 2 Type II and ISO 27001 certified and stores only email, plan status, and device IDs.

### Can we reassign a lifetime seat when an engineer leaves the company?

Yes. Reply to your team licence email with the YAP-XXXX code and the incoming engineer's work email, and we transfer the lifetime seat at no extra charge. Unused codes carry a 30-day full refund.

### Does one team seat cover both Mac and Windows plus mobile?

Yes. Each lifetime seat unlocks Apple Silicon Mac, Windows 10/11 (x64 and Arm64), iPhone, Android, browser extensions, and our MIT Obsidian, Logseq, SiYuan, and Zotero plugins under one email.

## Order Self-Serve on Stripe

- **3-Seat Team Lifetime Bundle:** $267 once ($89/seat) -> https://yapapp.cc/teams/lifetime?seats=3#order
- **5-Seat Team Lifetime Bundle:** $395 once ($79/seat) -> https://yapapp.cc/teams/lifetime?seats=5#order
- **10-Seat Team Lifetime Bundle:** $690 once ($69/seat) -> https://yapapp.cc/teams/lifetime?seats=10#order

