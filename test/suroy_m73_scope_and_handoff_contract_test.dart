import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M73 remains integration glue and embeds the continuation handoff', () {
    final source = File(
      'lib/features/suroy/objectives/domain/'
      'suroy_book1_endgame_siege_contract.dart',
    ).readAsStringSync();
    final handoff = File(
      'docs/AI_HANDOFF_SUROY_BOOK1_ENDGAME.md',
    ).readAsStringSync();

    expect(source.contains('class SuroyBook1EndgameSiegeEngine'), isFalse);
    expect(source.contains('saveCampaign('), isFalse);
    expect(source.contains('karmaBalance'), isFalse);
    expect(source.contains('DulaMatchController'), isFalse);

    expect(handoff, contains('Suroy Book 1 Endgame'));
    expect(handoff, contains('M73'));
    expect(handoff, contains('complete and green'));
    expect(
      handoff,
      contains('Do not create or restore a shared Dula/Suroy engine'),
    );
    expect(handoff, contains('Suroy remains independently owned'));
    expect(
      RegExp(r'Validated baseline(?: before M\d+)?: \+\d+ all tests passed')
          .hasMatch(handoff),
      isTrue,
    );
    expect(RegExp(r'IMMEDIATE NEXT MILESTONE: M\d+(?:\.\d+)?').hasMatch(handoff), isTrue);
  });
}
