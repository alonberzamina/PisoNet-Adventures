# B2.93 — Responsive Diego Summon Camera Repair

Baseline: B2.92 direct-attack gauntlet receiver.

- Removes the incorrect small-screen blanket suppression for SUMMON camera movement.
- Uses the scaled Court width and live viewport width to decide whether panning is needed.
- Captures the summoning player's Home before the post-frame animation begins.
- Aligns Maya to the left boundary and Diego to the right boundary.
- Clamps both destinations to the valid side-framing range.
- Preserves the exact vertical translation, zoom matrix, and 400 ms cancellable animation.
- Leaves Trap DEPLOY camera behavior unchanged.
