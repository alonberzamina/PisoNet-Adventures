# SUROY STORY DEFEAT + RETRY R1

Scope: normal Suroy Story Chapters 16–18 trio combat. Chapter 19 Kaptan keeps
its existing battle defeat/retry flow; Chapter 20 remains an ending.

- Any one of Aswang, Duwende, or Tikbalang at zero HP or defeated status ends
  the encounter. Remaining allies cannot continue or advance its objective.
- Kapre alone does not trigger this rule. Scripted Kapre defeat and intentional
  Tribute removal remain exempt. Free Suroy, ephemeral QA, and Dula retain their rules.
- Defeat shows the fallen companion, Retry Encounter, and Back to Menu.
- Retry restores the first healthy durable state captured for the current
  canonical encounter phase and playthrough. It restores party HP/positions,
  enemies, objectives/waves, rounds/action budgets, skills, exploration, tray,
  story flags and consumed one-shots together. Entry HP may already be damaged;
  Retry does not grant a full heal.
- Existing healthy saves get a checkpoint when first opened after installation.
  A legacy Davao opening with no saved runtime first persists its reconstructed
  opening. A save already defeated before this patch has no healthy retry
  checkpoint: Retry reports that limitation instead of inventing progress.
- Retry checkpoints are immutable and survive app restarts. They are separate
  from the existing New Story archive. Restore uses the existing undo journal;
  interrupted multi-owner writes recover on the next Story entry.
- Trio Last Stand combat losses no longer use its historical authored-overwhelm
  shortcut. A loss persists without advancing a pressure beat or entering reveal.
- Includes SUROY STORY KAPRE COIN R1. Fresh and existing Story tray presentations
  hide Kapre, while authored Kapre membership and legacy save signatures remain intact.

Validation: Flutter/Dart/PowerShell are unavailable in the packaging environment.
The installer runs dependency restore, analyzer (infos allowed), focused tests,
full tests, and the 140-file Dula guard on the Windows project. Automated and
visual acceptance remain pending until those checks are run successfully.

Visual acceptance:
1. Lose Aswang alone, Duwende alone, and Tikbalang alone in normal Story.
   Each must show Defeat while other allies are alive and prevent further input.
2. Close/reopen a failed encounter; it must remain failed. Retry must restore
   the checkpoint's HP, enemies, objective, and round without returning to Ch16.
3. Repeat during a boss encounter and Chapter 18 Last Stand. A lethal hostile
   turn must not award a hold step, pressure beat, boss transition, or reveal.
4. Confirm scripted Kapre defeat and Tribute proceed; Chapter 19 Kaptan Retry
   still works. Check Story has no Kapre tray coin, and Free Suroy is unchanged.
