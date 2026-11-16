# B2.39 — Summon Placement + 2D Being Action Figures + Combat Feedback Foundation

## Locked implementation
- Starting ALLAN remains 3/5 through the existing DulaMatchController.
- Battle Tray tap focuses only; long press opens the Coin Action Ring.
- Being ring: SUMMON / DETAILS. Trap ring: DEPLOY / DETAILS presentation.
- SUMMON automatically pans to the current player's Home Zone.
- Only empty Home Zone hexes can be chosen. First tap selects; second tap confirms.
- Successful summon uses the existing controller transaction (Coin consumption + ALLAN cost) and binds the new Being instance to the chosen Court hex.
- Summoned Beings render as 2D action figures, not coin artwork.
- Home A / player A figures face right and use gold ownership treatment.
- Home B / player B figures face left and use cyan ownership treatment.
- A compact HP bar is attached to each field figure.
- BeingBattleFigure includes Flutter presentation primitives for attack lunge, recoil and floating actual damage loss (e.g. -24), with animated HP drain.

## Scope note
The action-figure animation primitives are now in Flutter and ready to be driven by resolved combat state. The New Court's full attack-selection/target-control migration remains a separate gameplay wiring step; this milestone does not invent new combat rules.
