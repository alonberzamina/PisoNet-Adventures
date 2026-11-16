import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M63 Nanai feedback does not decide or alter GABA tactics', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_nanai_feedback.dart',
    ).readAsStringSync();

    expect(source.contains('SuroyGabaTacticalDirectives('), isFalse);
    expect(source.contains('preferredTargetByEnemy:'), isFalse);
    expect(source.contains('moveGoalHexByEnemy:'), isFalse);
    expect(source.contains('SuroyPveEnemyTurnEngine'), isFalse);
  });
}
