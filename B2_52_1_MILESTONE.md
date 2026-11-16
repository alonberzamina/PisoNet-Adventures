# B2.52.1 — Snare Compile Repair

This is a narrow production-code repair for B2.52.

- Removes the invalid `roundLimitAttacker` reference that was accidentally inserted in `moveForward()` and caused the project to fail compilation.
- Applies the Snare Wire attack-disable guard to the actual attack paths: Being attack, AOE attack, and direct Player attack.
- AOE attacks now record the Being's attack usage for the round so the approved `ATTACK ALREADY USED` rule also applies after an AOE attack.
- Movement behavior is otherwise unchanged: the trigger round blocks ATTACK; the following round blocks MOVE according to the B2.52 Snare state.
- No visual, Court, Battle Tray, camera, AOE footprint, Legacy, or tutorial/prototype changes.
