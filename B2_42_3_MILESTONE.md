# B2.42.3 — Battle State, Victory & Audio Polish

Approved New Court combat polish milestone.

- Enforces the existing per-Being MOVE-once-per-round rule in the New Court UI: a moved Being no longer shows legal MOVE hexes and MOVE is disabled/dimmed in its Action Ring.
- Adds a dedicated anti-spam Invalid Move SFX (short blocked knock/click) with no modal feedback.
- Adds reusable attack-family SFX, including distinct Claw/Slash and Pounce sounds, plus heavy/projectile/water families.
- Upgrades Being defeat presentation to a longer lethal-hit/collapse/dissipate sequence with particles and stronger defeat SFX.
- Exposes the engine's 0-Heart terminal state as a cinematic New Court victory overlay. The Court is locked, darkened, and the winner is announced as MAYA WINS! or DIEGO WINS!.
- Victory overlay offers exactly PLAY AGAIN and BATTLE TRAY.
- Adds a victory sting and BGM ducking.
- Adds visible New Court Music and SFX controls with session-persistent independent volume/mute state (defaults Music 40%, SFX 80%).
- Preserves Direct Player Attack, Home Guard, Heart-loss feedback, top-layer damage, relative Being scale, Action Rings, reach highlighting, BGM, and the no-routine-popup interaction rules.

Trap deployment remains B2.43.
