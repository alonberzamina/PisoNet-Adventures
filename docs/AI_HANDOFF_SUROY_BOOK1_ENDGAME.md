# AI Handoff — Suroy Book 1 Endgame

## Current milestone — Chapter 16–20 Continuous Story R1

Implemented; target automated validation and continuous-play visual acceptance pending.
The playable Story begins at Chapter 16. Chapters 1–15 are deferred by the user.
BOOKS → BOOK 1 → CONTINUE resumes the reached canonical chapter directly.
START CHAPTER 16 is a separate explicit action: it archives the replaced Story
owners, saves the authored opening party/tray/exploration/campaign, and enters the
production Court. RESTORE PREVIOUS STORY restores those exact archived owners.
An empty Story slot presents the same start action without writing until selected.
Canonical Chapter 16–19 savepoints route through the existing Story maps, not the
older prototype Tribute-checkpoint recovery screen. Chapter 20 and the epilogue
retain their existing completion routes. Corrupt/missing combat snapshots still
fail closed in the existing Court loader.

Incoming baseline: CH19–CH20 Stabilization R1 accepted visually by the user;
3,249 tests passed, 140 Dula hashes matched, and analysis reported zero errors /
zero warnings with 161 informational findings under --no-fatal-infos. All R1
combat and ending fixes are retained. Historical notes below remain historical.


## Current implementation — 16 October 2026

**SUROY CH19–CH20 Stabilization R1: implemented; Windows validation and visual acceptance pending.**

The source includes Chapter 19 Tribute, Kaptan/Bakunawa combat, four victory panels,
Court victory dialogue, eight farewell lines, and Chapter 20's five illustrated credits.
Stabilization R1 adds repeatable safe rear reinforcements, consistent rain-sequence
interruption for ordinary Kidlat targets, and idempotent ending-completion recovery.
Historical K-series fields and notes below are retained for regression compatibility;
they do not describe the latest implemented feature boundary.

Incoming evidence: 3,240 tests passed on the user's Windows target; 140 Dula hashes
match the supplied baseline. The previous analyzer exit code was 1 without diagnostic
output. R1 analyzer, focused/full tests, and visual QA must be run before COMPLETE.
Next: validate this patch, then resolve any remaining analyzer or visual findings.


## 2026-09-24 ACTIVE OVERRIDE — READ BEFORE OLDER NOTES

Validated incoming baseline: **M77.36K.10.69 R3, +3200 tests passed**.

Historical implemented marker retained for roadmap compatibility:
**M77.36K.10.64**.

M77.36K.10.63.2 registers the approved climax roadmap without implementing
future gameplay. Before changing Trio Last Stand, Coin Shine, fog clear,
Bakunawa, the Gold Kaptan Coin, Tribute, or Kaptan, read both:

- `docs/SUROY_BOOK1_CLIMAX_K10_64_TO_73_PLAN.md`
- `lib/features/suroy/domain/suroy_book1_climax_milestone_contract.dart`

Current implementation milestone: **M77.36K.10.70 — Revealed Court Dialogue
and Boy Refusal**.
Validate it before proceeding.

K.10.64 makes every response contain two separately spawned and persisted
pressure beats. Pass cannot increment the response while its GABA group lives.
Exactly one Nanai hint belongs to each of the three response boundaries.
Enemy HP, the ordinary GABA turn queue, movement, attacks, cooldowns and damage
remain unchanged. The completed encounter stays on the live Court until
K.10.68 enters Nanai's reveal; the trio-mounted Coin Shine handoff is retired.

K.10.65 V1 was explicitly approved. It registers one transparent aged-gold
coin source for a 420 logical-pixel cinematic close-up and a readable 64
logical-pixel Battle Tray rendition. Its bold relief uses the sun, layered
storm clouds and one central lightning channel. It contains no portrait or
writing, and it remains completely unmounted.

K.10.66 registers one transparent normal Bakunawa master with no baked-in
corruption. Its dormant Court wrapper applies the same purple/red animated
GABA aura language used by ordinary Court GABA Beings and maps all seven
existing dedicated Bakunawa visual phases. It stages on the physical right,
faces the trio and remains completely unmounted.

