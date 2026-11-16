# B2.47 — Responsive Device-Class & Tray Carousel Milestone

## Orientation policy
- Small-screen non-Court screens remain portrait-only.
- Small-screen Court/gameplay remains landscape-only.
- Tablets are no longer forced into portrait: menus, Tray, Collection, settings and Court may follow portrait or landscape device orientation.
- Leaving Court restores the device-class menu policy instead of globally forcing portrait.

## Test Tray responsive carousel
- Small portrait: center Coin + one side Coin on each side (3 visible context).
- Tablet portrait: center Coin + two side Coins on each side (5 visible context).
- Tablet landscape: uses full available landscape width with a narrow viewport fraction intended to expose roughly 7+ Coin positions depending on width.
- Tablet portrait focused Coin target: 280 px; side Coins: 100 px.
- Tablet landscape uses compact vertical sizing to avoid the prior bottom RenderFlex overflow while retaining a dominant focused Coin.

## Preserved
- Categories ALL / BEINGS / TRAPS / POWER.
- Collection ↔ Test Tray workspace navigation.
- Full-Coin flip + SFX + grayscale COMING SOON back.
- Hold Coin Action Ring (DETAILS / REMOVE / REPLACE).
- Court/tutorial/combat/trap rules unchanged.
