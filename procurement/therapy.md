# Therapy & Behavioral Health Offline Dictation Procurement Kit

> Speak DAP, SOAP, and BIRP progress notes offline without cloud AI listening to client sessions.

- **Audience:** Group Practice Owners, Psychologists, LCSWs, and Counselors
- **Canonical printable page:** https://yapapp.cc/procurement/therapy
- **Full IT security specification:** https://yapapp.cc/security
- **Direct self-serve Stripe checkout (5 lifetime seats, $395 once):** https://yapapp.cc/teams/lifetime?seats=5#order
- **Legal operator:** O-mega Enterprise, Inc. (Delaware C corporation, file 5303497)

## Executive Summary

Many cloud AI note tools record sessions or upload client narratives to cloud LLMs. Yap lets clinicians dictate concise post-session DAP, SOAP, BIRP, or GIRP notes 100% locally on Mac, Windows, or phone, with zero audio uploaded and one-time group practice pricing.

## Key Reasons Teams Switch

- Zero session audio or client names ever leave the therapist's Mac, Windows PC, or phone.
- Works seamlessly inside SimplePractice, TherapyNotes, Jane App, and local EHR portals with no browser plugin required.
- Pairs with our offline DAP/BIRP/SOAP spoken note blueprints (/workflows/therapy-dap-birp-note) and local Words vocabulary.
- Eliminates recurring $12 to $99/month per-therapist software subscriptions with a single lifetime group practice purchase.

## Compliance & Risk Posture (Client Session Privacy, HIPAA Local-Only Processing & Zero AI Training)

Client stories, diagnoses, and therapy progress notes never leave the therapist's device. Yap runs speech recognition locally with no cloud transcription, no cloud storage, and no AI model training. Pairs with our free local browser Session Note Sorter (/session-notes) that organizes spoken notes into DAP, SOAP, BIRP, or GIRP locally in the browser.

## Deployment & Licence Delivery

Buy 3, 5, or 10+ transferable lifetime seats once on Stripe ($267/$395/$690) with instant codes for every therapist in your group practice. Works inside SimplePractice, TherapyNotes, Jane App, Word, and Apple Notes.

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

### Does Yap record therapy sessions or listen in the background?

No. Yap listens only while you hold your dictation key (or lock hands-free mode) and stops the instant you finish. Speech recognition happens on your computer, and no audio is ever uploaded.

### Does Yap work with SimplePractice, TherapyNotes, and Jane App?

Yes. Click inside any progress note box in SimplePractice, TherapyNotes, Jane App, or any browser EHR, hold your dictation key, speak your DAP or SOAP note, and release. The text appears right at your cursor.

### Can we use Yap for bilingual or multilingual clients and notes?

Yes. Yap automatically recognizes 25 European languages on-device (including English, Spanish, French, German, Dutch, Italian, and Portuguese) without changing settings.

### Do we need a separate licence for each clinician's laptop and phone?

No. One lifetime seat covers that clinician's Apple Silicon Mac, Windows PC, iPhone, and Android phone under their own email account.

### What is the refund and seat-transfer policy for group practices?

Any unused code can be refunded in full within 30 days. If a clinician leaves your group practice, reply to your licence email and we transfer their lifetime seat to a new clinician free of charge.

### Does Yap use dictated notes to train AI models?

Never. Neither audio nor dictated text ever leaves the clinician's computer, so nothing is collected or used to train any model.

## Order Self-Serve on Stripe

- **3-Seat Team Lifetime Bundle:** $267 once ($89/seat) -> https://yapapp.cc/teams/lifetime?seats=3#order
- **5-Seat Team Lifetime Bundle:** $395 once ($79/seat) -> https://yapapp.cc/teams/lifetime?seats=5#order
- **10-Seat Team Lifetime Bundle:** $690 once ($69/seat) -> https://yapapp.cc/teams/lifetime?seats=10#order