K.10.67 registers the approved faceless Kaptan V2 as one transparent master.
Seven dormant code-owned states cover Tribute arrival, idle, movement, Holy
Rain attack, hit, departure/defeat and victory without mounting the artwork.

K.10.68 replaces live trio-mounted Coin Shine with Nanai's Court-bound spell
and a left-to-right Alitaptap sweep over all 30 Siquijor hexes. K.10.68.1
removes the substitute 42-dot effect and isolates the established tutorial
Alitaptap painter in Suroy with its original orbit, colors, wings, halos and
semantics; Dula remains frozen and is not imported. Seven
presentation-only GABA Beings and the dedicated shrouded GABA Bakunawa appear
on the physical right near the end of the sweep. Both armed and completed
K.10.63 saves project into this one-shot without replaying coins on the trio.
No combat enemy, damage, action, round, cooldown or boss-pattern owner is
created.

K.10.68.2 clears the entire fog canvas behind the left-to-right Alitaptap
front instead of cutting reveal holes only inside Court polygons. This removes
the dark lower-row zigzag and between-hex residue while the same 30 authored
hexes remain the durable discovery state.

K.10.69 begins only after that reveal is durably complete. It presents exactly
four resumable full-screen panels: the faceless Boy searches the old Balete,
finds one tied pouch, reveals the approved Gold Kaptan Coin, and receives the
trio's sincere attention. Completion returns to the unchanged revealed Court.
All four beats use dedicated 1672-by-941 cinematic PNG artwork; do not replace
them with Court actor compositing, filtered sprites, or code-painted props.
Their dedicated asset directory is explicitly registered in `pubspec.yaml` so
Story, canonical QA, and older widget regressions resolve the same bundle.
The Coin remains ungranted and Tribute remains unreachable.

K.10.70 returns to that fully revealed live Court for nine resumable dialogue
lines. Nanai identifies the overwhelming army, explains that Tribute can call
Kaptan, and warns that the offered Coin cannot return. The Boy refuses.
Aswang, Tikbalang, and Duwende answer sincerely from their actual Court hexes
without overriding his choice. Completion preserves the unresolved choice and
does not grant the Coin, mount a tray tutorial, begin Tribute, summon Kaptan,
or hand off a hostile turn. The next milestone is **M77.36K.10.71 — Gold Coin
Battle Tray and Alitaptap Tribute Tutorial**.

The older broad M79–M81 route and `Aswang -> Tikbalang -> Duwende` Tribute
order are superseded. The approved route preserves the tense three-response
Last Stand, adds exactly three Nanai hints, replaces trio-mounted Coin Shine
with Nanai's Alitaptap reveal, uses four ordered Balete discovery panels,
scripts the Boy's refusal, and returns control so the player uses the Gold
Kaptan Coin from the Suroy Battle Tray through the established Alitaptap
Tribute tutorial language.

The roadmap contract is not permission to implement later milestones early.
Each milestone must preserve save/resume, canonical QA isolation, frozen Dula,
dedicated Kaptan/Bakunawa architecture, and its explicit deferred boundary.

Validated baseline before M76: +2418 all tests passed.

M73, M74, and M75 are complete and green.

M76 implementation is present. Audit/validate it before proceeding.

M76.15 Suroy/Dula isolation correction is green: +2468 all tests passed.

CURRENT CORRECTION: M76.16.2 — Literal Dula-Look Suroy Presentation Fork — IMPLEMENTED, VALIDATE.

IMMEDIATE NEXT MILESTONE: M76.16.2 — literal-presentation visual QA and validation

The temporary Davao live debug panel is retired. Story and all Endgame QA presets now use the same Suroy-owned HUD bound to Suroy runtime state.

M77 remains blocked until M76.16.2 analyzer, focused/full tests, and visual QA are green.

M76 reuses existing architecture:
- Story objective registry;
- Hold Ground objective;
- pressure-wave catalog;
- Book 1 Biringan fog/access registry;
- Story Panel Sequence presentation;
- M73/M74 dual progression and Story failure contracts.

