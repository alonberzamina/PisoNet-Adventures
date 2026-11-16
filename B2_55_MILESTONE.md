# B2.55 — Navigation-Friendly Zoom Lock

- Revises New Court Zoom Lock behavior only.
- Unlocked: pinch zoom + horizontal pan + vertical pan.
- Locked: zoom scale is frozen and manual vertical drag is disabled, while horizontal drag remains enabled for zone/biome navigation.
- Existing camera transform is preserved when toggling lock.
- Automatic gameplay-directed camera movement remains possible because the TransformationController is unchanged.
- Session Continue continues to persist the Zoom Lock state and camera transform.
- Legacy/tutorial/prototype camera paths are unchanged.
