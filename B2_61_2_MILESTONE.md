# B2.61.2 — Court Selector Test Repair

Regression-only patch on B2.61.1.

- Fixes the B2.61.1 court-selector source assertion so `${court...}` is treated as literal source text instead of Dart interpolation inside the test.
- No production UI, Court registry, gameplay, Tiyanak, weather, camera, or Battle Tray code changed.
- Keeps the registry-driven SIQUIJOR — COURT 01 selector contract intact.
