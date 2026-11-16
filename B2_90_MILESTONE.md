# B2.90 — Turn Feedback, Action Rings, and Ipo-ipo Power Coin

Baseline: tested B2.89 Cebu Court 14.

## Included

- Routes action-exhaustion handoffs through the existing turn/round banner.
- Standardizes primary circular action controls at 60×60 with 22px icons.
- Tapping outside an open Coin or Being action ring dismisses the ring without spending an Action.
- Migrates Ipo-ipo from the active Trap tray to a Power Coin:
  - 4 ALLAN
  - owner-turn activation only
  - consumes one Action and one Ipo-ipo copy
  - returns all undefeated Beings to their respective Home zones
  - preserves the local hex where possible and deterministically selects the nearest free Home hex otherwise
  - permanently disables all Traps already deployed when activated
  - forced relocation does not trigger entry Traps
- Adds an input-locking 1.8-second whole-screen whirlwind, debris, title, relocation, and disabled-Trap presentation. The HUD remains visible and the battle clock continues.
- Adds B2.90 regression coverage while retaining compatibility for saved battles created before the Ipo-ipo migration.

## Windows PowerShell

```powershell
cd C:\projects\PISONET

Expand-Archive -Path "$HOME\Downloads\pisonet_adventures_b2_90_ipo_ipo_power_ui_repairs.zip" -DestinationPath ".\b2_90" -Force

cd .\b2_90

flutter create .
flutter pub get
flutter analyze
flutter test
flutter run
```
