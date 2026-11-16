# B2.41.1 — Court Overlay Wiring Fix

Corrective milestone for B2.41.

## Fix

- Adds the missing `_SeamlessSiquijorCourt` constructor parameters and fields required by the Court-level Being Action Ring / Attack Choice Ring overlay.
- Wires `actionRingBeingInstanceId`, MOVE, ATTACK, DETAILS, ring-close, and attack-choice callbacks through the Court widget contract.
- Preserves B2.41 visuals, idle animation, Being sizing, attack reach labels, damage feedback, ownership glow, summon behavior, and gameplay rules.
- No Trap redesign and no new gameplay rules.

## Validation target

Run `flutter analyze` first. The B2.41 undefined-parameter / undefined-getter errors must be gone before running the full test suite.
