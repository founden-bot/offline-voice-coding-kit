## Pull Request Summary & Rollback Plan in 45 Seconds

- **Target tool:** GitHub / GitLab / Linear
- **Audience:** Engineers shipping frequent PRs across distributed teams
- **Speaking vs typing:** ~40s spoken vs ~4 min typed (at 45 WPM)
- **Canonical URL:** https://yapapp.cc/workflows/git-pr-description

### Spoken Cue Formula
- 1. Why this change exists (1 sentence)
- 2. Key files and architectural change
- 3. Verification run and results
- 4. Risk and rollback note

### Spoken Blueprint (Template)
```text
Summary: This pull request updates the billing and team landing pages to launch self-serve 3, 5, and 10-seat team lifetime bundles on Stripe. All pricing tiers stay in one shared source of truth so the website, Stripe checkout, and licence delivery emails never drift. Verification: passed TypeScript check, SEO audit, UI standards check, and desktop plus mobile preview screenshots. Rollback: additive migration and standalone Stripe prices mean reverting the app commit leaves existing annual team and personal lifetime orders untouched.
```

### Example Dictated Output
> Summary: This pull request updates the billing and team landing pages to launch self-serve 3, 5, and 10-seat team lifetime bundles on Stripe. All pricing tiers stay in one shared source of truth so the website, Stripe checkout, and licence delivery emails never drift. Verification: passed TypeScript check, SEO audit, UI standards check, and desktop plus mobile preview screenshots. Rollback: additive migration and standalone Stripe prices mean reverting the app commit leaves existing annual team and personal lifetime orders untouched.

### Local Custom Vocabulary (Yap Words Pack)
```text
PR
semver
changelog
rollback
feature flag
migration
backfill
canary
CI
LGTM
Linear
Jira
```

**Privacy:** Internal release notes and customer bug references never leave your machine during dictation.

**Setup tip:** Click directly inside the GitHub PR description box in your browser and hold Fn; no browser extension required.

