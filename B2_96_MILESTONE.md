# B2.96 — Proportional Direct-Attack Gauntlet Receiver

Baseline: manually validated B2.95.1 camera production with B2.95.2 test alignment.

- Replaces fixed small/large gauntlet presets with continuous viewport geometry.
- Scales visible height from usable battle height, clamped from 92 to 270.
- Preserves an approximately 30% visual width ratio with a viewport-width cap.
- Keeps a minimum 44 logical-pixel touch slot without enlarging small-screen art.
- Places 28% of the touch slot outside the side edge to protect playable hexes.
- Positions the receiver around 36% of viewport height while respecting HUD clearances.
- Scales linework, glow blur, impact flash, sparks, and break fragments with the art.
- Preserves mirrored handedness, target glow, Heart-linked plates, hit animation,
  edge entrance, and fade-out behavior.
- Makes no summon-camera, gameplay, affinity, Court asset, or Trap changes.
