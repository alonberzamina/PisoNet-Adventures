# B2.73 — Court Integrity Diagnostics

B2.73 adds a development-only audit surface backed by the same canonical
services used in battle. It does not alter approved Court visuals or gameplay.

## Diagnostics

- Shows a PASS or actionable manifest errors for every production Court.
- Lists all five zones with biome, affinity, terrain tags, visual variant,
  ambient effects, and matching Beings.
- Confirms Duwende's approved Forest + Village affinity wherever it appears.
- Resolves ambient effects through `LaikaAmbientDirector`, affinity through
  `DudayAffinityResolver`, and Courts through `BibayCourtManifest`.
- Remains absent from player navigation and hides audit details in release mode.

## Protected behavior

Siquijor, Davao, and Biringan retain their B2.72 zone order, terrain, affinity,
art, front accents, and animations.
