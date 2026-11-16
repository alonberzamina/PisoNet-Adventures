# B2.75.1 — Timer Test Regression Alignment

B2.75.1 replaces one brittle character-distance regular expression in the
B2.75 timer test with structural source assertions.

The repaired contract independently confirms that automatic timeout and manual
PASS each:

- advance the match exactly once; and
- enter the same generation-guarded turn transition.

The working B2.75 timer implementation is unchanged. All Court data, gameplay,
affinities, visuals, assets, animations, audio, and HUD behavior are unchanged.
