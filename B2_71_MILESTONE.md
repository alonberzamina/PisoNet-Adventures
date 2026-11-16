# B2.71 — Canonical Named Court Services

Introduces the approved internal names as real production domain services, not frontend labels, comments, or unused constants.

## BibayCourtManifest

- Serves the canonical Court collection, stable lookup, default Court, and Dula/Suroy availability views.
- Is used by Test Tray Court selection, battle-screen Court resolution, and default Court parameters.
- Delegates to the compatible underlying registry so saved Court IDs and historical tests remain stable.

## DudayAffinityResolver

- Is the single authoritative Being-to-zone affinity matcher.
- Is called by live start-of-round healing and by the visible affinity aura.
- Preserves Duwende's Village/Forest dual affinity and Sirena's Coast/Water compatibility.

## LaikaAmbientDirector

- Resolves a Court's visual profile and enabled effects for a particular zone.
- Is called by Court rendering, Siquijor jumping fish, Davao geyser, and Biringan ambient foreground routing.
- Preserves reduced-motion handling and existing animation lifecycles.

No names are exposed in the interface. No stable data IDs, Court visuals, affinities, or gameplay rules are changed.

