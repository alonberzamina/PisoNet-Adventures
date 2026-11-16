# ANIMATION-M13.1 — Manananggal Sirena-Style Artwork Workflow Lock

## Purpose

Manananggal's runtime architecture is already compatible with the professional Being animation system, but the current M12 production artwork was created under a pixel-derived canonical-asset policy. In gameplay this produces weaker pose differentiation than Sirena.

M13.1 changes the production rule for **future Manananggal replacement artwork**.

## Locked rule

**One meaningful pose = one separately authored complete transparent PNG.**

The approved Manananggal artwork is a character-design reference. It is **not** a puppet sheet or parts source.

Production frames must not be created by cutting, cropping, moving, rotating, stretching, warping, or recombining wings, arms, torso, viscera, or other body pieces from one master image. Do not generate a large sprite sheet and crop the poses out of it.

Both ownership directions must receive authored pose artwork:

- Maya-owned Manananggal faces right.
- Diego-owned Manananggal faces left.
- Runtime mirroring is not a replacement for directional artwork.

## Why the old atlas is not deleted yet

The existing `assets/beings/manananggal_production_atlas` remains live so this milestone cannot break gameplay while replacement artwork is being authored.

The replacement target is reserved as:

`assets/beings/manananggal_pose_atlas_v2/`

The renderer must not switch to v2 until the required artwork is complete and Court-scale certified.

## Upper-body pose inventory

- idle_1 / idle_2 / idle_3
- alert
- move_1 / move_2 / move_3
- dagit_1 / dagit_2 / dagit_3
- hagupit_1 / hagupit_2 / hagupit_3
- pagaspas_1 / pagaspas_2 / pagaspas_3
- hit_1 / hit_2
- summon
- defeat
- victory

Each exists separately for right and left ownership directions.

## Lower-body pose inventory

The anchored lower body receives only legal visual states:

- idle_1 / idle_2 / idle_3
- alert
- hit_1 / hit_2
- summon
- defeat
- victory

The lower body must never receive move, Dagit, Hagupit, or Pagaspas artwork because it cannot perform those actions.

## Visual readability requirements

### Move
Read as wing-powered flight: **upstroke → glide → downstroke**.

### Dagit
Read as **anticipation → aerial claw strike → follow-through/recovery**.

### Hagupit
Read as **body recoil → maximum lash extension → retraction/recovery**. The VFX cannot be the only thing communicating the attack.

### Pagaspas
Read as **wing-load anticipation → powerful downstroke → rebound**. The wings must drive the action.

### Hit
Use real reaction artwork showing loss of balance. Procedural shake is secondary.

### Defeat
Upper body visibly loses controlled flight. Lower body receives a dedicated defeat pose rather than silently falling back to idle artwork.

## Production hierarchy

1. Authored pose artwork creates the action.
2. Procedural transforms add momentum and secondary motion.
3. Skill VFX add energy and impact.

Do not reverse this hierarchy.

## Acceptance gate for later M13 artwork milestones

Do not switch the live renderer to the v2 atlas until:

- all required standalone PNGs exist;
- both directions are complete;
- no pose was built by cut-and-splice construction;
- key semantic poses are visibly distinct at actual Court size;
- Dagit, Hagupit, and Pagaspas remain understandable with VFX temporarily hidden;
- no pose clips;
- character identity stays faithful to the approved Manananggal design;
- analyzer and regression tests pass.

## Scope

M13.1 changes **art-production policy only**. It deliberately does not alter damage, range, ALN, attack IDs, split-body rules, movement legality, AI behavior, or Court scale.
