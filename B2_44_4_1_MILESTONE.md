# B2.44.4.1 — Court Tutorial Guidance Regression-Test Hotfix

This is a test-only corrective patch on top of B2.44.4.

- Fixes the B2.44.4 Court tutorial guidance regression assertion so the literal Dart source text `DO THIS: $action` is matched without the test file trying to interpolate an undefined `action` variable.
- No Tutorial Director, Coach Card, arrow/pointer, Court, Trap, combat, audio, or B2.43.1 gameplay behavior is changed.
- B2.43.1 remains the protected gameplay baseline beneath the tutorial branch.
