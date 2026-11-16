# B2.47.6 — Root Tablet Orientation + Crisp Swipe Fix

- Fixes tablet/phone classification at the root by reading the full physical `FlutterView.display` size instead of the potentially portrait-letterboxed Flutter view size.
- Tablets explicitly allow all four device orientations so Android can leave any stale portrait-compatible state and follow physical rotation.
- Phones keep the established rule: portrait menus / landscape Court.
- Keeps Android activity free of any static `screenOrientation` lock.
- Replaces free-follow carousel dragging with a crisp threshold swipe: coins remain parked while the finger moves, then advance exactly one Coin when the swipe threshold/velocity is met.
- Swipe can begin on the focused center Coin; short taps still flip + play SFX; long-press still opens the Action Ring; side-Coin tap-to-center remains.
- Preserves focused Coin device-class sizes, side Coin layering, categories, Collection integration, Court, tutorial, combat and Trap behavior.
