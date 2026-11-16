# B2.47.4 — Regression Cleanup Hotfix

- Updates the obsolete B2.36 Test Tray visual-contract regression test to the current approved responsive carousel architecture.
- Preserves B2.36 real Coin asset requirements: shared Coin resolver, real image assets, Coin name, quantity, and stable Test Tray Coin key.
- Validates the current B2.47.x responsive carousel contract: explicit phone/tablet focus sizes, side-Coin PageView rail, independent focused Coin layer, flip behavior, and Action Ring behavior.
- Removes the obsolete `_CarouselArrow` widget and its unused `compact` parameter after arrows were intentionally removed from the Test Tray carousel in B2.47.2.
- No visual layout behavior, device-class/orientation policy, Coin sizing, Coin flip/SFX, Action Ring, Collection integration, Court, tutorial, combat, or Trap mechanics are changed.