M76 authored:
- chapter_19 / book1_endgame_biringan_hold;
- Kapre anchor 16;
- Aswang 15, Tikbalang 17, Duwende 19;
- healing footprint {13,14,15,16,17,19,20};
- hidden GABA Manananggal on hex 28;
- two internal entry edges {0,1,2} and {27,28,29};
- three Hold Ground pressure waves;
- boss fog reveal OR Wave 3/3 progression;
- anonymous Coin-flip transition cue toward Siquijor.

Do not create or restore a shared Dula/Suroy engine. Suroy remains independently owned.
Dula is frozen during Suroy milestones; normal Suroy work verifies Dula hashes but does not rerun Dula gameplay tests.


M76.16 VISUAL REJECTION AND CORRECTION:
- M76.16 passed automated tests but its custom dashboard presentation was visually rejected.
- M76.16.2 replaces that dashboard with a Suroy-owned literal visual fork of the approved Dula battle presentation language.
- Dula code remains frozen and is never imported by Suroy.
- Copy visual composition only: compact top HUD, floating bottom tray/action orbs, full-bleed court, and Being action ring MOVE / ATTACK / DETAILS.
- Story and Replay remain separate Suroy scenarios/runtimes.

VISUAL QA NOW:
After M76 analyzer/focused/full tests are green, ask the user to visually test:
1. Davao opening and center formation.
2. Kapre healing footprint visibility/behavior.
3. Davao fog and Tiyanak offensive reveal route.
4. Davao Wave 3/3 defensive route.
5. anonymous Coin-flip cue.
6. Davao -> Biringan arrival.
7. Biringan center formation and fog.
8. hidden Manananggal reveal path.
9. Biringan Wave 3/3 defensive route.
10. Story failure if Kapre or canonical trio is defeated before climax.

Only after M76.16.2 literal Dula-look Suroy presentation validation and visual QA are acceptable should M77 be implemented.

For M77:
- audit current Story/court routing first;
- preserve encounter HP/status/resources;
- reuse existing Suroy persistence and Suroy-owned exact-hex Siquijor infrastructure;
- no map choice, XP/KARMA, or Dula changes.

See docs/SUROY_BOOK1_ENDGAME_MILESTONE_PLAN.md for M73-M86.


M76.2 chapter-only Continue Journey UI:
- player-facing Continue Journey no longer shows court/map/location names;
- chapter label remains visible;
- story-node title remains visible;
- action button is CONTINUE, not OPEN <COURT>;
- route.destinationId remains internal and unchanged;
- unavailable-route error copy refers only to the chapter.

Locked UI rule:
Book 1 Story UI shows chapters and story titles, never court/map names.

VISUAL QA remains required before M77. The current normal save may remain on
an earlier chapter; use a debug-only campaign-state seeder in a later QA
milestone if the authored endgame node is not naturally reachable yet.


M76.3 exact-hex correction — architecture superseded by M76.15:
- the approved 3x10 geometry remains the reference;
- Suroy must not import Dula Court/HUD/rendering code;
- the former shared/Dula foundation implementation is rejected;
- M76.15 copies the required geometry/presentation behavior into Suroy-owned
  code and removes the shared presentation adapters;
- Dula implementation files remain untouched and frozen.


Corrected center formation:
- Kapre global hex 15 (visible hex 16);
- Aswang 14;
- Tikbalang 20;
- Duwende 17;
- Kapre healing footprint {13,14,15,17,18,20,22}.

Corrected literal court edges:
- first edge {0,2,4};
- opposite edge {25,27,29}.

VISUAL QA remains required before M77.


Planned cleanup milestone registered:

M87 - Suroy Legacy Graphics & Dead-Code Cleanup

This is intentionally deferred until after M86 and after endgame/replay visual
QA. It must start with a usage audit and classify candidate code/assets as
production-reachable, debug/recovery-only, duplicated, or unreachable.

Do not delete legacy Suroy graphics/code during normal gameplay milestones.
Use `docs/SUROY_LEGACY_CLEANUP_PLAN.md` as the cleanup contract.

Key rule: cleanup is evidence-based. A newer implementation does not by itself
prove an older path is safe to delete.
