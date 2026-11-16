# B2.41 — New Court Being Combat Polish

Built from B2.40.

- Enlarges deployed 2D Being figures to use the largest safe readable area while remaining bottom-anchored and clipped to their own hex.
- Adds Flutter-driven idle motion profiles per Being (subtle breathing/sway/hover/bounce) with a fixed bottom anchor; combat lunge/recoil temporarily overrides idle motion.
- Moves the Being Action Ring and Attack Choice Ring to the Court-level top interaction layer so neighboring hexes, figures, scenery, glows, and HP bars can never paint over the controls.
- Attack choices now show attack name, damage, and reach (MELEE / RANGE 1 / RANGE 2 / ZONE / AOE as defined by the attack).
- Legal target highlighting continues to derive from the selected attack reach.
- Preserves the approved floating damage feedback, animated HP drain, lunge/recoil presentation, occupied-hex ownership glow, bottom-anchored thin HP gauge, Home A right-facing / Home B left-facing figures, Coin Action Ring, summon placement, and Battle Tray ALLAN orbs.
- No Trap deployment redesign is included; Trap presentation remains scheduled for the next dedicated milestone.
