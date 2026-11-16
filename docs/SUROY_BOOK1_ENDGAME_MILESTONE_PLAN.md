# PISONET Adventures — Book 1 Endgame Siege Milestone Plan

## Canonical implementation rule

This project already has the necessary Suroy foundations. Do not create a
parallel encounter engine. Audit and reuse the existing Story objective,
Hold Ground, fog/discovery, pressure-wave, live PvE spawn, exact-hex court,
party persistence, combat/turn, Being skill/status, GABA AI/modifier,
Story Panel/Battle Cut-In, court routing, Tribute, KAPTAN, and GABA Bakunawa
systems.

Validated baseline before this project: **+2396 all tests passed**.

## Locked Story design

The Book 1 endgame is one continuous Hold Ground siege:

1. **Davao**
   - Kapre is near center.
   - Boy begins with Aswang, Tikbalang, and Duwende already manifested.
   - Kapre hex + adjacent hexes form the defensive healing-affinity footprint.
   - GABA pressure enters from authored court side(s).
   - Hidden GABA boss: **Tiyanak**.
   - Offensive progression: uncover the fog covering the boss.
   - Defensive progression: survive **Wave 3/3**.
   - Either trigger advances the court climax once.
   - Coin-flip visual cutscene transitions to Biringan.

2. **Biringan**
   - Same continuous Hold Ground siege and persistent encounter state.
   - Hidden GABA boss: **Manananggal**.
   - Offensive boss-fog reveal OR defensive Wave 3/3 progression.
   - Pressure may come from both court ends.
   - Coin-flip visual cutscene transitions to Siquijor.

3. **Siquijor**
   - Same Hold Ground siege.
   - Hidden GABA boss: **Sirena**.
   - Offensive boss-fog reveal OR defensive Wave 3/3 progression.
   - Strongest two-sided pressure.
   - Story mode then enters the authored GABA Bakunawa overwhelm.

### Story failure boundary

Before the authored Bakunawa sequence:
- Kapre defeated = failure.
- Aswang defeated = failure.
- Tikbalang defeated = failure.
- Duwende defeated = failure.

During the authored Bakunawa overwhelm and Tribute:
- scripted Kapre/trio overwhelm is Story progression, not normal combat loss.
- Gold Coin Tribute is not ordinary Being defeat.
- Existing Tribute/KAPTAN lore remains authoritative.

### Story-only climax

After Siquijor:
- GABA Bakunawa overwhelms Kapre and the boy's three Beings with the authored
  powerful water burst.
- Gold Coin sequence.
- Tribute order: Aswang -> Tikbalang -> Duwende.
- KAPTAN manifests.
- Hand off to the existing KAPTAN / GABA Bakunawa climax runtime.
- Do not rebuild that climax in parallel.

## Replay design — after Story version is stable

Replay reuses only:
**Davao -> Biringan -> Siquijor Hold Ground siege.**

Replay does **not** include:
- Bakunawa authored overwhelm,
- Gold Coin Tribute,
- KAPTAN summoning,
- canonical Story mutation.

Replay uses the player's Suroy Battle Tray and may include additional Being
Coins. Defeated Beings remain unavailable for that Replay run, while usable
reserve Being Coins can continue the run. Losses persist across all three
courts. Replay failure depends on Kapre and remaining manifested/reserve Battle
Tray resources, not the canonical Story trio rule.

Harder replay modes should emphasize composition, entry-side pressure, fog
placement, modifiers, AI priorities, reinforcement order, and terrain rather
than simple HP inflation. Seeded replay should preserve Retry Same Run / New
Seed behavior.

## Planned milestones

