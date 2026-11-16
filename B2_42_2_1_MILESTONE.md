# B2.42.2.1 — No-Popup Regression Cleanup

Corrective patch on B2.42.2. No gameplay-rule changes.

## Changes
- Updated B2.39 summon regression expectations to the approved Court-driven, no-routine-popup summon flow.
- Updated B2.40 MOVE/ATTACK regression expectations to require legal hex/target highlighting without instruction banners.
- Removed the remaining Round 1 MOVE and ATTACK SnackBars. Attempting those unavailable actions now closes the action ring and emits the existing non-blocking invalid-action SFX only.
- Preserved B2.42.2 BGM, Battle SFX foundation, direct-player attack/Heart loss, Home Guard behavior, Being scale/animation, and Court interaction architecture.
- Trap deployment remains reserved for B2.43.
