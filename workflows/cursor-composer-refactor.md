## Cursor Composer: Multi-File Refactor Without Regressions

- **Target tool:** Cursor Composer
- **Audience:** Engineers using Cursor Composer, Windsurf Cascade, or VS Code Copilot Edits
- **Speaking vs typing:** ~30s spoken vs ~3 min typed (at 45 WPM)
- **Canonical URL:** https://yapapp.cc/workflows/cursor-composer-refactor

### Spoken Cue Formula
- 1. Type @file tags first, then hold hotkey
- 2. Shared abstraction to extract
- 3. Behaviors that must stay byte-for-byte identical
- 4. Typecheck and diff cleanliness check

### Spoken Blueprint (Template)
```text
Refactor the team checkout form and pricing cards so every displayed price and discount badge reads from the single tierAmount helper in apps/shared/lib/dealers.ts with zero duplicated math. Keep the existing component props, responsive mobile layout, and accessibility attributes unchanged. Do not introduce any new client state or change existing URL query parameters. Once updated, check for unused imports and verify there are no TypeScript errors.
```

### Example Dictated Output
> Refactor the team checkout form and pricing cards so every displayed price and discount badge reads from the single tierAmount helper in apps/shared/lib/dealers.ts with zero duplicated math. Keep the existing component props, responsive mobile layout, and accessibility attributes unchanged. Do not introduce any new client state or change existing URL query parameters. Once updated, check for unused imports and verify there are no TypeScript errors.

### Local Custom Vocabulary (Yap Words Pack)
```text
useMemo
useEffect
useRef
PropsWithChildren
Tailwind
clsx
aria-pressed
prefetch
revalidate
Server Component
Client Component
```

**Privacy:** Your spoken design rationale stays on-device; no separate dictation vendor captures your screen or editor context.

**Setup tip:** Type @filename in Cursor first to attach context chips, then hold Fn to speak the refactor constraints right after the chips.

