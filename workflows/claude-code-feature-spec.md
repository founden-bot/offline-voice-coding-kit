## Claude Code: Architectural Feature Brief (Plan Before Editing)

- **Target tool:** Claude Code
- **Audience:** Software engineers using Claude Code in Ghostty, iTerm2, Terminal, or VS Code
- **Speaking vs typing:** ~35s spoken vs ~3 min typed (at 45 WPM)
- **Canonical URL:** https://yapapp.cc/workflows/claude-code-feature-spec

### Spoken Cue Formula
- 1. Outcome and exact entry-point files
- 2. Architectural invariants that must not change
- 3. Edge cases and failure handling
- 4. Verification command to run before finishing

### Spoken Blueprint (Template)
```text
Before editing any files, read src/lib/billing/dealers.ts and src/app/api/dealer/checkout/route.ts and give me a concise implementation plan for multi-seat Stripe team checkout. Keep the existing single-source pricing helpers intact instead of duplicating tier math. Handle invalid seat counts, signed-out buyer-first sessions, and currency localization cleanly with explicit HTTP status codes. Do not add new third-party dependencies. After implementing, verify everything with npx tsc --noEmit and node scripts/checkout-flow-tests.cjs and summarize any edge cases you caught.
```

### Example Dictated Output
> Before editing any files, read src/lib/billing/dealers.ts and src/app/api/dealer/checkout/route.ts and give me a concise implementation plan for multi-seat Stripe team checkout. Keep the existing single-source pricing helpers intact instead of duplicating tier math. Handle invalid seat counts, signed-out buyer-first sessions, and currency localization cleanly with explicit HTTP status codes. Do not add new third-party dependencies. After implementing, verify everything with npx tsc --noEmit and node scripts/checkout-flow-tests.cjs and summarize any edge cases you caught.

### Local Custom Vocabulary (Yap Words Pack)
```text
TypeScript
NextResponse
Supabase
PostgreSQL
idempotent
webhook
Stripe
Zod
RSC
Vitest
Playwright
middleware
```

**Privacy:** Speech is recognized locally on your Mac or PC. No voice recording or screen pixels are sent to a dictation vendor while you describe internal architecture or proprietary file paths.

**Setup tip:** Hold Fn (or Right Ctrl on Windows), speak the four beats, and release. Because dictation never presses Enter automatically, you can scan file paths and hit Enter yourself.

