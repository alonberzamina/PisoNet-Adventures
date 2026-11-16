# B2.40 — New Court Interaction Package

Built from B2.39.1.

- Battle Tray coins show their ALLAN requirement as up to five blue orbs inside the top of each coin.
- Current ALLAN affordability is reflected by funded vs dim required orbs.
- Battle Tray tap remains focus-only; long press uses the Coin Action Ring.
- Deployed Being tap is focus-only; long press opens a Being Action Ring with MOVE / ATTACK / DETAILS.
- MOVE enters a legal-destination mode and highlights only empty legal destination hexes; the move resolves only after a legal destination hex is tapped.
- ATTACK opens attack choices, then highlights only legal enemy Being targets; resolved attacks drive lunge/recoil/damage feedback.
- Summon Placement remains Home-only and auto-pans to the summoning player's Home Zone.
- Summoned Beings remain 2D action figures, not coins.
- Home A figures face right; Home B figures are mirrored to face left.
- Action figures are bottom-anchored and clipped to their own hex polygon so they never obstruct a neighboring hex.
- Occupied hex floors glow with the owning player's universal side color.
- HP is displayed as a thin vertical gauge on the back side of the Being figure (left for right-facing Home A units, right for left-facing Home B units).
- Existing Flutter damage/lunge/recoil presentation remains engine-driven; the UI does not calculate combat outcomes.
