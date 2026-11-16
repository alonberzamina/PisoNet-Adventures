# B2.44.4.4 — Tutorial Flow Completion Fix

- Fixes the blocking MOVE lesson by transitioning Tutorial Dula from deployment-only Round 1 into Round 2 immediately after the first summon.
- MOVE now updates its tutorial instruction state when MOVE mode is actually entered, then advances only after a legal destination is completed.
- Adds a controlled tutorial enemy after the movement lesson so ATTACK training always has a legal target.
- ATTACK guidance now progresses through ATTACK → choose attack → red target instead of one combined ambiguous instruction.
- Trap deployment guidance now reflects deploy/hex/confirm sub-state.
- After Trap training, the tutorial prepares a controlled one-Heart finishing situation with a Maya Aswang positioned to legally attack Diego, allowing the victory lesson to be completed.
- Normal Dula / B2.43.1 gameplay rules are unchanged; all scripted setup is gated by tutorialMode.
