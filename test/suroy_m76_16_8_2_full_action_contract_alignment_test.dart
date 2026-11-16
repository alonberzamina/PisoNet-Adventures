import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.16.8.2 Story Court action contracts use isolated Suroy helpers', () {
    const files = <String>[
      'test/suroy_m38_map_turn_economy_contract_test.dart',
      'test/suroy_m39_map_tiyanak_skill_contract_test.dart',
      'test/suroy_m40_map_basic_attack_selected_target_test.dart',
      'test/suroy_m40_map_tae_throw_selected_target_test.dart',
      'test/suroy_m42_map_tik_tik_contract_test.dart',
      'test/suroy_m50_action_economy_test.dart',
      'test/suroy_m51_map_live_wiring_test.dart',
      'test/suroy_m54_action_economy_test.dart',
      'test/suroy_m54_bakho_no_invented_cooldown_test.dart',
    ];

    final joined = files.map((path) => File(path).readAsStringSync()).join('\n');

    expect(joined, contains('_canPlayerMoveAction'));
    expect(joined, contains('_consumePlayerMoveAction'));
    expect(joined, contains('_canPlayerAttackAction'));
    expect(joined, contains('_consumePlayerAttackAction'));

    expect(joined, isNot(contains("contains('_combatTurn.canMove(selectedId)')")));
    expect(joined, isNot(contains("contains('_combatTurn.canAttack(attacker.runtimeId)')")));
    expect(joined, isNot(contains("contains('_combatTurn.consumeMove(selectedId)')")));
    expect(joined, isNot(contains("contains('_combatTurn.consumeAttack(attacker.runtimeId)')")));
  });

  test('M76.16.8.2 HUD tests model five shared actions', () {
    final widgetTest = File(
      'test/suroy_m76_16_hud_widget_test.dart',
    ).readAsStringSync();
    final liveMove = File(
      'test/suroy_m76_16_4_1_live_move_binding_test.dart',
    ).readAsStringSync();

    expect(widgetTest, contains('int actionsRemaining = 5'));
    expect(widgetTest, contains('actionsRemaining: actionsRemaining'));
    expect(widgetTest, contains('expect(controls!.actionsRemaining, 5)'));
    expect(widgetTest, contains('expect(controls!.actionsRemaining, 4)'));

    expect(liveMove, contains('expect(hud().actionsRemaining, 4)'));
    expect(liveMove, contains('expect(hud().moveReady, isTrue)'));
    expect(liveMove, contains('expect(hud().attackReady, isTrue)'));
  });
}
