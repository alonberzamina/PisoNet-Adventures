import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/being_attack.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';

void main() {
  test('COMBAT-M3 replaces Sirena Claw identity with Buntot-Hampas', () {
    final melee = combatProfileFor('sirena').attacks.firstWhere(
          (attack) => attack.id == 'sirena_claw',
        );

    expect(melee.name, 'Buntot-Hampas');
    expect(melee.range, AttackRange.melee);
    expect(melee.area, AreaPattern.single);
    expect(melee.effectType, AttackEffectType.damage);
    expect(melee.damage, 28);
    expect(melee.playerReach, isFalse);
    expect(melee.description, contains('tail'));
    expect(melee.description, contains('no knockback'));
  });

  test('stable Sirena internal ID preserves saves, AI, and animation routing', () {
    final sirena = combatProfileFor('sirena');
    final melee = sirena.attacks.firstWhere(
      (attack) => attack.id == 'sirena_claw',
    );

    expect(melee.id, 'sirena_claw');
    expect(melee.name, 'Buntot-Hampas');
    expect(sirena.attacks.where((attack) => attack.name == 'Claw'), isEmpty);
  });

  test('Buntot-Hampas remains under the shared one-attack-per-round guard', () {
    final controller = File(
      'lib/features/dula/domain/dula_match_controller.dart',
    ).readAsStringSync();
    expect(controller, contains('hasAttackedThisRound'));
    expect(controller, contains('lastAttackedRoundByBeing'));
    expect(controller, contains('This Being has already attacked this Round.'));
  });

  test('Flash Flood and approved Luring Song remain present', () {
    final attacks = combatProfileFor('sirena').attacks;
    final flood = attacks.firstWhere(
      (attack) => attack.id == 'sirena_water_lash',
    );
    final song = attacks.firstWhere(
      (attack) => attack.id == 'sirena_luring_song',
    );

    expect(flood.name, 'Flash Flood');
    expect(flood.damage, 0);
    expect(song.name, 'Luring Song');
    expect(song.damage, 0);
    expect(song.area, AreaPattern.single);
    expect(song.playerReach, isFalse);
  });
}