> **Active climax decomposition after M77.36K.10.63.1 R1:** the broad M79–M81
> entries below are superseded by the approved K.10.64–K.10.73 sequence in
> `docs/SUROY_BOOK1_CLIMAX_K10_64_TO_73_PLAN.md`. Future implementation chats
> must also audit
> `lib/features/suroy/domain/suroy_book1_climax_milestone_contract.dart`.
> **M77.36K.10.64 is validated (+3174), M77.36K.10.65 R1 is validated
> (+3177), M77.36K.10.66 R2 is validated (+3182), and M77.36K.10.67 is
> validated (+3187), M77.36K.10.68 R1 is validated (+3193), and
> M77.36K.10.68.1 R2 is validated (+3195), and M77.36K.10.68.2 is validated
> (+3197), and M77.36K.10.69 R3 is validated (+3200). M77.36K.10.70
> revealed-Court refusal dialogue is implemented and pending validation.**
> After K.10.70 is green, the next implementation milestone is **M77.36K.10.71**.
> The historical
> `Aswang -> Tikbalang -> Duwende` Tribute order is not the approved route.

### M73 — Book 1 Endgame Siege Integration Contract
- Reuse existing SuroyObjectiveDefinition Hold Ground.
- Lock 3-wave dual progression contract.
- Lock Davao/Biringan/Siqiuijor order and Tiyanak/Manananggal/Sirena boss map.
- Lock Story failure boundary.
- Lock Kapre anchor + adjacency healing footprint contract.
- Add this repository-resident plan and AI handoff.
- Do not yet wire live Davao Story gameplay.

### M74 — Davao Endgame Opening — IMPLEMENTED, VALIDATE BEFORE MARKING GREEN
- Audit current Story routing, Davao exact-hex profile, fog, wave pressure,
  PvE spawn, party placement, and Story Panel Sequence APIs.
- Wire the existing systems; do not duplicate them.
- VN opening: Kapre in Davao forest.
- Boy enters with Aswang/Tikbalang/Duwende already manifested.
- Near-center authored formation.
- Kapre defensive healing affinity.
- Hidden GABA Tiyanak under fog.
- GABA side-entry pressure.
- Boss reveal OR Wave 3/3 -> one-shot Davao climax.
- Story failure rules active.
- Coin-flip cutscene prepares transition.

### M75 — Existing Court Transition Bridge: Davao -> Biringan — IMPLEMENTED, VALIDATE BEFORE MARKING GREEN
- Preserve encounter HP/status/resources as appropriate.
- No menu/map choice.
- Rebuild authored positions/fog/anchor for Biringan using existing routing.

### M76 — Biringan Authored Hold Ground — IMPLEMENTED, VALIDATE BEFORE MARKING GREEN
- Hidden GABA Manananggal.
- Same dual trigger and failure contract.
- Stronger split/two-sided pressure.
- Coin-flip transition cue.

### M77 — Existing Court Transition Bridge: Biringan -> Siquijor
- Same continuity guarantees.
- Prepare Siquijor authored positions, fog, Sirena, and pressure.

### M78 — Siquijor Authored Hold Ground
- Hidden GABA Sirena.
- Same dual trigger.
- Strongest Hold Ground pressure.
- Story completion proceeds to authored Bakunawa event.
- Replay version later stops after its Siquijor resolution.

### M79 — Existing Bakunawa Overwhelm Integration
- Reuse existing GABA Bakunawa final-battle architecture.
- Massive authored water burst.
- Pause normal failure semantics at the authored boundary.
- Kapre/trio overwhelm is Story progression.

### M80 — Existing Gold Coin / Tribute Integration
- Reuse existing Tribute infrastructure.
- Aswang -> Tikbalang -> Duwende.
- Not ordinary combat death or routine Coin consumption.

### M81 — Existing KAPTAN Climax Handoff
- Reuse current KAPTAN manifestation and final-battle runtime.
- Do not rebuild Holy Rain / anchors / exposed phase mechanics.

### M82 — Endgame Siege Replay Mode
- Non-canonical three-court Hold Ground replay only.
- Player Battle Tray.
- No Bakunawa authored overwhelm / Tribute / KAPTAN.

