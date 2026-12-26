## Physicians: Specialist Referral & Discharge Summary Letter

- **Target tool:** Word / EHR / Mail (Offline)
- **Audience:** GPs, family physicians, and outpatient specialists
- **Speaking vs typing:** ~45s spoken vs ~5 min typed (at 45 WPM)
- **Canonical URL:** https://yapapp.cc/workflows/clinical-referral-letter

### Spoken Cue Formula
- 1. Greeting and exact reason for referral
- 2. Relevant history and test results
- 3. Current medications and allergies
- 4. Specific clinical question for the specialist

### Spoken Blueprint (Template)
```text
Dear Cardiology colleague, thank you for seeing this patient for evaluation of intermittent exertional palpitations and borderline resting bradycardia. Pertinent workup completed in clinic includes a 12-lead ECG showing sinus rhythm at 56 bpm, normal TSH, and normal electrolytes. Current medication list and recent labs are attached. Please advise regarding ambulatory rhythm monitoring and whether any adjustment to current beta-blocker therapy is indicated. Kind regards.
```

### Example Dictated Output
> Dear Cardiology colleague, thank you for seeing this patient for evaluation of intermittent exertional palpitations and borderline resting bradycardia. Pertinent workup completed in clinic includes a 12-lead ECG showing sinus rhythm at 56 bpm, normal TSH, and normal electrolytes. Current medication list and recent labs are attached. Please advise regarding ambulatory rhythm monitoring and whether any adjustment to current beta-blocker therapy is indicated. Kind regards.

### Local Custom Vocabulary (Yap Words Pack)
```text
bradycardia
tachycardia
palpitations
ECG
Holter
echocardiogram
TSH
CBC
CMP
creatinine
eGFR
contraindicated
```

**Privacy:** Patient identifiers and lab summaries stay strictly inside your local computer and EHR; zero third-party cloud speech logs.

**Setup tip:** Keep your preferred letter sign-off and clinic specialty terms in local Words for consistent formatting.

