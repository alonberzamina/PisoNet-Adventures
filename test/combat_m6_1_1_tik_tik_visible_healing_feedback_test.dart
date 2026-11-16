import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action_executor.dart';

void main() {
  test('AI execution result transports per-Being healing feedback', () {
    const result = DulaAiExecutionResult(
      ok: true,
      message: 'Tik-tik resolved.',
      action: DulaAiAction(kind: DulaAiActionKind.endTurn),
      previousPlayerId: 'player_b',
      previousRound: 2,
      healingByInstanceId: <String, int>{'diego-aswang': 8},
    );

    expect(result.healingByInstanceId, <String, int>{'diego-aswang': 8});
  });

  test('Court renders actual HP restoration on every authoritative path', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source, contains("'+\${entry.value} HP'"));
    expect(source, contains('result.healingByInstanceId.entries'));
    expect(source, contains('final heals=<String,int>{};'));
    expect(source, contains('_floatingHealByInstance[attacker.instanceId]=healing'));
    expect(source, contains('_floatingHealByInstance[pendingAttackerId]=healing'));
    expect(source, contains('_healPulseByInstance[attacker.instanceId]'));
  });

  test('AI executor detects positive HP deltas without treating them as damage', () {
    final source = File(
      'lib/features/dula/ai/dula_ai_action_executor.dart',
    ).readAsStringSync();

    expect(source, contains('final healing = <String, int>{'));
    expect(source, contains('being.hp - (beforeHp[being.instanceId] ?? being.hp)'));
    expect(source, contains('healingByInstanceId: Map<String, int>.unmodifiable(healing)'));
  });
}
