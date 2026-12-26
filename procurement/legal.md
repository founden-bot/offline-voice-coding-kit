# Law Firm & Legal Department Offline Dictation Procurement Kit

> Attorney-client privileged dictation that never leaves the lawyer's Mac or PC.

- **Audience:** Managing Partners, Legal Ops, General Counsel, and Legal IT
- **Canonical printable page:** https://yapapp.cc/procurement/legal
- **Full IT security specification:** https://yapapp.cc/security
- **Direct self-serve Stripe checkout (5 lifetime seats, $395 once):** https://yapapp.cc/teams/lifetime?seats=5#order
- **Legal operator:** O-mega Enterprise, Inc. (Delaware C corporation, file 5303497)

## Executive Summary

Draft attendance notes, engagement letters, briefs, and contract redlines by voice without exposing privileged client matters to cloud dictation servers or third-party LLMs. Own permanent team seats outright on one Stripe VAT/EIN invoice.

## Key Reasons Teams Switch

- Zero cloud audio, zero third-party LLM rewriting, and zero model training on privileged client communications.
- No GDPR Data Processing Agreement (DPA) required for dictated content because O-mega Enterprise, Inc. never receives dictated text or audio.
- Local custom vocabulary (Words) spells party names, statutes, case citations, and matter codes accurately without syncing to the cloud.
- Replaces $2,160+ in 3-year cloud subscriptions for 5 attorneys with a single $395 lifetime invoice (82% 3-year savings vs Wispr Flow).

## Compliance & Risk Posture (ABA Model Rule 1.6 Confidentiality, GDPR Controller Minimalism & Zero Cloud Retention)

Under ABA Model Rule 1.6 and EU/UK GDPR, routing privileged client audio through cloud dictation vendors triggers subprocessor reviews, data processing agreements, and retention audits. With Yap, audio, transcripts, and client-name Words stay 100% on the lawyer's machine. O-mega Enterprise, Inc. is never a processor of dictated personal or privileged data, and Mac App Store / Setapp editions make zero account requests to our servers.

## Deployment & Licence Delivery

Order 3, 5, 10, or up to 200 lifetime seats directly on Stripe with instant VAT/tax invoice. Deploy notarized Mac builds, Microsoft Store Windows builds (Intune-ready), or Philips SpeechMike-compatible direct installs for partners migrating off Dragon.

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

### Does Yap require a GDPR Data Processing Agreement (DPA) for client dictation?

Not for dictated content. Because voice recordings, transcripts, and custom Words never leave the attorney's computer or phone, O-mega Enterprise, Inc. never processes client data on your firm's behalf. Our server stores only the firm member's account email, plan, and device IDs.

### Is there an edition that makes zero network requests to Yap's servers?

Yes. The Mac App Store edition (Apple sandboxed) and Setapp edition make no account or subscription requests to our servers at all. For direct multi-seat firm licences, only minimal licence status checks run over HTTPS.

### Can lawyers dictate into Microsoft Word, iManage, Clio, and Outlook?

Yes. Yap inserts text at the active cursor in Word, Outlook, Mail, Clio, NetDocuments, browser portals, and PDF editors without modifying the clipboard.

### How does Yap handle European languages and cross-border legal matters?

On-device NVIDIA Parakeet TDT 0.6B v3 automatically detects 25 European languages (including English, German, French, Dutch, Spanish, Italian, Polish, and Portuguese) with zero manual switching.

### Can our firm pay by bank transfer instead of credit card?

Orders from 3 to 200 seats can check out immediately on Stripe with automatic VAT/tax invoice generation. For 10 or more seats, we also accept bank transfer against a formal invoice by email.

### What happens if an associate leaves the firm?

Reply to your team licence email with the associate's YAP-XXXX code and the incoming colleague's work email, and we reassign the lifetime seat at no charge.

## Order Self-Serve on Stripe

- **3-Seat Team Lifetime Bundle:** $267 once ($89/seat) -> https://yapapp.cc/teams/lifetime?seats=3#order
- **5-Seat Team Lifetime Bundle:** $395 once ($79/seat) -> https://yapapp.cc/teams/lifetime?seats=5#order
- **10-Seat Team Lifetime Bundle:** $690 once ($69/seat) -> https://yapapp.cc/teams/lifetime?seats=10#order

