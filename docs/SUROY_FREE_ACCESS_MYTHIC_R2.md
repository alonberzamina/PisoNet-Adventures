# SUROY FREE ACCESS + MYTHIC R2

Requires the installed Free Hold Boss R1 / R1.1 milestone.

## Access for visual acceptance

Run a debug build (`flutter run`) and open the Suroy hub. Select **FREE SUROY TEST**.
This opens the real Free Suroy encounter selector: Davao/Tiyanak, Biringan/Manananggal,
and Siquijor/Sirena. Choose difficulty and begin an encounter normally.

The test entry is inside the existing debug-only menu section. Its navigation
function also rejects non-debug builds. It does not load a campaign, repair a
checkpoint, change the unlock flags, or read/write a save repository. It opens
the same Free selector and production battle route as the normal entry.
The normal FREE SUROY button still requires both Book 1 completion and the
persisted Free Suroy unlock. Profile and release builds retain that rule.

## Design audit and changes

The app's established design is defined by `mythic_ui.dart` and
`pisonet_ui_architecture.dart`: Cinzel headings, brass and parchment colors,
Mythic backdrop, shared screen header, OrnateFrame, and PisonetOrnateButton.
The audit found older independent headers and rectangular cards on several
Suroy routes. These now use the shared app components.

| Surface | Result |
| --- | --- |
| Suroy hub, Books/Chapter 16 entry | Existing shared design retained; debug Free button uses shared button |
| Free encounter selector | Existing shared scaffold, backdrop, frames and controls retained |
| Free pause, victory and defeat; approved Story defeat | Existing Mythic overlays retained over the live Court |
| Continue Journey / recovery | Shared page, responsive scrolling frame, typography, colors and buttons |
| Book 1 completion / Free handoff | Shared page, frame and buttons; original completion gate retained |
| Encounter handoff | Shared page, frame and buttons; internal encounter identifier and implementation prose removed from display |
| Endgame QA launcher | Shared header/backdrop; existing ornate checkpoint entries retained |
| Regional Adventure Map | Shared header/backdrop; live endgame stays full-screen |
| Older endgame and final-battle pages | Shared page shell; final-battle action buttons standardized |
| Suroy tray editor | Shared shell, status and coin frames, colors and save button |
| Historical Replay menu/Court | Shared page shells and menu controls; explicit Court return still returns its session |
| Chapter 20 credits | Ornate frames, Cinzel headings and shared continue button; footer wraps on narrow screens |
| Cinematics and live combat | Existing Court art, framing, dialogue staging and Dula-style combat chrome retained |

The shared app components, asset files, encounter rules, Story save mechanics,
and all 140 protected Dula files are unchanged. The pixel-parity directory also
contains Dula, LAN and developer laboratories; these are outside Suroy page
restyling and remain untouched.

## Validation

New tests cover locked normal access versus debug access to the actual Free
selector, unchanged preference values, explicit debug guards, and journey /
encounter layouts at phone and tablet widths. The old regional-map source test
now checks the shared header while retaining its full-screen Story assertion.
The installer runs analyzer, focused tests and the full suite, and verifies all
140 protected Dula hashes before and after installation.

Flutter, Dart and PowerShell are not installed in the preparation environment.
Local source/delimiter/import checks, payload/source hash checks, Dula protection
and ZIP integrity can be checked here; Flutter analysis and tests must run on
the target computer. Visual acceptance is pending.

## Visual acceptance

1. In a debug build with unfinished Story, normal FREE SUROY remains locked;
   FREE SUROY TEST opens all three actual encounter choices.
2. Play each Hold the Ground encounter through its boss. Check pause/resume,
   retry, victory and party-wipe defeat.
3. Leave the test route and Continue Story. Confirm the same Story checkpoint.
4. Review updated pages on phone and desktop; check headings, scroll, controls,
   error/recovery messages and Chapter 20 credits. Confirm the approved defeat
   overlay remains visually unchanged.
5. A release build has no FREE SUROY TEST entry; normal unlock behavior remains.
