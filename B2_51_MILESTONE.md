# B2.51 — New Court AOE Mechanics

Scope: Test Tray → DULA → New Court only.

## Enabled
- AOE-capable attacks now use a two-step field interaction: first tap selects/previews the primary tactical zone; tapping the same primary area again commits the attack.
- Legal primary AOE zones are highlighted before selection.
- After primary-zone selection, the complete affected zone footprint is highlighted, with the primary zone emphasized.
- Existing domain AOE resolution is now wired to live New Court gameplay, so all enemy Beings in the affected footprint receive the attack damage independently.
- Each damaged Being receives its own recoil pulse and floating damage value; defeated Beings clean up from the Court after the defeat beat.
- Existing Player/HOME AOE rule remains intact: Player Heart damage can occur only when HOME is the primary selected area, never because HOME is merely collateral in a wider footprint.
- AOE can be anchored by tapping an eligible enemy Being or by tapping a legal Court hex in the desired tactical zone.
- Existing attack audio, damage audio, defeat audio, and Heart-loss audio are reused for AOE resolution.

## Protected
- Legacy Court is unchanged.
- Tutorial/prototype AOE interaction is unchanged; B2.51 wiring is gated to live New Court gameplay.
- Existing AOE data model, engine footprints, and match-controller resolution remain unchanged from B2.50.10.
- Coin Tray, ALLAN orbs, transparent Battle Tray, zoom/pan camera, summon, movement, traps, and non-AOE attacks are not redesigned.
