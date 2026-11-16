# B2.39.1 — Summon Placement Regression Alignment

Corrective milestone based on B2.39.

- Preserves the approved Summon Placement flow.
- Normal Court hex taps remain selection-only.
- Summon Placement is the explicit exception: only legal empty Home-zone hexes can be selected, and the selected Home hex is confirmed before summon resolution.
- Aligns B2.17/B2.18 historical source-contract tests with the new explicit summon state instead of removing B2.39 behavior.
- Cleans the two new `unnecessary_underscores` analyzer infos in `being_battle_art.dart`.
- No gameplay rule, artwork, HUD, Court geometry, Battle Tray, or combat-presentation changes.
