import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/core/models/being_attack.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';

void main() {
  final engine = DulaEngine();

  test('M3 Forward is player-relative', () {
    expect(engine.forwardDeltaFor('player_a'), 1);
    expect(engine.forwardDeltaFor('player_b'), -1);
    expect(engine.backDeltaFor('player_a'), -1);
    expect(engine.backDeltaFor('player_b'), 1);
  });

  test('Melee, Range 1, Range 2 map to zone distances', () {
    const melee = BeingAttack(
      id: 'm',
      name: 'M',
      range: AttackRange.melee,
      area: AreaPattern.single,
      effectType: AttackEffectType.damage,
      damage: 1,
    );
    const r1 = BeingAttack(
      id: 'r1',
      name: 'R1',
      range: AttackRange.range1,
      area: AreaPattern.single,
      effectType: AttackEffectType.damage,
      damage: 1,
    );
    const r2 = BeingAttack(
      id: 'r2',
      name: 'R2',
      range: AttackRange.range2,
      area: AreaPattern.single,
      effectType: AttackEffectType.damage,
      damage: 1,
    );

    expect(melee.canReachZoneDistance(0), isTrue);
    expect(melee.canReachZoneDistance(1), isFalse);

    expect(r1.canReachZoneDistance(0), isTrue);
    expect(r1.canReachZoneDistance(1), isTrue);
    expect(r1.canReachZoneDistance(2), isFalse);

    expect(r2.canReachZoneDistance(0), isTrue);
    expect(r2.canReachZoneDistance(1), isTrue);
    expect(r2.canReachZoneDistance(2), isTrue);
  });

  test('Zone + Adjacent AOE expands at center and clips at edge', () {
    expect(
      engine.affectedZones(
        targetedZone: 2,
        area: AreaPattern.zoneAndAdjacent,
      ),
      {1, 2, 3},
    );

    expect(
      engine.affectedZones(
        targetedZone: 4,
        area: AreaPattern.zoneAndAdjacent,
      ),
      {3, 4},
    );
  });

  test('Sirena signature is the approved Range 2 single-enemy pull', () {
    final sirena = combatProfileFor('sirena');
    expect(sirena.signatureAttack.range, AttackRange.range2);
    expect(sirena.signatureAttack.area, AreaPattern.single);
    expect(sirena.signatureAttack.damage, 0);
    expect(sirena.signatureAttack.playerReach, isFalse);
    expect(sirena.maxHp, lessThan(combatProfileFor('kapre').maxHp));
  });

  test('Range 1 basic attack can hit adjacent-zone enemy', () {
    final duwende = combatProfileFor('duwende');
    final kapre = combatProfileFor('kapre');

    final attacker = BattleBeingInstance(
      instanceId: 'a',
      ownerId: 'player_a',
      being: duwende.being,
      zoneIndex: 2,
      hp: duwende.maxHp,
      maxHp: duwende.maxHp,
    );

    final target = BattleBeingInstance(
      instanceId: 'b',
      ownerId: 'player_b',
      being: kapre.being,
      zoneIndex: 3,
      hp: kapre.maxHp,
      maxHp: kapre.maxHp,
    );

    expect(
      engine.canAttackBeing(
        attacker: attacker,
        target: target,
        attack: duwende.basicAttack,
      ),
      isTrue,
    );
  });


  test('prototype Move values include approved Manananggal Move +3', () {
    expect(combatProfileFor('kapre').move, 1);
    expect(combatProfileFor('aswang').move, 2);
    expect(combatProfileFor('tikbalang').move, 2);
    expect(combatProfileFor('manananggal').move, 3);
    expect(combatProfileFor('duwende').move, 1);
    expect(combatProfileFor('sirena').move, 1);
  });

  test('M3.3 Sirena toolkit includes melee, Range 1 and Range 2', () {
    final sirena = combatProfileFor('sirena');

    expect(
      sirena.attacks.any((a) => a.range == AttackRange.melee),
      isTrue,
    );
    expect(
      sirena.attacks.any((a) => a.range == AttackRange.range1),
      isTrue,
    );
    expect(
      sirena.attacks.any((a) => a.range == AttackRange.range2),
      isTrue,
    );
    expect(sirena.attacks.length, 3);
  });



  test('M4 Zone AOE affects only the chosen zone', () {
    expect(
      engine.affectedZones(
        targetedZone: 2,
        area: AreaPattern.zone,
      ),
      {2},
    );
  });

  test('M4 Zone + Adjacent AOE affects target plus neighbors', () {
    expect(
      engine.affectedZones(
        targetedZone: 2,
        area: AreaPattern.zoneAndAdjacent,
      ),
      {1, 2, 3},
    );
  });



  test('M5.1 melee can directly hit Player only from opponent HOME', () {
    final aswang = prototypeBeings.firstWhere((b) => b.id == 'aswang');
    final profile = combatProfileFor('aswang');
    final melee = profile.attacks.firstWhere((a) => a.range == AttackRange.melee);

    final inHome = BattleBeingInstance(
      instanceId: 'a_home',
      ownerId: 'player_a',
      being: aswang,
      zoneIndex: 4,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );
    final inNear = inHome.copyWith(zoneIndex: 3);

    expect(
      engine.canDirectlyReachPlayer(
        attacker: inHome,
        targetPlayerId: 'player_b',
        attack: melee,
      ),
      isTrue,
    );
    expect(
      engine.canDirectlyReachPlayer(
        attacker: inNear,
        targetPlayerId: 'player_b',
        attack: melee,
      ),
      isFalse,
    );
  });

  test('M5.1 generic ranged geometry reaches NEAR but not CENTER', () {
    final sirena = prototypeBeings.firstWhere((b) => b.id == 'sirena');
    final profile = combatProfileFor('sirena');
    const range2 = BeingAttack(
      id: 'range_geometry_fixture',
      name: 'Range Geometry Fixture',
      range: AttackRange.range2,
      area: AreaPattern.single,
      effectType: AttackEffectType.damage,
      damage: 1,
    );

    final inNear = BattleBeingInstance(
      instanceId: 'sirena_near',
      ownerId: 'player_a',
      being: sirena,
      zoneIndex: 3,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );
    final inCenter = inNear.copyWith(zoneIndex: 2);

    expect(
      engine.canDirectlyReachPlayer(
        attacker: inNear,
        targetPlayerId: 'player_b',
        attack: range2,
      ),
      isTrue,
    );
    expect(
      engine.canDirectlyReachPlayer(
        attacker: inCenter,
        targetPlayerId: 'player_b',
        attack: range2,
      ),
      isFalse,
    );
  });

  test('M5.1 Player Heart threshold is 20+', () {
    expect(engine.playerLosesHeartFromDamage(19), isFalse);
    expect(engine.playerLosesHeartFromDamage(20), isTrue);
    expect(engine.playerLosesHeartFromDamage(75), isTrue);
  });



  test('M5.10.2.1 ranged attack can target Player from HOME without Player Reach flag', () {
    final duwende = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final profile = combatProfileFor('duwende');
    final stoneToss =
        profile.attacks.firstWhere((a) => a.id == 'duwende_stone_toss');

    final attacker = BattleBeingInstance(
      instanceId: 'duwende_home_b',
      ownerId: 'player_a',
      being: duwende,
      zoneIndex: 4,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );

    expect(
      engine.canDirectlyReachPlayer(
        attacker: attacker,
        targetPlayerId: 'player_b',
        attack: stoneToss,
      ),
      isTrue,
    );
  });

  test('M5.10.2.1 ranged attack can target Player from adjacent NEAR without Player Reach flag', () {
    final duwende = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final profile = combatProfileFor('duwende');
    final stoneToss =
        profile.attacks.firstWhere((a) => a.id == 'duwende_stone_toss');

    final attacker = BattleBeingInstance(
      instanceId: 'duwende_near_b',
      ownerId: 'player_a',
      being: duwende,
      zoneIndex: 3,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );

    expect(
      engine.canDirectlyReachPlayer(
        attacker: attacker,
        targetPlayerId: 'player_b',
        attack: stoneToss,
      ),
      isTrue,
    );
  });

}
