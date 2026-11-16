# B2.44.1 — Tutorial Compile Hotfix

Date: 2026-08-24

Baseline: B2.44 tutorial branch built on the approved B2.43.1 gameplay baseline.

Fixes:
- Corrected the malformed Tutorial Court coach overlay widget closure that caused the Dart parser error near line 972.
- Removed the unused `_tutorialAdvance` helper.
- Preserved the B2.44 Tutorial Tray, Tutorial Court flow, B2.43.1 gameplay, traps, audio, and victory behavior unchanged.

Validation in packaging environment:
- ZIP structure/integrity checked.
- Delimiter/source contract checks passed.
- Flutter SDK is not available in the packaging environment, so run `flutter analyze` and `flutter test` locally.
