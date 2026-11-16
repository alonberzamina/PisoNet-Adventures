# B2.62 — Davao Court 02: Mount Apo Foothills

Built from the approved B2.61.2 Court Selector Test Repair baseline.

## Added
- Registers `davao_02` as **DAVAO — COURT 02** in the reusable Court registry.
- The existing Test Tray selector lists Siquijor Court 01 and Davao Court 02 automatically.
- Preserves the proven five-zone / six-hex structure (30 playable hexes).
- Adds Court-specific environment labels while keeping gameplay terrain tags independent.
- Adds a Davao Mount Apo foothills palette and pointer-transparent identity artwork.
- Removes Siquijor reef/coral accents from Davao's freshwater Mountain Lake presentation.

## Davao Court 02 zones
1. HOME A — Foothill Village (`village`)
2. NEAR A — Tropical Rainforest (`forest`)
3. CENTER — Volcanic Clearing (`clearing`)
4. NEAR B — Mossy Highland Forest (`forest`)
5. HOME B — Mountain Lake (`water`, `aquatic`)

## Protected
- Siquijor Court 01 remains the default and is unchanged.
- Existing Dula engine, Being/Trap rules, Tiyanak, Battle Tray, camera, weather, save/continue and fallback behavior remain unchanged.
- Unknown Court IDs still fall back safely to Siquijor Court 01.
