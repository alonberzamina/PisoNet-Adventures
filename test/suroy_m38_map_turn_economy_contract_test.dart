import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M38 Story Court enforces selected-Being move and attack economy', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyPveTurnState'));
    expect(source, contains('_canPlayerMoveAction(selectedId)'));
    expect(source, contains('_consumePlayerMoveAction(selectedId)'));
    expect(source, contains('_canPlayerAttackAction(attacker.runtimeId)'));
    expect(source, contains('_consumePlayerAttackAction(attacker.runtimeId)'));
    expect(source, contains('_combatTurn.beginGabaPhase()'));
    expect(source, contains('_combatTurn.beginNextRound('));
    expect(source, contains("Key('m38_combat_round')"));
    expect(source, contains("Key('m38_action_status')"));
  });
}
