# B2.97 — Full-Visibility Gauntlet Graphics

This milestone replaces the temporary painted gauntlet body with the approved
production artwork while retaining the direct-attack interaction and feedback.

## Included

- Maya bronze tribal gauntlet sprite.
- Diego blue-silver tribal gauntlet sprite.
- Full gauntlet body remains inside the viewport on both sides.
- Continuous responsive sizing across compact phones, tablets, and wide screens.
- Opposite-hand vertical orientation for Maya and Diego.
- Target glow, impact flash, break fragment, and side fade animations preserved.
- Legacy B2.92 gauntlet source-contract test aligned with the responsive layout.

## Manual checks

1. Directly target Maya and verify the complete bronze gauntlet appears at left.
2. Directly target Diego and verify the complete blue gauntlet appears at right.
3. Verify neither gauntlet overlaps the playable hexes.
4. Verify target glow, hit flash, fragment fall, and fade-out behavior.
5. Repeat on compact and wide landscape layouts.

## Validation commands

```powershell
flutter analyze
flutter test
flutter run
```
