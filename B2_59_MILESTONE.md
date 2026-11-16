# B2.59 — Living Court: Time & Weather

B2.59 builds on the confirmed B2.58 Court interaction/animation baseline.

## Time-of-day Court cycle

The existing independent 3-Day / 2-Night environmental clock now drives five visual Court stages:

1. Morning
2. Midday
3. Afternoon
4. Dark Night
5. Dawn

The sequence repeats without changing the battle-round counter. Court lighting transitions over 1.5 seconds and never blocks gameplay input.

## Weather v1

Weather is independent from time of day and has three presentation-only states:

- Clear
- Cloudy
- Rainy

Weather persists for multiple rounds (2–4 rounds in the initial deterministic test sequence) before changing. Cloudy adds moving soft cloud cover; Rainy adds a darker wet-weather treatment and animated rain. Weather has no combat, movement, ALLAN, trap, affinity, or healing modifiers in B2.59.

## Continue Dula

Continue Dula preserves:

- current time-cycle position through the existing independent environmental clock
- current weather
- rounds remaining in the current weather state
- weather-sequence position

Resuming a Dula therefore restores the same environmental state instead of rerolling it.

## Protected baseline

B2.58 camera rules, Zoom Lock, SUMMON/Trap focus, movement animation, affinity aura/heal burst, Test Tray roster, combat, traps, AOE, Snare, Day/Night HUD architecture, and Legacy behavior are intentionally preserved.
