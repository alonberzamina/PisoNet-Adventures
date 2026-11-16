# B2.95 — Diego Summon Camera Controller Reattachment

Baseline: B2.93.1 plus B2.94 Home-hex geometry.

- Replaces the Court TransformationController when SUMMON begins.
- Keys InteractiveViewer to the new controller identity so stale Home A view
  state cannot survive into Diego's Home B summon framing.
- Starts the existing 400 ms animation only after the new controller is attached.
- Removes the stale-X early return that could suppress Diego movement.
- Commits the final target through the newly attached controller.
- Adds a widget test covering controller identity replacement at phone-landscape size.
- Includes the B2.94 analyzer brace correction.
- Does not change gauntlet sizing, gameplay, Court assets, affinities, or traps.
