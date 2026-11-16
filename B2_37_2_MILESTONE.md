# B2.37.2 — Real Coin Asset Regression Alignment

Corrective milestone based on B2.37.1.

- Fixes the B2.37.1 asset-existence regression test so it resolves each real PNG path instead of looking for the literal `$id.png`.
- Verifies all nine coin PNG assets are present under `assets/coins/` and covered by the Flutter asset directory declaration.
- Removes the now-unused `_FolkloreCoinPainter` fallback implementation.
- Preserves the B2.37.1 Test Tray visuals, label + quantity overlays, tap/long-press behavior, Legacy Tray, New Court routing, and gameplay unchanged.
