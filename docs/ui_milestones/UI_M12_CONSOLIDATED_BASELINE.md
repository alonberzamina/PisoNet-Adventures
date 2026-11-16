# UI-M12 — Full UI Regression and Consolidated Baseline

## Baseline

UI-M12 consolidates the responsive UI structure completed through UI-M11.2.
It does not introduce a new visual direction or gameplay mechanic.

## Included screen groups

- Home and Play
- Account, authentication, account recovery and legal readers
- Setting and supporting preference screens
- Battle Tray, Summoning Devices, Collection and Coin Details/Lore
- Dula Online, Local/Wi-Fi and match preparation
- Dula versus AI with Maya and Diego
- Suroy overview, map and Tray
- Development-build-only Dev's Tray and Test Settings
- Loading, offline, error, empty, Dula Results and Suroy completion states

## Locked rules

- Court and How to Play presentation remain design-locked.
- No detailed faces appear in the redesigned app-shell screens.
- Dev's Tray is available only in development builds and remains isolated.
- Bisig Devices and Angkol Bags are cosmetic only.
- ALN is the official resource terminology.
- Existing graphics, music, SFX and fonts are referenced in place.

## Validation gate

The baseline is accepted only after:

1. `flutter analyze` reports no issues.
2. The complete `flutter test` suite passes.
3. Home, Play, Account, Setting, Battle Tray and major Play branches are spot-checked on phone portrait and tablet landscape.
4. Court and How to Play routes still open with their existing presentation intact.

## Next phase

After UI-M12 validation, future work should be opened as a separate approved
milestone rather than silently expanding this baseline. Candidate phases include
production service integration, dedicated asset refinement, accessibility QA,
localization, or additional gameplay content.
