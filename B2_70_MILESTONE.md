# B2.70 — Runtime Court Affinity Resolution

Completes the data-driven Court architecture by connecting live healing and aura presentation to each selected Court's explicit zone affinity.

- Passes the selected `CourtDefinition` into every new and restarted Dula match.
- Replaces Siquijor-specific zone-index comparisons with `CourtZoneDefinition.affinity` resolution.
- Uses one affinity resolver for start-of-round healing and the visible Being affinity aura.
- Locks Duwende as a dual Village/Forest Being while retaining Forest as its primary display biome and Earth Affinity as its lore-facing trait.
- Expresses Sirena's Aquatic compatibility as Coast/Water affinities rather than hard-coded zone positions.
- Keeps Zone Affinity healing-only at up to +30 HP when a new round begins.
- Adds cross-Court tests for Siquijor, Davao, and Biringan, including the approved Vanishing Road Duwende behavior.
- Preserves Court visuals, ambient animations, battle rules, and all non-affinity gameplay.

