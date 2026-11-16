# M76.16.2 — Literal Dula-Look Suroy Presentation Fork

## Locked architecture

- Dula is frozen.
- Suroy imports no Dula presentation, domain, HUD, court, or gameplay code.
- The approved Dula battle screen is used only as a visual composition reference.
- Suroy owns all state, callbacks, widgets, court rendering, actions, objectives, tray behavior, and tests.

## Visual correction

The rejected M76.16 custom dashboard is removed. Endgame Suroy now uses:

- full-bleed court surface with no separate QA/story AppBar during combat;
- floating back control in the same battlefield composition style;
- compact top status HUD;
- transparent/floating bottom Battle Tray treatment;
- red action-orb language driven by real Suroy MOVE/ATTACK availability;
- court-centered Being action ring: MOVE / ATTACK / DETAILS;
- Suroy attack-choice ring for the selected Being's basic attack and contextual skills;
- compact floating objective control rather than a dashboard row;
- PASS at bottom-right;
- Kapre remains ALLIED AI / ANCHOR and receives no player commands.

## Runtime truth

No fake five-action counter exists. MOVE and ATTACK readiness come from `SuroyPveTurnState`. PASS resolves the existing GABA phase. Objectives use the existing Suroy objective runtime. Battle Tray contents use the Suroy tray snapshot.

## Scenario separation

Story endgame and Replay/Free Suroy remain separate scenarios and runtimes. M76.16.2 corrects Story/Endgame presentation only.

## Completion gate

M77 remains blocked until analyzer, focused tests, full tests, and visual QA confirm the Dula-look presentation is faithful while remaining Suroy-owned.
