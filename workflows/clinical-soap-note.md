## Medical Clinics: Offline SOAP Progress Note (Zero Cloud Upload)

- **Target tool:** EHR / Word (100% Offline)
- **Audience:** Physicians, nurse practitioners, physician assistants, and outpatient clinics
- **Speaking vs typing:** ~45s spoken vs ~4 min typed (at 45 WPM)
- **Canonical URL:** https://yapapp.cc/workflows/clinical-soap-note

### Spoken Cue Formula
- 1. Subjective: chief complaint, onset, pertinent negatives
- 2. Objective: vitals and focused exam findings
- 3. Assessment: primary impression and differential
- 4. Plan: medications, labs, red-flag return precautions, follow-up

### Spoken Blueprint (Template)
```text
Subjective: Patient presents for follow-up for essential hypertension and ankle edema. Denies chest pain, orthopnea, or dyspnea on exertion. Objective: Blood pressure 128 over 78, heart rate 68, lungs clear bilaterally, mild trace bilateral pedal edema. Assessment: Essential hypertension, well controlled, with likely calcium channel blocker related peripheral edema. Plan: reduce amlodipine from 10 mg to 5 mg daily and continue lisinopril 20 mg. Discussed sodium intake and warning signs for urgent evaluation. Follow up in four weeks with a two-week home blood pressure log.
```

### Example Dictated Output
> Subjective: Patient presents for follow-up for essential hypertension and ankle edema. Denies chest pain, orthopnea, or dyspnea on exertion. Objective: Blood pressure 128 over 78, heart rate 68, lungs clear bilaterally, mild trace bilateral pedal edema. Assessment: Essential hypertension, well controlled, with likely calcium channel blocker related peripheral edema. Plan: reduce amlodipine from 10 mg to 5 mg daily and continue lisinopril 20 mg. Discussed sodium intake and warning signs for urgent evaluation. Follow up in four weeks with a two-week home blood pressure log.

### Local Custom Vocabulary (Yap Words Pack)
```text
amlodipine
lisinopril
furosemide
atorvastatin
apixaban
empagliflozin
metoprolol
tirzepatide
orthopnea
dyspnea
bilaterally
erythema
```

**Privacy:** Speech is recognized locally on the clinician computer. Neither audio nor text is sent to our servers or any cloud speech vendor. Note: no app makes a practice HIPAA compliant by itself; keep device disk encryption and screen locks enabled.

**Setup tip:** Add your specialty top 30 medication names to local Words once. On Mac direct download and Windows, press Record on a Philips SpeechMike USB microphone to dictate hands-free.

