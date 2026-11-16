# B2.35 — Existing Gameplay → New Court Migration Screen

This is an isolated migration milestone. The normal DULA route remains intact.

## Included
- Separate NEW COURT entry from PLAY.
- B2.33/B2.34 Siquijor Court presentation and compact HUD.
- Existing DulaMatchController / DulaRuleset.allanDeployment as the gameplay-state authority.
- YOUR TRAY loadout passed into the new Court battle tray.
- Live Round, current player, Actions, ALLAN Charge, 3-minute timer, pause and PASS state.
- Existing 30-hex visual hit architecture preserved.

## Deliberately not switched over
The normal DULA screen is unchanged. This migration screen must reach gameplay parity before replacing it.

## Next parity work
Being summon UI/resolution, trap deployment/reactive windows, Being rendering, movement, attacks/combat and target highlighting should be moved one system at a time from DulaCourtScreen into this presentation.
