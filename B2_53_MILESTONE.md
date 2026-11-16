# B2.53 — New Court HUD & Day/Night Redesign

Built from the confirmed B2.52.1 baseline.

## Approved presentation changes
- New Court only.
- Three Turn/Action charges now render as free-floating red elemental orbs above ALLAN.
- Turn/Action and ALLAN orbs use identical 14× scale dimensions and the same depth/glow/inactive visual language.
- Turn orb count is capacity-driven (`maxActions`) and is currently set to 3 so a future 4/5 action rule does not require a HUD redesign.
- Five ALLAN orbs remain blue and retain existing ALLAN charge behavior.
- No labels, numeric counters, panel, or background are added around either orb row.
- The old top action-count chip is removed.
- The top center now contains a compact circular half-Sun / half-Moon Day/Night medallion.
- The battle Round chip remains visible and independent from the environmental cycle.
- Day/Night base cycle is 3 rounds Day followed by 2 rounds Night, repeating.
- Environmental time has a separate `_dayNightCycleShift` hook so future Power Coins can delay/advance the environmental clock without changing the battle Round.
- PASS receives the approved larger gold treatment.
- Transparent Battle Tray and centered Coin rack are preserved.

## Protected systems
B2.52.1 gameplay remains the foundation. Court geometry/art, zoom/pan, Being placement, summon behavior, traps, AOE, Snare, combat feedback, Home Guard, turn transitions, Coin interactions, and Legacy Court are not intentionally changed.
