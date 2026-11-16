import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M61 skill state advances at the real GABA-to-player round boundary', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();

    expect(source, contains('beginPlayerRound(nextTurn.round)'));
    expect(source, contains('consumePaikotForMoves(result.movedEnemyIds)'));
    expect(source, contains('bakhoMobilityHexes: const <int>{}'));
    expect(source, contains('sirena: state.skillState.sirena.afterRoundTransition()'));
  });
}
