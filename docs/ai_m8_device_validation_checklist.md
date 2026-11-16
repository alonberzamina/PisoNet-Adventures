# AI-M8 Dula vs AI device validation

Run the complete automated suite first:

1. `flutter analyze`
2. `flutter test test/ai_m8_full_regression_balance_test.dart`
3. `flutter test`

Validate both Maya and Diego on a real Android phone and, when available, a tablet:

- Portrait and landscape: no yellow/black overflow indicators.
- AI HUD: opponent, difficulty, shield, and all Hearts remain readable.
- Every difficulty: AI visibly pauses between actions and never freezes input.
- Baguhan, Sanay, Bihasa, and Dalubhasa change tactics only—not ALN, HP, Hearts, damage, movement, range, actions, or legality.
- Maya: protects Home, preserves Home Guard, and uses defensive reactions when legal.
- Diego: builds the rusher/Tiyanak/Kapre formation and pressures the opposing Home.
- Ipo-ipo: two-Heart Bihasa/Dalubhasa emergencies prepare first when safe; final action is dramatic. One-Heart emergencies activate immediately when legal.
- Traps: AI never summons or moves onto a visible active Trap and cannot activate the opponent's Trap.
- Continue Dula vs AI: leave, close/reopen the app, return to Match Setup, and continue without the initial screen tap workaround.
- Audio: Court music follows app Music volume; action SFX follows saved SFX volume after a full app restart.
- Victory: no further AI action occurs after the winner is declared.

Record opponent, difficulty, device model, Android version, orientation, and any exact reproduction steps for every defect.
