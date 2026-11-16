# B2.98 — Angkol Sling Bag Summoning Devices

## Device catalog

- Existing owner-colored Tribal Gauntlet.
- Angkol Heirloom Weaver sling bag.
- Angkol Night Hunter sling bag.
- Angkol Balete Guardian sling bag.

Each player receives a stable device derived from Court ID and player ID. The
assignment does not reroll when the same match is resumed, while all three
Angkol styles remain available across Courts and players.

## Combat behavior

- Angkol devices inherit the validated direct-attack session lifecycle.
- They remain visible while Guardian Veil or another defense decision is open.
- Five visible integrity ornaments track the player's remaining hearts.
- Heart loss permanently removes one ornament whenever the device reappears.
- Break fragments use style-specific bronze, copper, wood, and moss-brass
  materials.
- Fade begins only after the attack or defense session finishes.

## Included maintenance

- Aligns the stale B2.92 source-contract expectation with
  `_finishGauntletAttackSession`.

## Manual checks

1. Open several Courts and confirm that the device assignment is stable.
2. Directly target an Angkol owner and verify the complete device appears.
3. Open Guardian Veil and confirm the device remains visible.
4. Deduct hearts and verify one persistent ornament disappears per heart.
5. Verify material-matched fragments rotate and fall on damage.
