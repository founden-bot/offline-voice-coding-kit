## Edge-Case Unit & Integration Test Brief

- **Target tool:** Cursor / VS Code
- **Audience:** Developers writing Node, Vitest, Jest, or Pytest suites
- **Speaking vs typing:** ~25s spoken vs ~2 min typed (at 45 WPM)
- **Canonical URL:** https://yapapp.cc/workflows/cursor-test-suite-brief

### Spoken Cue Formula
- 1. Unit or route under test
- 2. Happy-path and boundary inputs
- 3. Explicit error and security assertions
- 4. Zero network / zero audio playback constraint

### Spoken Blueprint (Template)
```text
Write focused, deterministic tests for licenceTier and tierAmount for 3, 5, and 10 lifetime seats. Cover these exact boundary cases: 2 seats rejected, 3 seats at tier one, 5 seats at tier two, 10 seats at tier three, and EUR/GBP/JPY rounding. Keep the tests 100% offline with zero live network calls, zero audio playback, and zero flaky timers. Use strict equality assertions and clear failure messages so any regression pinpoints the broken calculation immediately.
```

### Example Dictated Output
> Write focused, deterministic tests for licenceTier and tierAmount for 3, 5, and 10 lifetime seats. Cover these exact boundary cases: 2 seats rejected, 3 seats at tier one, 5 seats at tier two, 10 seats at tier three, and EUR/GBP/JPY rounding. Keep the tests 100% offline with zero live network calls, zero audio playback, and zero flaky timers. Use strict equality assertions and clear failure messages so any regression pinpoints the broken calculation immediately.

### Local Custom Vocabulary (Yap Words Pack)
```text
assert.strictEqual
deepStrictEqual
beforeEach
afterEach
Vitest
Pytest
stub
fixture
deterministic
idempotency
boundary
```

**Privacy:** Business logic rules and billing edge cases stay strictly on your local computer while dictating.

**Setup tip:** Dictate tests immediately after finishing a feature while every edge case is still fresh in working memory.

