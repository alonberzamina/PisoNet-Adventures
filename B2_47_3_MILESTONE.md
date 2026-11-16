# B2.47.3 — Responsive Architecture + Focused Coin Sizing Fix

- Clears stale orientation requests at bootstrap before device classification.
- Defers the real menu orientation policy until after first-frame window metrics exist.
- Small screens keep forced portrait menus and forced landscape Court gameplay.
- Tablets defer to the operating system and follow physical portrait/landscape rotation.
- Test Tray uses physical display class for phone/tablet classification instead of a potentially letterboxed widget viewport.
- Phone portrait keeps a true 210 px focused Coin with one visible side Coin on each side.
- Tablet portrait keeps a 280 px focused Coin with two side Coins on each side where width permits.
- Tablet landscape uses the full available width, a height-aware 240–300 px focused Coin, ~100 px side Coins, and a width-adaptive ~7+ Coin rail.
- Focused Coin is rendered independently above the side-Coin PageView so side Coins can tuck behind it without shrinking or covering it.
- Carousel wraps continuously; arrows remain removed; swipe/drag and side-Coin tap remain navigation methods.
- Tablet-landscape Tray layout uses compact actions and a shorter fixed bottom navigation to prevent the DULA/SUROY overflow seen in B2.47.1/B2.47.2.
- Coin flip + SFX, Coin Action Ring, categories, Collection integration, Court, tutorial, combat, and Trap rules are unchanged.
