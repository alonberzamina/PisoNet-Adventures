# B2.65 — Davao Court Rearrangement

Approved Court 02 zone-order update built from B2.64.1.

## New Davao order
1. HOME A — Tropical Rainforest (`forest`)
2. NEAR A — Mountain Settlement (`village`)
3. CENTER — Mountain Lake (`water`, `aquatic`)
4. NEAR B — Volcanic Clearing (`clearing`)
5. HOME B — High Forest (`forest`)

## Integration
- Biomes carry their terrain/affinity tags to their new tactical positions.
- Mountain Settlement retains Village gameplay behavior.
- Mountain Lake is freshwater and does not receive the Ocean tag.
- High Forest receives the mossy/highland front-accent treatment at Zone index 4.
- All modular scenery and front accents follow the biome renderer automatically.

## Protected
- Court geometry remains five zones, six playable hexes per zone and 30 total.
- Siquijor Court 01 remains unchanged and remains the default/fallback Court.
- Direct-player targeting continues to use HOME/NEAR/CENTER positions.
- No Being, Trap, Battle Tray, camera, weather or balance rules changed.
