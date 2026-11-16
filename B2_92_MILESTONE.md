# B2.92 — Direct-Attack Gauntlet Receiver

Extends the tested B2.91 Court build without changing combat rules.

- Maya uses a left-side, left-hand vertical tribal gauntlet.
- Diego uses the mirrored right-side, right-hand version.
- The receiver is a fixed screen-edge overlay, independent of Court camera movement.
- It appears only while a direct player attack is legal or its impact is resolving.
- A pulsing owner-color chamber glow communicates that the gauntlet is targetable.
- Remaining armor plates follow the player's current Hearts.
- A successful Heart loss produces sparks, a crack flash, and a falling plate fragment.
- Exit uses a 320 ms edge retraction with a 300 ms fade; entrance mirrors it.
- The HUD Hearts remain the authoritative life display; no floating `-1 Heart` text is shown.
