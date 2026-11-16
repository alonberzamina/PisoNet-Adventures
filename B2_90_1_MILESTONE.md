# B2.90.1 — Power Coin Regression Alignment

Baseline: B2.90 Ipo-ipo Power Coin and UI Repairs.

- Aligns the historical B2.39 Coin Action Ring source contract with the new
  four-state label routing: SUMMON, ACTIVATE, REACTIVE, and DEPLOY.
- Preserves all B2.90 gameplay, animation, turn-feedback, ring sizing, and
  outside-tap behavior unchanged.
- Repairs the sole failure reported after 470 passing tests.

## Windows PowerShell

```powershell
cd C:\projects\PISONET

Expand-Archive -Path "$HOME\Downloads\pisonet_adventures_b2_90_1_power_coin_regression_alignment.zip" -DestinationPath ".\b2_90_1" -Force

cd .\b2_90_1

flutter create .
flutter pub get
flutter analyze
flutter test
flutter run
```
