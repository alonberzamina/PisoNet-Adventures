# B2.97.2 — Defense-Held Gauntlet and Visible Fragment Break

## Attack-session ownership

- The direct-attack gauntlet remains visible while Guardian Veil or another
  defense decision is pending.
- Activating Guardian Veil holds the intact gauntlet through the defense
  confirmation, then starts the slow exit.
- Declining Guardian Veil now triggers the previously missing gauntlet impact
  and fragment-loss sequence when a heart is deducted.
- The 1.2-second fade starts only after the attack or defense session finishes.

## Fragment visibility

- Replaced the tiny single triangle with three owner-matched metallic armor
  fragments.
- Fragments use outward velocity, rotation, gravity, metallic gradients, and a
  slower 850 ms damage sequence.
- Fragment painting may extend beyond the gauntlet sprite bounds.

## Manual checks

1. Start a direct attack while Guardian Veil is available.
2. Leave the decision open and confirm the gauntlet remains visible.
3. Activate Guardian Veil and confirm no armor fragment is lost.
4. Repeat, decline Guardian Veil, and confirm three visible fragments fall as
   the heart is deducted.
5. Confirm the gauntlet fades only after the selected outcome completes.
