# B2.94 — Runtime Diego Summon Camera Repair

Baseline: B2.93.1 test-aligned responsive summon camera.

- Resolves the summoning Home directly from the active match player.
- Frames the actual legal Home hex centers instead of a theoretical Court edge.
- Uses a pure, executable viewport geometry service for clamped translation.
- Re-commits the destination after the 400 ms animation so InteractiveViewer
  cannot leave the camera at an intermediate normalized transform.
- Adds phone-landscape Maya, Diego, full-fit, and InteractiveViewer transform tests.
- Makes no gauntlet sizing, gameplay, affinity, Court, Trap, or asset changes.
