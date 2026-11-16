# SUROY M77.27 — Tikbalang Replay Ikot-Ikot Exact-Hex Repair

## Scope
Suroy only. Dula remains frozen/read-only.

## Repair
- Replay Tikbalang `IKOT-IKOT` is no longer catalogued as requiring a selected GABA Being.
- Replay exact-hex targeting mode now includes `tikbalangIkotIkot`.
- Legal target highlighting is computed by the canonical Suroy `useIkotIkotAtHex` runtime.
- Replay execution now resolves `IKOT-IKOT` from the chosen exact hex.
- The old selected-enemy compatibility path is blocked from active Replay execution.

## Preserved Tikbalang contract
- SIPA: melee / exact-hex distance 1, 28 damage, Ligaw na Landas +12 when both requirements are active, outward push when legal.
- IKOT-IKOT: choose a hex within exact-hex distance 2, affect center + adjacent connected hexes, 0 damage, apply Paikot-ikot.
- HAGIS-SANGA: legacy Range 2 / exact-hex distance 3, 20 damage.

## Files changed
- `lib/features/suroy/replay/domain/suroy_replay_skill_runtime.dart`
- `lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart`
- `test/suroy_m77_27_tikbalang_replay_ikot_exact_hex_repair_test.dart`
- `SUROY_M77_27_MILESTONE.md`

## Validation
Run:
1. `flutter analyze`
2. `flutter test test/suroy_m77_27_tikbalang_replay_ikot_exact_hex_repair_test.dart`
3. `flutter test test/suroy_m77_26_tikbalang_ikot_ikot_hex_aoe_test.dart test/suroy_m77_26_davao_ikot_hex_routing_test.dart test/suroy_m77_26a_ikot_target_mode_binding_test.dart`
4. `flutter test`
