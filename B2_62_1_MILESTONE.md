# B2.62.1 — Davao Court Regression Repair

Regression-only repair built from B2.62.

## Fixed
- Aligns the legacy unified-Court source assertion with the B2.62 location-aware surface painter.
- Restores strict biome asset isolation by removing cross-biome `assets/forest/` references from Davao Village, Volcanic Clearing and Mountain Lake branches.
- Keeps Volcanic Clearing boulders in the pointer-transparent Davao identity painter rather than borrowing Forest assets.

## Protected
- Davao Court 02 registry data, zone layout, palette and environment identity are unchanged.
- Siquijor Court 01 remains the default and fallback.
- No gameplay, balance, Battle Tray, camera, weather, Being or Trap behavior changed.
