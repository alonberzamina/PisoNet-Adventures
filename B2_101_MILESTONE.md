# B2.101 — Nanai Mangkukualam and ALN identity

## Court guidance

- Consolidates Court tutorial guidance under Nanai, titled **Mangkukualam**.
- Uses all three approved Nanai portraits by guidance role: Balete Herbalist,
  Agimat Scholar, and Night Ritualist.
- Places Nanai at the lower-left or lower-right of the Court, below the Battle
  Tray in paint order so the tray remains the foreground HUD.
- Lets the player swap Nanai's side or collapse and restore her explicitly.
- Keeps routine damage, healing, misses, blocks, traps, turns, and victory in
  the existing immediate battle-feedback system.

## ALN identity

- Changes player-facing `ALLAN` terminology to `ALN`.
- Gives the three red Turn orbs the Baybayin glyph `ᜀ`.
- Gives the five blue ALN orbs the sequence `ᜀ · ᜎ · ᜎ · ᜀ · ᜈ᜔`.
- Keeps glyphs visible in both charged and depleted orb states.

## Verification

- Adds `b2_101_nanai_aln_identity_test.dart` for layer order, side controls,
  role assets, and exact Baybayin glyph contracts.
- Run `flutter analyze` and `flutter test` after recreating platform files.
