# Medical Practice & Clinic Offline Dictation Procurement Kit

> On-device clinical dictation with native Philips SpeechMike support and zero cloud PHI uploads.

- **Audience:** Clinic Directors, Physicians, Healthcare IT, and Practice Administrators
- **Canonical printable page:** https://yapapp.cc/procurement/medical
- **Full IT security specification:** https://yapapp.cc/security
- **Direct self-serve Stripe checkout (5 lifetime seats, $395 once):** https://yapapp.cc/teams/lifetime?seats=5#order
- **Legal operator:** O-mega Enterprise, Inc. (Delaware C corporation, file 5303497)

## Executive Summary

Replace recurring Dragon Medical One contracts (~$99/seat/mo) and cloud AI scribes with 100% local dictation on Mac and Windows. Patient audio and dictated clinical notes never leave the clinician's workstation, eliminating vendor PHI storage and per-seat annual renewals.

## Key Reasons Teams Switch

- Zero patient audio leaves the examination room computer: works inside browser EHRs, Word, and local medical systems with Wi-Fi disabled.
- Native Philips SpeechMike USB button control on both Mac and Windows direct downloads (Record light, press-to-talk, and Stop).
- Local Words custom vocabulary keeps drug names, anatomy terms, and referring specialists strictly on the clinic's device.
- 5 lifetime seats cost $395 once (about 98% less than ~$17,820 for 5 Dragon Medical One seats over 3 years).

## Compliance & Risk Posture (HIPAA Local-Processing Posture, Zero Cloud PHI & Native SpeechMike Hardware)

Speech is recognized on the clinician's own Mac, Windows PC, or phone, and neither audio nor clinical text is ever transmitted to or stored by O-mega Enterprise, Inc. As HHS guidance notes for software vendors without access to ePHI, a vendor that merely sells locally installed software and has no access to protected health information is not acting as a custodian of that data. Each practice makes its own HIPAA compliance determination; this summary is technical documentation, not legal advice.

## Deployment & Licence Delivery

Direct Mac download (Apple Developer ID notarized) and direct Windows build include native Philips SpeechMike and SpeechOne USB button support with no Philips driver required. Managed Windows fleets can also deploy the signed Microsoft Store edition via Intune.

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
- **Dragon Medical One (cloud contract) (5 seats, 3 years):** $17,820 (~$99/seat/mo annual contract (reseller average))
- **3-year savings:** $17,425 (98%, break-even in month 1)

## IT & Vendor Security Questionnaire (Copy-Ready Answers)

### Does patient audio or dictated PHI ever reach Yap's servers?

No. Speech recognition runs strictly on the clinician's own computer or phone. Audio, transcripts, dictation history, and custom medical Words never leave the device.

### Do we need a Business Associate Agreement (BAA) to use Yap?

Because O-mega Enterprise, Inc. never receives, transmits, or stores patient audio or clinical text, we have zero access to ePHI. Whether your clinic's compliance policy requires a BAA for any software vendor is your organization's decision; Yap does not sign custom BAAs and keeps pricing self-serve.

### Does Yap work with our existing Philips SpeechMike microphones?

Yes. The direct Mac and Windows downloads read Philips SpeechMike and SpeechOne USB buttons directly (with the record indicator light) without installing Philips drivers. Note that the sandboxed Mac App Store edition cannot access USB HID devices.

### Which EHR systems does Yap dictate into?

Yap types directly at the active cursor into any macOS or Windows application or browser tab, including Epic web views, Athenahealth, Jane App, SimplePractice, Cliniko, Word, and PDF forms.

### Can IT deploy Yap across managed Windows clinic workstations?

Yes. The Microsoft Store edition is signed and distributed by Microsoft and can be deployed through Microsoft Intune. For SpeechMike USB support on Windows, use our signed-update direct installer.

### How do billing and seat transfers work when a clinician joins or leaves?

Pay once on Stripe with your clinic name and tax/EIN ID for an instant paid invoice and transferable YAP-XXXX lifetime codes. Reply to the licence email anytime to reassign a seat to a new clinician.

## Order Self-Serve on Stripe

- **3-Seat Team Lifetime Bundle:** $267 once ($89/seat) -> https://yapapp.cc/teams/lifetime?seats=3#order
- **5-Seat Team Lifetime Bundle:** $395 once ($79/seat) -> https://yapapp.cc/teams/lifetime?seats=5#order
- **10-Seat Team Lifetime Bundle:** $690 once ($69/seat) -> https://yapapp.cc/teams/lifetime?seats=10#order

