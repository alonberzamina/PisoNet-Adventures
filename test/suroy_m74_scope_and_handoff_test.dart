import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M74 remains authored integration and records advancing handoff', () {
    final profile = File(
      'lib/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart',
    ).readAsStringSync();
    final handoff = File(
      'docs/AI_HANDOFF_SUROY_BOOK1_ENDGAME.md',
    ).readAsStringSync();

    expect(profile.contains('saveCampaign('), isFalse);
    expect(profile.contains('DulaMatchController'), isFalse);
    expect(profile.contains('karmaBalance'), isFalse);

    expect(handoff, contains('M74'));
    expect(handoff, contains('complete and green'));
    expect(
      handoff,
      contains('Do not create or restore a shared Dula/Suroy engine'),
    );
    expect(handoff, contains('Suroy remains independently owned'));
    expect(RegExp(r'IMMEDIATE NEXT MILESTONE: M\d+(?:\.\d+)?').hasMatch(handoff), isTrue);
  });
}
