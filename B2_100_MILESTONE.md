# B2.100 — Six-Device Catalog Restoration

## Corrected catalog

The summoning-device catalog now contains the six approved designs:

1. Tribal Woven Gauntlet
2. Tribal Gilded Gauntlet
3. Tribal Steel Gauntlet
4. Angkol Heirloom Bag
5. Angkol Night Hunter Bag
6. Angkol Balete Guardian Bag

The former player-specific gauntlet files were discovered to be different
designs. They are now independent catalog entries. Player ownership controls
orientation only: Maya presents the left-hand direction and Diego presents the
opposite direction without changing the selected artwork.

## Assignment and selection

- Automatic assignment remains deterministic for Court and player identity.
- All six devices are reachable through the automatic assignment pool.
- `mayaSummoningDevice` and `diegoSummoningDevice` are explicit screen-level
  selections. If either is omitted, deterministic automatic assignment is
  used for that player.
- Every style retains the B2.97 attack-session behavior and B2.99 tablet scale.
