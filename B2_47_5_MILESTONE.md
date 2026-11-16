# B2.47.5 — Tablet Orientation + Carousel Gesture Architecture Fix

- Removes the static Android `screenOrientation=landscape` activity lock that caused tablet letterboxing / narrow portrait-style content behavior.
- Keeps phone orientation rules in `OrientationPolicy`: portrait menus, landscape Court.
- Tablets remain unrestricted and follow physical rotation.
- Tablet-landscape Test Tray uses the full safe-area width with no portrait max-width wrapper.
- The entire Test Tray coin showcase now owns the horizontal-drag gesture, so a swipe can begin directly on the large focused Coin.
- Dragging translates the whole showcase slightly for immediate feedback and then snaps one Coin left/right on release.
- Tap still flips the focused Coin + SFX; long-press still opens the Action Ring; side-Coin tap-to-center remains.
- Focused Coin remains topmost and keeps approved explicit device-class sizing.
- No Court rules, tutorial rules, combat, Trap logic, or Collection data behavior changed.
