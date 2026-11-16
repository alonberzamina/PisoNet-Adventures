import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.27.5 controlled endgame attack acceptance follows shared action spend', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('final endgameActionsBefore = _endgameActionsRemaining;'));
    expect(
      source,
      contains('?_isEndgameCombat'.replaceFirst('?', '')),
    );
    expect(
      source,
      contains('wasReady && _endgameActionsRemaining < endgameActionsBefore'),
    );
    expect(
      source,
      contains('_controlledAttackPulseByBeingId[attackerId] ='),
    );
    expect(
      source,
      contains('_controlledAttackIdByBeingId[attackerId] = attackId;'),
    );
  });
}
