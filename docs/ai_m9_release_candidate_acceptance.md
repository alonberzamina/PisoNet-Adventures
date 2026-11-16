# AI-M9 release-candidate acceptance

AI-M9 is accepted when all of the following are true:

- `flutter analyze` reports no issues.
- `flutter test test/ai_m8_full_regression_balance_test.dart` passes.
- `flutter test test/ai_m9_long_match_soak_test.dart` passes.
- The complete `flutter test` suite passes.
- Maya and Diego complete real-device matches at every difficulty without a stalled turn, illegal action, duplicate action, or post-victory action.
- Difficulty changes decision quality only. No hidden resource or rules advantage is observed.
- Phone and tablet checks in `docs/ai_m8_device_validation_checklist.md` are complete.

Any failure should be repaired as a narrowly scoped release-candidate regression before adding another opponent or changing approved balance.
