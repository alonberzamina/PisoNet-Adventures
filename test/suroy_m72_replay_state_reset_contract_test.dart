import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M72 fresh Court state resets temporary Replay skill state', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('this.skillState = const SuroyReplaySkillState()'),
    );
    expect(source, contains('SuroyReplayCourtState begin('));
    expect(source.contains('saveCampaign('), isFalse);
  });
}
