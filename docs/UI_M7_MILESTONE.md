# UI-M7 — Responsive Dula Setup Workflow

This structural milestone implements the approved player-versus-player Dula setup flow.

## Included

- Dula connection choice: Online or Local / Wi-Fi.
- Online match types: Ranked, Unranked and Direct Match.
- Local / Wi-Fi host and join paths.
- Responsive phone and tablet/landscape compositions.
- Battle Tray validation summary before readiness.
- Court policy shown directly in match preparation.
- Ranked and Unranked disable free Court selection.
- Direct and Local / Wi-Fi allow Court selection with mutual confirmation.
- Responsive Court selection structure for Siquijor, Davao and Biringan.
- UI contract tests for approved rules and target viewport classes.

## Protected

- Court presentation and gameplay are unchanged.
- How to Play presentation is unchanged.
- No graphics, audio or fonts are copied by this patch.
- Existing project assets are referenced in place.

## Validation

Run `flutter analyze` and the complete `flutter test` suite after applying the overlay.
