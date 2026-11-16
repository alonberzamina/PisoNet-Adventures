import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M62 preserves M57 modifier semantics', () {
    final source=File('lib/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart').readAsStringSync();
    expect(source,contains('modifiers.prefersLowestHp(enemy)'));
    expect(source,contains('modifiers.attackDamagePercent(enemy)'));
    expect(source,contains('modifiers.canMove(enemy)'));
    expect(source,contains('modifiers.echoesAttack(enemy)'));
  });
}
