# B2.42.1 — Combat Overlay Compile & Regression Fix

Corrective milestone for B2.42.

- Replaces the invalid `_buildZoneMesh` combat-feedback lookup with the Court's existing `_PerspectiveHexMesh` geometry.
- Keeps floating combat feedback in the global top overlay and uses explicit double coordinates.
- Removes obsolete local Being damage-animation fields after damage feedback moved to the Court overlay.
- Aligns legacy HUD and B2.39 source-contract tests with the approved dynamic Player HUD and global damage-feedback architecture.
- No gameplay-rule changes.
- No Trap implementation.