### M83 — Replay Battle Tray Attrition
- Additional Being Coins / reserve manifestations.
- Defeated Being unavailable for current run.
- Attrition persists between courts.
- Replay-specific failure rule derived from Battle Tray state.

### M84 — Hard Difficulty Variants
- Tactical difficulty, not primarily HP inflation.

### M85 — Seeded Endgame Replay
- Deterministic boss/fog/wave/side/modifier variation.
- Retry Same Run / New Seed.

### M86 — Endgame Results & Challenge Scoring
- Score offensive and defensive approaches without forcing one playstyle.
- XP/KARMA economy remains deferred.

## Non-negotiable boundaries

- No XP/KARMA economy in these milestones unless explicitly revived.
- No Dula, Dula-vs-AI, or Local/Wi-Fi Dula rule changes.
- Suroy Story ordinary objectives do not permanently sacrifice Beings or
  consume Coins.
- The Gold Coin / Tribute sequence is a unique authored Story exception and
  must reuse the established Tribute lore/runtime.
- Player-facing Story never calls court sides Maya/Diego; those are internal
  orientation terms only.
- Court/map choice remains hidden from Story players.


## M74 implementation note

M74 deliberately reused the existing Story objective registry, Hold Ground
objective definition, pressure catalog, fog/access profile, and Story Panel
Sequence types.

Added authored Davao data:
- chapter_19 / book1_endgame_davao_hold
- Kapre anchor hex 16
- Aswang 15, Tikbalang 17, Duwende 19
- healing-affinity footprint = anchor 16 + exact adjacent hexes
  {13, 14, 15, 17, 19, 20}
- hidden GABA Tiyanak boss hex 1
- primary entry edge {0,1,2}; secondary {27,28,29}
- 3 existing Hold Ground pressure waves
- offensive trigger helper = boss fog revealed
- defensive trigger helper = Wave 3/3
- VN opening and anonymous Coin-flip Story Panel sequences

M74 does not yet perform the actual Davao -> Biringan court migration.
That remains M75 after M74 validation.


## M75 implementation note

M75 adds only transition glue over existing Suroy campaign and party
persistence.

Implemented:
- Davao Story node -> Biringan Story node campaign bridge.
- Davao completion flag and completed-node preservation.
- Biringan internal court unlock for Story routing.
- Active Story trio relocation to Biringan near-center positions:
  Aswang 15, Tikbalang 17, Duwende 19.
- Runtime IDs, HP, max HP, combat stats, and defeated/active status are
  preserved because the existing SuroyPlayerBeing objects are copied rather
  than reconstructed.
- Party snapshot is saved to Biringan before campaign progression is committed.
- Davao party snapshot is cleared only after the campaign save.
- Existing Biringan fog/access registry receives the transition arrival center
  reveal {15,16,17,19}; the full M76 boss/wave profile is intentionally not
  authored here.
- Kapre destination anchor is 16.

M75 does not introduce a new encounter engine and does not yet author the
Biringan Manananggal Hold Ground battle. That remains M76.


## M76 implementation note

M76 reuses the existing Story objective registry, Hold Ground objective,
pressure catalog, exact-hex Biringan access/fog profile, and Story Panel
Sequence presentation.

Authored Biringan:
- chapter_19 / book1_endgame_biringan_hold
- Kapre anchor 16
- Aswang 15, Tikbalang 17, Duwende 19
- healing footprint {13,14,15,16,17,19,20}
- hidden GABA Manananggal boss hex 28
- opposite entry edges {0,1,2} and {27,28,29}
- three existing onHoldProgress pressure waves
- boss fog reveal OR Wave 3/3 progression
- Story failure on Kapre/canonical trio defeat before Bakunawa
- anonymous Coin-flip transition cue toward Siquijor

After M76 is green, perform the first major visual QA before M77.


## M76.2 chapter-only Continue Journey UI

Player-facing Story navigation must not reveal implementation maps/courts.
Continue Journey now shows only:
- chapter label,
- story title,
- completed Story-node count,
- CONTINUE.

