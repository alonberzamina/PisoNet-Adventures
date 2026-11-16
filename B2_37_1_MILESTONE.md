# B2.37.1 — Real Coin Asset Presentation Fix

Baseline: B2.37 real Test Tray coin assets.

## Scope
- Re-crop all nine real coin assets from the approved artwork sheet so neighboring source circles/white crescents are no longer exposed inside Flutter's circular coin mask.
- Keep the real image asset pipeline (`assets/coins/*.png` + `Image.asset`).
- Preserve coin name and inventory quantity as Flutter overlays inside the coin.
- Improve Test Tray readability by modestly enlarging focused and side coins on phone landscape and larger screens.
- Preserve Test Tray swipe/arrows, pagination, tap-to-details, long-press loadout management, DULA and SUROY behavior.
- Legacy Tray remains unchanged.
- No gameplay changes.

## Test Tray sizing
- Short landscape: focused 104, side 78.
- Larger layouts: focused 176, side 122.
