# B2.50.3 — New Court Camera Target Fix

## Baseline
Built directly from protected B2.49.2.

## Scope
- Zoom/pan is applied only to Test Tray → DULA → New Court (`B235GameplayMigrationLabScreen` with `liveGameplay: true`).
- Legacy/prototype routes retain their previous horizontal-scroll behavior.
- Tutorial mode is excluded from the camera experiment.

## Camera
- New Court world uses Flutter `InteractiveViewer`.
- Minimum scale: 1.0x.
- Maximum scale: 1.8x.
- Pinch zoom and pan enabled.
- Court biome, hexes, Beings, traps, highlights, effects, and field overlays remain inside the transformed world.
- HUD and Battle Tray remain outside the camera transform and stay fixed-size.

## Protection
- No changes to `dula_court_screen.dart` (Legacy Court).
- No gameplay-rule changes.
- No Court geometry changes.