Court/location labels and OPEN <COURT> wording are removed from this screen.
Internal SuroyChapterRoute.destinationId behavior is unchanged.


## M76.3 exact-hex visual correction — SUPERSEDED ARCHITECTURE

The visual correction correctly identified the approved 3-row x 10-column
layout, but its implementation incorrectly made Suroy consume Dula/shared court
code. That coupling is rejected. Dula is a frozen, already-working mode and must
not become a Suroy dependency.

The approved geometry remains the visual/coordinate reference only. Suroy owns
its own copied topology, renderer, Court catalog, HUD work, gameplay state and
tests. Dula owns its own equivalents.


## M76.15 — Suroy/Dula Isolation Cleanup — IMPLEMENTED, VALIDATE

Architecture contract:
- no Suroy import of `features/dula`;
- no shared Dula HUD/court/Being presentation adapter used by Suroy;
- Suroy owns its 3x10 topology and renderer;
- Suroy owns its exact-hex coordinate helpers and endgame Court catalog;
- approved Being presentation behavior is copied into Suroy-owned runtime files;
- the temporary Dula HUD/court parity QA branch is removed;
- QA renders the Suroy court directly;
- the current combat status strip is explicitly interim and Suroy-owned; the
  full Suroy HUD remains a separate milestone;
- Dula implementation files are not edited.

Rejected M76 parity tests that asserted cross-mode sharing are removed and
replaced by a hard Suroy mode-isolation contract.

Do not proceed to M77 until analyzer, focused Suroy tests, full tests and visual
QA validate this isolation correction and the real Suroy HUD/runtime milestone.


## M76.16 — Independent Suroy HUD — TECHNICALLY GREEN, VISUALLY REJECTED

Superseded for presentation by **M76.16.2 — Literal Dula-Look Suroy Presentation Fork**.
Dula remains frozen; Suroy copies visual composition into Suroy-owned code only.

## M76.16.2 — Literal Dula-Look Suroy Presentation Fork — IMPLEMENTED, VALIDATE

Purpose:
- replace the interim status strip + Davao-only live debug controls with one
  player-facing Suroy HUD;
- bind every displayed action/state directly to Suroy runtime state;
- use the same HUD in Story and all Endgame QA presets;
- keep Dula frozen and completely outside the Suroy HUD implementation.

HUD contract:
- Suroy party roster with HP and selected Being;
- Kapre is visibly ALLIED AI / ANCHOR during authored endgame combat and has no
  player MOVE/ATTACK controls;
- selected Being MOVE and ATTACK readiness comes from `SuroyPveTurnState`;
- no parallel five-action counter or Dula action-orb model;
- selected GABA target/HP is projected from `SuroyPveRuntimeState`;
- contextual canonical Suroy skills use the existing Suroy skill runtimes;
- objective status/action is projected from the existing Suroy objective state;
- PASS resolves the Suroy GABA phase, or advances an empty-GABA round through
  the same Suroy round-transition effects;
- the actual Suroy Battle Tray remains visible and Suroy-owned;
- persistence warnings are surfaced inside the Suroy HUD;
- the temporary `DAVAO LIVE` QA adapter is retired.

M77 stays blocked until analyzer, focused/full tests, and visual QA confirm this
HUD on Davao and Biringan Endgame QA presets.


## M87 - Suroy Legacy Graphics & Dead-Code Cleanup (PLANNED)

Run only after M86 and after Book 1 endgame/replay visual QA is complete.

Purpose:
- audit and remove unused Suroy graphics;
- audit and remove dead/duplicated code introduced or exposed by migration to
  the final Suroy-owned Court 15/16/17 3x10 exact-hex implementation;
- keep recovery/debug-only structures that are still intentionally reachable;
- never mix cleanup with new gameplay work.

Detailed contract:
`docs/SUROY_LEGACY_CLEANUP_PLAN.md`

M87 begins with an evidence-based usage inventory. No code or asset may be
deleted merely because a newer implementation exists.
