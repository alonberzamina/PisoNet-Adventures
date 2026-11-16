# M76.15 — Suroy / Dula Isolation Cleanup

Status: IMPLEMENTED IN PATCH — RUN ANALYZER / FOCUSED TESTS / FULL TESTS / VISUAL QA.

## Hard rule

Dula and Suroy are separate implementations. Dula is already working and is
frozen for this milestone. Suroy may copy an approved visual result, geometry,
or animation behavior, but it must own the resulting code and state.

No shared court renderer, shared gameplay foundation, shared HUD foundation, or
Dula presentation adapter may sit underneath Suroy.

## Removed rejected adapters

- `lib/features/shared/presentation/approved_dula_battle_hud.dart`
- `lib/features/shared/presentation/approved_dula_combat_hud_parity.dart`
- `lib/features/shared/presentation/approved_dula_court_parity.dart`
- `lib/features/shared/presentation/approved_production_being_figure.dart`

The Dula protection manifest had accidentally classified the court adapter and
five M76 Suroy parity artifacts as Dula-protected. Those six stale entries are
removed surgically; the baseline is not regenerated and no genuine Dula source
or Dula test hash is changed.

## Suroy-owned replacements

- `suroy_court_3x10_foundation.dart`
- `suroy_court_3x10_renderer.dart`
- `suroy_hex_rules.dart`
- `suroy_endgame_court_catalog.dart`
- copied Suroy Being presentation runtime under
  `lib/features/suroy/presentation/being_runtime/`
- `SuroyCombatStatusHud` as an interim Suroy-owned status strip

The interim status strip was intentionally not the final Suroy HUD. M76.16 now
composes it inside the independent player-facing Suroy HUD, bound only to Suroy
runtime state.

## QA correction

The Endgame QA route now mounts the Suroy court surface directly. It no longer
mounts `ApprovedDulaCombatHudParity` or `ApprovedDulaCourtParity`.

The temporary Davao live debug control box was retained only through M76.15.
M76.16 retires it and uses the same independent Suroy HUD in Story and QA.

## Tests retired

Tests whose sole purpose was to enforce Dula HUD/court parity or a shared 3x10
foundation are removed because they protected a rejected architecture.

They are replaced by `suroy_m76_15_mode_isolation_contract_test.dart`, which
fails if Suroy again imports Dula court/HUD/rendering code or the rejected bridge
adapters.

## Dula safety

No file under `lib/features/dula/` is modified by this milestone.

## Validation order

1. `flutter analyze`
2. `flutter test test/suroy_m76_15_mode_isolation_contract_test.dart`
3. focused Suroy endgame tests
4. `flutter test`
5. visual QA through `SUROY -> ENDGAME QA`

Only after these are green should the independent Suroy HUD/runtime integration
continue. M77 remains blocked until that work is validated.

## Intentionally quarantined Dula-only files

`dula_combat_hud_parity.dart` and `dula_court_presentation_parity.dart` remain
inside the Dula presentation library because removing their `part` declarations
would edit the already-working Dula source. Suroy no longer imports or references
them. They are quarantined Dula-only legacy, not Suroy dependencies.

The now-unreferenced core `approved_court_3x10_renderer.dart` and obsolete M76
parity reference fixtures are removed because doing so does not modify Dula.
