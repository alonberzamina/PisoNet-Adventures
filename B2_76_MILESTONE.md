# B2.76 — Analyzer Hygiene and Warning Lock

B2.76 establishes a clean analyzer baseline before the additional 11-Court
expansion.

## Hygiene work

- Removed unnecessary imports, locals, a superseded private camera helper, and
  an unused day/night getter.
- Added braces to flagged flow-control statements.
- Removed an unnecessary non-null assertion and interpolation braces.
- Migrated Court camera matrices from deprecated `translate` / `scale` calls to
  `translateByDouble` / `scaleByDouble`.
- Added safe `const` declarations to immutable Court presentation objects.
- Cleaned diagnostic callback parameters and legacy test string escapes.
- Updated historical source contracts to the current legal-hex camera system.

These are behavior-preserving changes. Court geometry, biome/affinity data,
timers, combat, assets, animations, audio, and HUD behavior remain locked.
