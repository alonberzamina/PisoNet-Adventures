import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/being_attack.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';

void main() {
  const melee = BeingAttack(
    id: 'melee',
    name: 'Melee',
    range: AttackRange.melee,
    area: AreaPattern.single,
    effectType: AttackEffectType.damage,
    damage: 20,
  );
  const ranged = BeingAttack(
    id: 'ranged',
    name: 'Ranged',
    range: AttackRange.range1,
    area: AreaPattern.single,
    effectType: AttackEffectType.damage,
    damage: 20,
  );
  const aoe = BeingAttack(
    id: 'aoe',
    name: 'AOE',
    range: AttackRange.range2,
    area: AreaPattern.zoneAndAdjacent,
    effectType: AttackEffectType.control,
    damage: 20,
  );

  bool reaches(int column, String playerId, BeingAttack attack) =>
      HexEngagementRules.canDirectlyAttackPlayer(
        attackerHex: HexEngagementRules.globalHexAt(1, column),
        targetPlayerId: playerId,
        attack: attack,
      );

  test('M2.4.2 Maya Bisig accepts HOME attacks and ranged NEAR attacks', () {
    expect(reaches(0, 'player_a', melee), isTrue);
    expect(reaches(0, 'player_a', ranged), isTrue);
    expect(reaches(0, 'player_a', aoe), isTrue);
    expect(reaches(1, 'player_a', melee), isFalse);
    expect(reaches(1, 'player_a', ranged), isTrue);
    expect(reaches(1, 'player_a', aoe), isTrue);
    expect(reaches(2, 'player_a', ranged), isFalse);
    expect(reaches(2, 'player_a', aoe), isFalse);
  });

  test('M2.4.2 Diego Bisig mirrors HOME, NEAR, and CENTER reach', () {
    expect(reaches(9, 'player_b', melee), isTrue);
    expect(reaches(9, 'player_b', ranged), isTrue);
    expect(reaches(9, 'player_b', aoe), isTrue);
    expect(reaches(8, 'player_b', melee), isFalse);
    expect(reaches(8, 'player_b', ranged), isTrue);
    expect(reaches(8, 'player_b', aoe), isTrue);
    expect(reaches(7, 'player_b', ranged), isFalse);
    expect(reaches(7, 'player_b', aoe), isFalse);
  });
}
