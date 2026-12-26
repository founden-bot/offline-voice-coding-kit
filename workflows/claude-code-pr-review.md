## Claude Code: Strict Security & Invariant Diff Audit

- **Target tool:** Claude Code
- **Audience:** Staff engineers, tech leads, and solo founders shipping production code
- **Speaking vs typing:** ~25s spoken vs ~2 min typed (at 45 WPM)
- **Canonical URL:** https://yapapp.cc/workflows/claude-code-pr-review

### Spoken Cue Formula
- 1. Diff scope (branch or uncommitted files)
- 2. Specific risk classes to inspect
- 3. Output format (file, line, concrete fix)

### Spoken Blueprint (Template)
```text
Review the uncommitted changes in apps/app/src and supabase/migrations with a strict security and reliability lens. Focus specifically on row-level security, unawaited async calls, and buyer-first Stripe metadata handling. Flag only real defects, broken invariants, or silent prerender failures, never style nitpicks. For each finding, cite the exact file path, explain the failure path in two sentences, and provide the minimal structural fix.
```

### Example Dictated Output
> Review the uncommitted changes in apps/app/src and supabase/migrations with a strict security and reliability lens. Focus specifically on row-level security, unawaited async calls, and buyer-first Stripe metadata handling. Flag only real defects, broken invariants, or silent prerender failures, never style nitpicks. For each finding, cite the exact file path, explain the failure path in two sentences, and provide the minimal structural fix.

### Local Custom Vocabulary (Yap Words Pack)
```text
CSRF
SSRF
XSS
CSP
noopener
noreferrer
idempotency
prerender
hydration
AuthN
AuthZ
SQLi
```

**Privacy:** Zero audio leaves your machine while reviewing unreleased security patches or vulnerability fixes.

**Setup tip:** Keep this blueprint open in a split window during pre-deploy reviews so you never forget to check RLS or error paths.

