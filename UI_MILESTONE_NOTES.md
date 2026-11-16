# PisoNet Adventures — Approved UI Milestone

Baseline: B2.105.1

## Mockup-Faithful Graphics Pass

- Replaces the flat prototype surface with the approved deep blue-black, engraved bronze visual system.
- Bundles an atmospheric frame texture derived directly from the approved mockup direction.
- Bundles Cinzel for classical display typography and preserves Noto Sans Tagalog for Baybayin.
- Adds ornamental inner frames, metallic gradients, patina, shadow depth and responsive compact states to shared UI components.
- Preserves navigation, gameplay behavior, Court presentation and How to Play presentation.
- Adds no detailed faces and no robots.

## Implemented

- Modern Mythic Console app theme and reusable `PisonetScreenHeader`.
- Home: Play, Account, Battle Tray and Setting.
- Play: Dula, Dula vs AI, Suroy, protected How to Play and debug-only Dev's Tray.
- Dula: Online Ranked/Unranked/Direct and Local/Wi-Fi Create/Join paths.
- Court-selection policy: assigned for Ranked/Unranked; selectable for Direct/Local/AI.
- AI duelists Maya and Diego; tactical difficulty has no hidden gameplay advantages.
- Battle Tray validation, persistent cosmetic Summoning Device selection and 12-Coin carousel route.
- Bisig Devices and Angkol Bags are presented as cosmetic-only equipment.
- Suroy landing, checkpoint and separate Suroy Tray routes.
- Account access, local-player continuity, account management and legal readers.
- Setting sections: Audio, Gameplay, Accessibility, Controls, Language & Data, About & Support and Manage Downloads.
- Coin Description/Lore opens a dedicated Tradition, Regional Account, PisoNet Story and Sources view.
- Exact Baybayin Unicode strings are supplied to reusable headers.
- Player-facing terminology uses ALN; removed terms are not present in player-facing source strings.

## Protected surfaces

- `dula_court_screen.dart` is unchanged.
- `tutorial_tray_screen.dart` is unchanged.
- Court gameplay behavior and How to Play presentation were not redesigned.

## Validation

This packaging environment does not include the Flutter SDK. Run from the extracted project on a Flutter workstation:

```powershell
flutter pub get
flutter analyze
flutter test
```

Do not format the entire legacy source tree. Several inherited regression tests intentionally inspect exact source contracts.
