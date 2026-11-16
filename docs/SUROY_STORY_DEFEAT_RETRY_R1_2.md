# SUROY STORY DEFEAT RETRY R1.2

Repairs full-suite regressions reported after R1.1 (analysis and focused tests
passed; full suite reported 25 failures). Requires installed R1 or R1.1.

- Retry presentation helpers now sit outside the canonical save-orchestration
  source section. The save helper keeps identity validation before party writes,
  party-before-runtime order, and no navigation or presentation implementation.
- Save-call contracts explicitly include the guarded healthy legacy-load runtime
  initialization and the lethal-turn persistence path. A new regression checks
  the migration guards (normal Story, healthy trio, valid runtime identity,
  no unavailable strict restore) and keeps navigation outside the save section.
- Historical tests that expected continued play with a defeated Duwende now
  verify the defeat screen and unchanged persisted HP, positions and status.
- Movement and combat round-trip fixtures use a living trio, preserving their
  action, save-count, enemy, wave, skill and reopen assertions.
- Story HUD tests expect three tray coins with Kapre hidden. The legacy HUD
  composition test now checks the projected Story tray. The tray comment no
  longer mentions an unrelated mechanic forbidden by its boundary contract.
- The Pass guard still blocks defeat; its condition order retains the existing
  turn-phase presentation contract. No defeat rule or retry checkpoint changes.

Packaging checks: hashes and call-count assertions, commit ordering, source
boundaries, relative imports, ZIP integrity and 140 protected Dula hashes.
Flutter/Dart/PowerShell are unavailable here. The installer runs analyzer,
all affected regressions, focused Story checks and then the full suite on Windows.
Automated validation and visual acceptance remain pending.
