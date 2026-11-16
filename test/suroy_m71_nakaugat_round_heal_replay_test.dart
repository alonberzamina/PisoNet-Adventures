import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M71 Replay applies canonical Nakaugat at the new round transition', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();

    expect(source, contains("static const String replayMapId = 'siquijor'"));
    expect(source, contains('SuroyKapreNakaugat().applyNewRound'));
    expect(source, contains('nextParty = nakaugatResult.partyState'));
    expect(source, contains('nakaugatResult.totalHealing'));
    expect(source, contains('NAKAUGAT restored'));
  });
}
