# Chapter 16–20 Continuous Story R1

Status: implemented; target automated and continuous-play acceptance pending.
Baseline: accepted CH19–CH20 Stabilization R1, 3,249 tests; 140 Dula hashes;
zero analyzer errors/warnings with 161 informational findings.

## Player flow

BOOKS → BOOK 1 → CONTINUE resumes the active Story save.
BOOKS → START CHAPTER 16 → START CHAPTER 16 starts the authored opening.
The intervening start page explains that starting again keeps the current save.
If there is no campaign, Book 1 Continue opens that start page without writing.
RESTORE PREVIOUS STORY restores the most recently archived Story and closes to
Books; press Continue to enter it. Restoring also archives the run it replaces.

The existing Chapter 16 prelude leads to its Davao and Biringan encounters and
return. Chapter 17's siege and Sirena/ambush lead to Chapter 18's last stand,
reveal, Coin discovery and refusal; Chapter 19's Tribute and Kaptan battle lead
to the accepted victory/farewell and Chapter 20 credits. Chapter 20 retains its
Free Suroy unlock. Earlier chapters are not invented, simulated, or marked complete.

## Changes

- Production opening factory provides the exact authored Court formation and a
  tray with Aswang, Tikbalang and Duwende (Story Kapre Coin correction R1).
  Kapre remains an authored party ally. No Gold Kaptan Coin or rewards
  are granted ahead of their existing discovery/Tribute flow.
- New Story uses the existing campaign, party, tray, exploration and encounter
  owners. It archives replaced raw Story values and removes stale phase data.
- A start/restore undo journal recovers interrupted multi-owner writes before
  Continue reads any owner. A fully committed replacement is retained; a partial
  replacement is rolled back. Archives are retained; Dula and unrelated values
  are excluded from this transaction.
- Canonical Chapter 16–19 savepoints use the existing live Story map route.
  The Court loader remains responsible for runtime identity and corruption checks.
- Chapter 16 production load no longer calls the QA setup helper. Reached party
  HP and the saved scene cursor remain authoritative on resume.
- The Suroy journey panel now reads its saved chapter/title, displays BOOK 1
  instead of an exposed map name, and removes the fabricated 42% completion.
  Its composition and artwork are retained. The explicit start action is on Books.
- Existing QA behavior, cinematic scripts, battle balance, R1 fixes, and Home
  composition are unchanged.

## Acceptance

1. Start from Books without a QA menu and reach the authored Chapter 16 opening.
2. Quit at a dialogue line; Continue returns to that line without resetting HP.
3. Complete Chapter 16's scenes, Davao and Biringan encounters and return naturally.
4. Continue across Chapters 17–19 and complete Tribute using the found Coin.
5. Finish the accepted Kaptan battle, farewell, and credits; Free Suroy unlocks.
6. Quit/reopen during each region and critical phase; no prototype recovery UI,
   missing Court, duplicate handoff, repeated grants, or reset encounters.
7. Start another Chapter 16 run, restore the previous Story, and verify its exact
   reached chapter, party HP, tray and runtime. Start/restore must not alter Dula.
8. Missing/corrupt runtime remains a recovery condition, never silently replaced.

## Validation

New tests cover opening data, complete save archive/restore, interrupted starts,
committed-write recovery, all canonical Continue routes, invalid-checkpoint
rejection, explicit empty-slot start, a real production opening/resume widget,
and read-only start-page entry. Existing Chapter 16 handoff and endgame/ending
regressions remain required. The installer restores dependencies, runs analysis
with --no-fatal-infos, focused affected tests, then full tests after focused success.

No Flutter/Dart or PowerShell execution was available in the packaging environment.
Do not mark COMPLETE until the target checks and natural Chapter 16–20 playthrough
pass. Keep backups outside the project so the analyzer cannot scan partial copies.
