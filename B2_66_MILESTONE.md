# B2.66 — Siquijor Jumping Fish

Adds a small animated wildlife moment to the Siquijor Water/Ocean foreground while preserving the approved Court layout and gameplay.

- Adds a code-painted silver-blue fish to the existing Siquijor reef sanctuary accent.
- Uses an eight-second ambient cycle with anticipation ripples, a curved one-second jump, natural arc rotation, re-entry splash, and settling ripples.
- Keeps the animation below the playable hex field so it does not obstruct Court interaction.
- Applies only to Siquijor Water/Ocean; Davao Mountain Lake and its freshwater foreground remain unchanged.
- Adds no generated bitmap assets and changes no gameplay rules or state.
- Uses Flutter's ticker lifecycle, so animation activity follows the route's `TickerMode`.

