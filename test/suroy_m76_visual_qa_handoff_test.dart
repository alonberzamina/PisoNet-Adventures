import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76 handoff blocks M77 until literal Dula-look Suroy visual QA', () {
    final handoff = File(
      'docs/AI_HANDOFF_SUROY_BOOK1_ENDGAME.md',
    ).readAsStringSync();

    expect(
      handoff,
      contains('CURRENT CORRECTION: M76.16.2 — Literal Dula-Look Suroy Presentation Fork — IMPLEMENTED, VALIDATE.'),
    );
    expect(
      handoff,
      contains(
        'M77 remains blocked until M76.16.2 analyzer, focused/full tests, and visual QA are green.',
      ),
    );
    expect(handoff, contains('M76.16 passed automated tests but its custom dashboard presentation was visually rejected.'));
    expect(handoff, contains('compact top HUD, floating bottom tray/action orbs, full-bleed court, and Being action ring MOVE / ATTACK / DETAILS'));
    expect(handoff, contains('VISUAL QA NOW'));
    expect(
      handoff,
      contains(
        'Only after M76.16.2 literal Dula-look Suroy presentation validation and visual QA are acceptable should M77 be implemented.',
      ),
    );
    expect(
      handoff,
      contains('Do not create or restore a shared Dula/Suroy engine'),
    );
    expect(
      handoff,
      contains('Dula is frozen during Suroy milestones'),
    );
  });
}
