import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M62 shared enemy engine hooks are opt-in', () {
    final source=File('lib/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart').readAsStringSync();
    expect(source,contains('SuroyGabaTacticalDirectives tactics'));
    expect(source,contains('preferredTargetFor(enemy.runtimeId)'));
    expect(source,contains('tactics.holdsPosition(enemy.runtimeId)'));
    expect(source,contains('tactics.movementStepsFor('));
    expect(source,contains('tactics.moveGoalFor(enemy.runtimeId)'));
  });
}
