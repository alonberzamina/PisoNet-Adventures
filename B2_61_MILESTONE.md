# B2.61 — Multi-Court Foundation

Architecture-only milestone based on B2.60.2.

## Added
- Reusable `CourtDefinition`, `CourtZoneDefinition`, position, biome and terrain-tag model.
- `CourtRegistry` with the current Siquijor battlefield registered as `siquijor_01` / Court 01.
- New Court screen accepts `courtId`; unknown IDs safely fall back to Court 01.
- Gameplay migration lab forwards the selected Court ID.
- Rendering labels/biomes are now sourced from the selected Court definition instead of duplicated hard-coded arrays.

## Court 01 preserved
- HOME A — Village
- NEAR A — Forest
- CENTER — Clearing
- NEAR B — Coast
- HOME B — Water/Ocean
- 6 playable hexes per zone / 30 total.

No Court 02 content is introduced in this milestone. Existing B2.60.2 gameplay and visuals are intended to remain unchanged.
