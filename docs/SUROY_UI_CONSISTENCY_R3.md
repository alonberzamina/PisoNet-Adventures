# SUROY UI CONSISTENCY R3

Install over the passed SUROY FREE ACCESS MYTHIC R2 milestone.

## Design reference

The approved Story defeat panel is the reference for Suroy modal layouts.
The existing app Mythic theme and shared Pisonet components remain the reference
for page headers, backgrounds, buttons, and framed content.

R2 reused the app components on pages but still left Free Suroy with a separate
pause/result layout, and retained independent styles on several narrative and
legacy controls. R3 removes those remaining sources of visual drift.

## Changes

- `SuroyBattlePanel` contains the approved Story panel's exact structure:
  440 maximum width, 24 outer inset, 24/22 inner padding, Cinzel heading,
  and the same text/action spacing. Story defeat and Free pause/victory/defeat
  all call it. Story labels, actions, error display and callbacks remain intact.
- Free panel actions now carry the same play/retry/back icon treatment. The
  existing paused Court and non-dismissible scrim remain beneath each panel.
- 54 standard Suroy controls share primary/secondary styling and ordinary or
  compact metrics. Button classes, identifiers, callbacks and enabled conditions
  are retained, including historical cinematic test hooks.
- Styles inherit the application's normal/high-contrast button palette and
  focus/disabled states. Compact metrics fit the live Court controls.
- 26 dialogue, status and footer rectangles share the Mythic gradient, brass
  border and corner treatment. Character speaker accents remain meaningful;
  circular Court effects, pulses, artwork, character animations and timings are
  not restyled as panels.
- The Kaptan coin tutorial and arrival/status cards use OrnateFrame.
- Narrative headings and body/caption colors use the established app typography
  and palette. The older Replay menu uses the same frame and typography too.
- Chapter 16 loading/recovery uses the common page/panel design.
- The two Suroy tray/activation confirmation dialogs use the same shared panel
  and ornate actions. Shared Dula dialogs are unchanged.

## Coverage

| Surface | Shared design |
| --- | --- |
| Suroy hub, Books/Chapter 16 entry | R2 app header/backdrop/frames retained |
| Free encounter menu and Continue Journey | R2 shared page design retained |
| Story defeat; Free pause/victory/defeat | One shared approved panel layout |
| Tray editor and confirmations | Ornate frames, shared dialog and actions |
| Endgame QA and legacy endgame/replay pages | Shared page shell and control styles |
| Boss introductions and defeat scenes | Shared lettering, frames and button styles |
| Balete discovery and refusal/farewell dialogue | Shared narrative UI treatment |
| Kaptan tutorial, arrival, climax and victory panels | Shared cards/control/frame styling |
| Chapter 20 credits/completion | R2 ornate credits and completion page retained |
| Live Court and cinematic art | Existing app combat presentation and staging retained |

Dula and its LAN/developer surfaces within the pixel-parity directory remain
outside the Suroy UI changes. No assets, gameplay rules, unlock flags, battle
outcomes, save repositories or progression logic are changed. The debug
FREE SUROY TEST entry remains available without completing Story.

## Validation

Preparation checks verify changed Dart delimiter structure and local imports,
historical literal source expectations, all 140 protected Dula hashes, payload
hashes and ZIP integrity. A keyed-control comparison also verifies unchanged
callbacks for 66 existing controls in the changed UI files.

New Flutter regressions cover shared Story/Free panel wiring, portrait and
landscape overlays at 1.6 text scale with long messages, scrolling, enabled and
disabled actions, and normal/high-contrast palette inheritance. The existing
tray source contract now checks the ornate button label rather than its old
Text child syntax. No historical source test is removed.

Flutter, Dart and PowerShell are unavailable in the preparation environment.
The installer runs pub get, analyzer, focused UI/gameplay regressions and the
full Flutter suite on the target machine. Automated and visual acceptance
remain pending until those checks are run.

## Visual acceptance

1. Use Suroy > FREE SUROY TEST in a debug build. Pause a battle and compare its
   panel's frame, title, text, spacing and icons with the approved Story defeat.
2. Check Free victory and party-wipe defeat, Continue, Retry and Choose Encounter.
3. Check Story defeat/retry and confirm it retains its approved presentation.
4. Review all three boss sequences, discovery/dialogue, Kaptan tutorial and
   victory, credits, menus, tray and confirmations on phone and desktop.
5. Test larger text/high contrast and confirm dialogs can scroll when needed.
6. Return to Story and confirm the original checkpoint; verify Dula protection.
