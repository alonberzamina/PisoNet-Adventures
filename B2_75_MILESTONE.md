# B2.75 — Turn Clock Production Lock

B2.75 hardens the manually verified B2.74 clock for production lifecycle and
match-state transitions without changing its player-facing design.

## Production contracts

- Maya → Diego and Diego → Maya always allocate a fresh turn clock.
- Rounds 1–19 allocate 3:00; Round 20 onward allocates 1:30.
- Manual PASS and automatic timeout use the same controller transition.
- Each active timer is generation- and incoming-player-guarded.
- Backgrounding, hiding, or interrupting the app cancels the active timer while
  preserving the displayed seconds.
- Resuming creates one replacement timer for the same player and remaining
  time; it never creates duplicate periodic timers.
- Turn banners, victory, Play Again, and saved-session resume remain protected
  by the same timer lifecycle.

All Courts, affinities, combat rules, assets, animations, audio, and HUD design
remain unchanged.
