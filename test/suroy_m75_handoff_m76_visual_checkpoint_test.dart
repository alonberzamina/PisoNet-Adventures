import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M75 handoff remains valid after later endgame milestones advance', () {
    final handoff = File(
      'docs/AI_HANDOFF_SUROY_BOOK1_ENDGAME.md',
    ).readAsStringSync();

    expect(handoff, contains('M75'));
    expect(handoff, contains('complete and green'));
    expect(
      handoff,
      contains('Do not create or restore a shared Dula/Suroy engine'),
    );
    expect(handoff, contains('Suroy remains independently owned'));
    expect(RegExp(r'IMMEDIATE NEXT MILESTONE: M\d+(?:\.\d+)?').hasMatch(handoff), isTrue);
    expect(handoff, contains('VISUAL QA'));
  });
}
