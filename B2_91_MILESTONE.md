# B2.91 — Small Action Rings and Home-Side Camera Framing

Baseline: repaired B2.90.1.

- Keeps Being and attack overlays at the same small screen-space scale as the
  Coin Action Ring, compensating for both Court render scale and camera zoom.
- Prevents ring controls from growing when the Court is zoomed.
- Replaces summon-hex centroid focusing with player-side Court framing:
  - Maya aligns to the left Court boundary.
  - Diego aligns to the right Court boundary.
  - the entire Court is centered when it already fits.
  - vertical position and zoom are preserved.
  - large empty overscroll regions are eliminated.
- Replaces 22 delayed camera frames with one cancellable 400 ms ease-out
  animation.

## Windows PowerShell

```powershell
cd C:\projects\PISONET

Expand-Archive -Path "$HOME\Downloads\pisonet_adventures_b2_91_small_action_rings_home_framing.zip" -DestinationPath ".\b2_91" -Force

cd .\b2_91

flutter create .
flutter pub get
flutter analyze
flutter test
flutter run
```
