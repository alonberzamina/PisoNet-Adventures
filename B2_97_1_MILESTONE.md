# B2.97.1 — Attack-Synchronized Gauntlet Exit

The direct-attack gauntlet now follows the attack event rather than an
independent visibility timeout.

## Behavior

- Targetable gauntlet appears and pulses at its owner's screen edge.
- Committing the attack keeps the gauntlet visible for the full 520 ms impact
  and fragment-loss animation.
- Once damage has resolved, the gauntlet fades and slides toward its edge over
  1.2 seconds.
- A protected or non-damaging direct attack retains its impact response without
  requesting a broken plate.
- Removed the obsolete procedural-core `pulse` local that caused the analyzer
  warning after production artwork replaced the painted body.

## Manual checks

1. Target each player directly and confirm the gauntlet shines.
2. Commit a damaging attack and confirm the gauntlet remains through impact.
3. Confirm a fragment falls only when a heart is deducted.
4. Confirm the gauntlet then fades slowly toward its screen edge.
5. Run `flutter analyze` and `flutter test`.
