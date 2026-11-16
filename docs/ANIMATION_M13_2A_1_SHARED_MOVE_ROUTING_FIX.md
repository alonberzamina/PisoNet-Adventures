# ANIMATION-M13.2A.1 — Shared Move Pose Routing Fix

Purpose: make locomotion artwork visibly replace idle artwork during Court travel.

Changes:
- Adds explicit `moveActive` presentation state from the Court move visual.
- Keeps Sirena on `sirena_right/left_03.png` for normal movement while travel is active.
- Keeps Sirena Water Travel separate and unchanged.
- Keeps Manananggal on `move_1 -> move_2 -> move_3` while travel is active.
- Suppresses idle bob/sway while locomotion is active so idle motion cannot visually muddy the movement pose.
- Stops `movePulse` returning to zero from incorrectly starting a second move animation after arrival.
- Does not change movement legality, range, destination, ALN, damage, timing of gameplay resolution, or balance.

Acceptance criteria:
1. Sirena visibly changes from idle to her movement artwork during ordinary movement.
2. Manananggal visibly cycles through movement artwork during movement.
3. Removing the Court move visual does not replay movement.
4. Water Travel behavior remains intact.
5. Existing tests and full regression pass.
