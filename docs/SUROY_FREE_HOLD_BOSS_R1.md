# SUROY FREE HOLD + BOSS R1

Baseline: SUROY DEFEAT MYTHIC STYLE R1.5 (3,271 tests passed; visually approved).

The gated Free Suroy entry now opens three production replay encounters:
- Davao Hold the Ground -> Tiyanak.
- Biringan Hold the Ground -> Manananggal, including its existing split-body mechanics.
- Siquijor Hold the Ground -> Sirena.

This uses SuroyAdventureHexMapScreen: the current Story Court, five shared
player actions, exact-hex rules, animations, existing GABA turns, objective
pressure, difficulty modifiers and hold-to-boss transitions. There is no new
combat engine. The older six-scenario Replay system remains in source for
historical compatibility, but is no longer the Free Suroy destination.

Production runs select a typed freeBattle, never a qaPreset, QA launcher or
QA phase initializer. Fresh openings compose existing neutral authored runtime,
Siquijor return and siege factories; no completed wave or boss is pre-seeded.
The historical isEphemeralQa compatibility guard now also covers freeBattle:
all its existing storage guards protect transient Free owners. QA labels still
require an actual QA preset. Story movement/save/apply call counts stay intact.

Each encounter starts with the authored Aswang, Duwende, Tikbalang and Kapre
party and four tray coins. It does not edit or consume the player's Story tray.
Kapre remains allied AI, following the existing Story battle controls. Free
uses a party wipe defeat condition; the Story-only any-trio-loss rule is unchanged.
Free boss admission permits surviving parties with casualties, without healing or
reviving fallen Beings. Story/QA keep their existing full-party admission default.
Victory requires the selected boss and all remaining enemies/boss bodies cleared.
A simultaneous party wipe has priority over victory.

Boss introductions and post-boss Story travel/cinematics are omitted. Existing
boss attack patterns, split-body behavior and attacks remain shared. No Kapre
ambush, Tribute, Chapter 19 or ending is entered from Free battles.

Back/Exit pauses the live Court in place. The battlefield remains mounted;
Continue retains HP, positions, rounds, skills, enemies and spent actions.
Retry replaces the complete Court with a fresh encounter, using the same seed
and difficulty. Choose Encounter leaves the run and returns to selection.
The pause/results overlays block input, focus, accessibility actions, animation
ticking and automatic turn handoff. Finished battles cannot continue spending actions.

Persistence scope: active runs are in memory. Leaving the encounter or closing
the app ends the run. This milestone does not add app-restart resume, persistent
scores/rewards, player-selected loadouts, or records. It does not overwrite Story
owners to simulate a replay. The Book 1 completion/unlock gate remains enforced.

Validation: source/import checks, package hashes, legacy save/apply call counts,
and the 140-file Dula guard passed locally. Flutter, Dart and PowerShell are
unavailable here. Automated validation and visual acceptance are PENDING on
Windows. The installer runs analyzer, new shared-Court/seed/outcome/isolation
regressions, existing Story/QA checks, and the complete suite.

Visual acceptance:
1. Enter via unlocked Free Suroy and choose each map; confirm the same animated
   Story Court/HUD, four distinct party positions and five shared actions.
2. Play all waves into the corresponding boss on each map. Difficulty affects
   the existing battle systems; Story dialogues/travel never follow victory.
3. Pause after damage/movement, Continue and confirm the exact state remains.
   Retry after damage/defeat/victory; confirm a fresh hold, not a partial resume.
4. Defeat all party members. Confirm the Free defeat panel and Retry work.
   Win by defeating the boss and clearing remaining GABA; confirm results freeze.
5. Choose another map/difficulty. Exit/reopen normal Story; its reached state,
   tray, Chapter 20 completion and all Dula modes must be unchanged.
