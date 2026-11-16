# B2.105.1 — Center Turn Transition Regression Repair

- Restores the turn-end/change announcement to the center of the Court.
- Keeps turn announcements out of Nanai's runtime-feedback queue so they do not duplicate.
- Preserves the once-per-player-per-round "1 turn left" reminder.
- Aligns legacy regression tests with the approved Biringan Vanishing Cemetery.
- Aligns affinity-healing tests with Dev's Tray Type 1 and Type 2 behavior.
- Removes the reported analyzer-style warning in the new biome accent animation.

## Local verification

Run `flutter create .`, `flutter pub get`, `flutter analyze`, and `flutter test`.
