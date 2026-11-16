# B2.56.1 — Summon Camera & Confirmation Repair

- SUMMON auto-focus still targets currently legal summon hexes.
- When Zoom Lock is ON, SUMMON auto-focus may change horizontal X only; it preserves the player's current vertical Y and zoom scale.
- When Zoom Lock is OFF, SUMMON auto-focus may frame legal hexes in both X and Y as before.
- The first legal summon-hex tap cancels any remaining auto-pan animation frames, keeping the selected hex spatially stable so a second tap reliably confirms the summon.
- The obsolete B2.16 assertion that the literal `ALLAN` must be absent from the entire source file is removed; the current orb HUD contract remains tested directly.
- No intentional changes to Zone Affinity, Test Tray composition, AOE, traps, Snare, turn transitions, Day/Night, or Legacy Court.
