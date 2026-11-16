# B2.38.2 — New Court Battle Tray Real Asset Fix

## Scope
- Fix the actual Test Tray → DULA New Court development screen to use the shared real coin PNG artwork.
- Preserve the current New Court, compact Battle Tray geometry, ALLAN, PASS, labels, quantities, selection styling, and existing behavior.
- No gameplay-rule changes.
- No Collection, Details, Test Tray, Legacy Tray, Court geometry, or HUD redesign.

## Implementation
The New Court route is rendered by `B235GameplayMigrationLabScreen`, which hosts `B1ForestTerrainPrototypeScreen`. That screen was still using legacy glyphs in its compact Battle Tray even though `DulaCourtScreen` had already been migrated to `CoinArt`.

B2.38.2 removes the glyph map from the New Court prototype Battle Tray and routes each Battle Tray item through the shared `CoinArt` asset component used elsewhere. Coin names and quantities remain overlaid inside the coin.

## Acceptance rule
Collection coin = Test Tray coin = New Court Battle Tray coin, using the same real PNG source for all nine coin types.
