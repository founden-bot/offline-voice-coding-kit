## Engineering Teams: Blameless Incident Postmortem in 60 Seconds

- **Target tool:** Notion / Confluence / Markdown
- **Audience:** SREs, engineering managers, and on-call engineers
- **Speaking vs typing:** ~50s spoken vs ~5 min typed (at 45 WPM)
- **Canonical URL:** https://yapapp.cc/workflows/engineering-incident-postmortem

### Spoken Cue Formula
- 1. Customer impact and exact UTC window
- 2. Root cause mechanism (not who clicked what)
- 3. Detection and mitigation steps
- 4. Two structural prevention actions with owners

### Spoken Blueprint (Template)
```text
Incident summary: elevated 503 responses occurred between 14:12 to 14:29 UTC. Root cause: unindexed lookup on one_time_purchases caused connection pool exhaustion during a retry burst. Mitigation: paused retry worker and cleared queued connections within seventeen minutes; zero customer payments were lost. Structural follow-ups: first, add the composite index in a migration and enforce bounded exponential backoff on webhook retries; second, add an automated alert when pool wait latency exceeds 250 milliseconds for two consecutive minutes.
```

### Example Dictated Output
> Incident summary: elevated 503 responses occurred between 14:12 to 14:29 UTC. Root cause: unindexed lookup on one_time_purchases caused connection pool exhaustion during a retry burst. Mitigation: paused retry worker and cleared queued connections within seventeen minutes; zero customer payments were lost. Structural follow-ups: first, add the composite index in a migration and enforce bounded exponential backoff on webhook retries; second, add an automated alert when pool wait latency exceeds 250 milliseconds for two consecutive minutes.

### Local Custom Vocabulary (Yap Words Pack)
```text
postmortem
MTTR
p99
PgBouncer
backoff
idempotent
circuit breaker
Sentry
Datadog
PagerDuty
SLO
runbook
```

**Privacy:** Internal architecture weaknesses, customer impact numbers, and incident timelines stay strictly on your local computer during drafting.

**Setup tip:** Pair this workflow with a 5-seat or 10-seat Engineering Team Lifetime Bundle so every on-call engineer writes thorough incident notes in one minute instead of skipping them.

