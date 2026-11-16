# SUROY Legacy Graphics and Dead-Code Cleanup Plan

Status: PLANNED - do not execute until the Book 1 endgame runtime is stable,
visually approved, and the replay/endgame milestones that still depend on the
current Suroy code path are complete.

## Why this milestone exists

Recent endgame integration exposed duplicated or legacy Suroy presentation
structures. M76.15 separately corrected the rejected Dula/shared-foundation
experiment by isolating Suroy from Dula. M87 must not reverse that decision.

These legacy Suroy structures must not be deleted prematurely because some may
still support earlier Story chapters, recovery flows, debug tools, or tests.
The cleanup milestone removes only Suroy-owned code and graphics proven unused
after the independent Suroy endgame runtime is stable.

## Planned milestone

### M87 - Suroy Legacy Graphics & Dead-Code Cleanup

M87 runs only after M86 and after endgame + replay visual QA is complete.

Goals:
- remove obsolete Suroy-only battlefield geometry and renderer code;
- remove unused graphic assets and legacy overlays no longer reachable;
- remove obsolete marker-position formulas replaced by exact-hex centers;
- remove unreachable navigation/UI remnants that are no longer part of normal
  production flow;
- retire tests that only protect intentionally removed legacy behavior;
- preserve recovery/debug tools that are still reachable and useful;
- keep Dula, Local Dula, and Dula-vs-AI behavior unchanged.

## Audit before deletion

M87 must begin with a usage audit, not deletion.

For every candidate code path or asset, classify it as:
1. production-reachable;
2. recovery/debug-only but intentionally retained;
3. duplicated by the final Suroy-owned 3x10 exact-hex implementation;
4. unreachable/unused and safe to remove.

No file is deleted solely because a newer implementation exists.

## Candidate code areas to audit

- legacy Suroy row-major/scattered battlefield geometry;
- old `% 3`, `~/ 3`, manual-offset marker placement code;
- generic 30-hex exploration rendering duplicated by the final Suroy-owned exact-hex presentation;
- redundant court-outline/fog painters superseded by the final court renderer;
- obsolete Continue Journey production-only navigation remnants;
- dead helper methods or imports left behind by M76.x repairs;
- stale test-only compatibility shims;
- temporary endgame debug routing or visual-QA hooks after they are no longer
  required.

## Candidate graphics/assets to audit

- superseded Suroy court backgrounds;
- unused hex-overlay art;
- obsolete fog masks or marker graphics;
- duplicate court images superseded by the final Suroy-owned Court 15/16/17 presentation;
- temporary QA/debug images no longer referenced.

## Required proof before removal

Each deletion must be supported by at least one of:
- zero static references in production code;
- no route/screen registry entry;
- no runtime asset lookup;
- no test fixture dependency;
- explicit replacement by the canonical implementation with regression
  coverage.

If proof is ambiguous, retain the item and document why.

## Cleanup implementation sequence

1. Produce a machine-readable/markdown inventory of candidate files and assets.
2. Record reference counts and runtime ownership.
3. Remove one category at a time.
4. Run `flutter analyze`.
5. Run focused tests for affected Suroy/Story/Replay areas.
6. Run full `flutter test`.
7. Perform visual regression checks on Story, Replay, debug/recovery, and
   Court 15/16/17-derived Suroy surfaces.
8. Only then delete backups/temporary QA assets that are explicitly approved.

## Safety constraints

- Never alter Local Dula networking.
- Never alter Dula combat rules while cleaning Suroy.
- Do not replace Suroy-owned exact-hex code with a shared or Dula-owned primitive.
- Do not remove Story recovery or debug tools unless their replacement is
  confirmed.
- Do not combine cleanup with new gameplay features.
- No XP/KARMA economy work belongs in this milestone.

## Completion criteria

M87 is complete only when:
- all removed code/assets are proven unreachable or superseded;
- no duplicate Suroy battlefield geometry remains for canonical 30-hex courts;
- analyzer stays at the protected baseline or better, with no new warnings or
  errors;
- all focused tests pass;
- full test suite passes;
- visual QA confirms no missing graphics, markers, fog, Story surfaces,
  recovery screens, or replay surfaces;
- repository handoff docs list what was deleted and what was intentionally
  retained.
