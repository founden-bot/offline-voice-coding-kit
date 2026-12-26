## Claude Code: Root-Cause Bug Investigation & Regression Test

- **Target tool:** Claude Code
- **Audience:** Backend and full-stack developers debugging production issues
- **Speaking vs typing:** ~30s spoken vs ~3 min typed (at 45 WPM)
- **Canonical URL:** https://yapapp.cc/workflows/claude-code-bug-triage

### Spoken Cue Formula
- 1. Observed failure and exact reproduction trigger
- 2. Paths already checked and ruled out
- 3. Root-cause constraint (no band-aids)
- 4. Failing-first regression test requirement

### Spoken Blueprint (Template)
```text
Trace the root cause of this bug: checkout webhook skips code generation when metadata is missing. You can skip checking the basics because Stripe signature verification and database connectivity already pass. Read the full call path from the route handler down to the SQL function before proposing a fix. Do not patch over the symptom with a fallback wrapper. First write a minimal test in scripts/checkout-flow-tests.cjs that fails against the current code, then apply the structural fix and confirm the test passes.
```

### Example Dictated Output
> Trace the root cause of this bug: checkout webhook skips code generation when metadata is missing. You can skip checking the basics because Stripe signature verification and database connectivity already pass. Read the full call path from the route handler down to the SQL function before proposing a fix. Do not patch over the symptom with a fallback wrapper. First write a minimal test in scripts/checkout-flow-tests.cjs that fails against the current code, then apply the structural fix and confirm the test passes.

### Local Custom Vocabulary (Yap Words Pack)
```text
stacktrace
deadlock
race condition
nullish
coalesce
plpgsql
SECURITY DEFINER
RLS
upsert
rollback
stderr
repro
```

**Privacy:** Customer emails, incident traces, and internal table names you mention aloud stay strictly on your local computer during speech recognition.

**Setup tip:** Add your database table names and service prefixes to local Words once so spoken identifiers land with exact spelling.

