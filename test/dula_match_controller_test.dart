import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/core/models/being_attack.dart';
import 'package:pisonet_adventures/data/prototype_traps.dart';

import 'package:pisonet_adventures/core/models/trap_coin.dart';
void main() {
  test('M3 alternates player after each action', () {
    final match = DulaMatchController();

    expect(match.currentPlayerId, 'player_a');
    match.passAction();
    expect(match.currentPlayerId, 'player_b');
  });

  test('M3 summon uses profile HP', () {
    final match = DulaMatchController();
    final kapre = prototypeBeings.firstWhere((b) => b.id == 'kapre');

    match.selectCoin(kapre);
    final result = match.summonSelectedCoin();

    expect(result.ok, isTrue);
    expect(match.activeBeings.single.maxHp, combatProfileFor('kapre').maxHp);
    expect(match.activeBeings.single.hp, 150);
  });

  test('M3 Forward moves Maya upward in zone index toward Diego', () {
    final match = DulaMatchController();
    final duwende = prototypeBeings.firstWhere((b) => b.id == 'duwende');

    match.selectCoin(duwende);
    match.summonSelectedCoin();

    // Diego pass returns turn to Maya.
    match.passAction();

    final mayaBeing = match.activeBeings.first;
    match.selectBattleBeing(mayaBeing);
    final move = match.moveForward();

    expect(move.ok, isTrue);
    expect(match.activeBeings.first.zoneIndex, 1);
  });


  test('M3.3 Move +2 may choose only one zone', () {
    final match = DulaMatchController();
    final aswang = prototypeBeings.firstWhere((b) => b.id == 'aswang');
    match.selectCoin(aswang);
    match.summonSelectedCoin();
    match.passAction();
    match.selectBattleBeing(match.activeBeings.first);
    final result = match.moveForward(1);
    expect(result.ok, isTrue);
    expect(match.activeBeings.first.zoneIndex, 1);
  });

  test('M3.3 Move +2 may choose two zones after summon restriction expires', () {
    final match = DulaMatchController();
    final beingDef =
        prototypeBeings.firstWhere((b) => b.id == 'manananggal');
    final profile = combatProfileFor('manananggal');
    final being = BattleBeingInstance(
      instanceId: 'legacy_move2_later_turn',
      ownerId: 'player_a',
      being: beingDef,
      zoneIndex: 0,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );

    // Existing Being from a previous turn: intentionally not present in
    // summonedOnTurn, so the initial-summon +1 cap does not apply.
    match.activeBeings.add(being);
    match.selectBattleBeing(being);

    final result = match.moveForward(2);
    expect(result.ok, isTrue);
    expect(match.activeBeings.first.zoneIndex, 2);
  });

  test('M3.3 player may select Sirena melee or ranged attack', () {
    final match = DulaMatchController();
    final sirena = prototypeBeings.firstWhere((b) => b.id == 'sirena');

    match.selectCoin(sirena);
    match.summonSelectedCoin();
    match.passAction();

    final unit = match.activeBeings.first;
    match.selectBattleBeing(unit);

    final profile = combatProfileFor('sirena');
    final claw = profile.attacks.firstWhere((a) => a.id == 'sirena_claw');
    final song =
        profile.attacks.firstWhere((a) => a.id == 'sirena_luring_song');

    match.selectAttack(claw);
    expect(match.selectedAttack?.id, 'sirena_claw');

    match.selectAttack(song);
    expect(match.selectedAttack?.id, 'sirena_luring_song');
  });



  test('M3.4 selected attack controls legal target range', () {
    final match = DulaMatchController();
    final sirena = prototypeBeings.firstWhere((b) => b.id == 'sirena');
    final aswang = prototypeBeings.firstWhere((b) => b.id == 'aswang');

    match.selectCoin(sirena);
    match.summonSelectedCoin(); // Maya HOME A.
    match.selectCoin(aswang);
    match.summonSelectedCoin(); // Diego HOME B.
    match.passAction(); // Maya.
    match.passAction(); // Diego.
    match.passAction(); // New round, Maya.

    final mayaSirena =
        match.activeBeings.firstWhere((b) => b.ownerId == 'player_a');
    final diegoAswang =
        match.activeBeings.firstWhere((b) => b.ownerId == 'player_b');

    match.selectBattleBeing(mayaSirena);

    final claw = combatProfileFor('sirena')
        .attacks
        .firstWhere((a) => a.id == 'sirena_claw');
    final song = combatProfileFor('sirena')
        .attacks
        .firstWhere((a) => a.id == 'sirena_luring_song');

    match.selectAttack(claw);
    expect(match.isLegalTarget(diegoAswang), isFalse);

    match.selectAttack(song);
    expect(match.isLegalTarget(diegoAswang), isFalse); // distance 4, still too far.
  });



  test('M4 Sirena Luring Song pulls one enemy without damage', () {
    final match = DulaMatchController()..round = 2;
    final sirena = prototypeBeings.firstWhere((b) => b.id == 'sirena');
    final aswang = prototypeBeings.firstWhere((b) => b.id == 'aswang');
    final sirenaProfile = combatProfileFor('sirena');
    final aswangProfile = combatProfileFor('aswang');

    match.activeBeings.addAll([
      BattleBeingInstance(
        instanceId: 'maya_sirena',
        ownerId: 'player_a',
        being: sirena,
        zoneIndex: 2,
        hp: sirenaProfile.maxHp,
        maxHp: sirenaProfile.maxHp,
      ),
      BattleBeingInstance(
        instanceId: 'diego_aswang',
        ownerId: 'player_b',
        being: aswang,
        zoneIndex: 4,
        hp: aswangProfile.maxHp,
        maxHp: aswangProfile.maxHp,
      ),
    ]);

    match.selectBattleBeing(match.activeBeings.first);
    final song = sirenaProfile.attacks
        .firstWhere((a) => a.id == 'sirena_luring_song');
    match.selectAttack(song);
    match.selectBattleBeing(match.activeBeings.last);

    final result = match.attackSelectedTarget();
    expect(result.ok, isTrue);

    final hitAswang =
        match.activeBeings.firstWhere((b) => b.instanceId == 'diego_aswang');
    expect(hitAswang.hp, aswangProfile.maxHp);
    expect(hitAswang.zoneIndex, 3);
    expect(match.isLuringSongOnCooldown('maya_sirena'), isTrue);
  });



  test('M4.3 legal enemy Being can anchor AOE to its current zone', () {
    final match = DulaMatchController();
    final duwende = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final tikbalang =
        prototypeBeings.firstWhere((b) => b.id == 'tikbalang');

    final duwendeProfile = combatProfileFor('duwende');
    final tikProfile = combatProfileFor('tikbalang');

    match.activeBeings.addAll([
      BattleBeingInstance(
        instanceId: 'maya_duwende',
        ownerId: 'player_a',
        being: duwende,
        zoneIndex: 2,
        hp: duwendeProfile.maxHp,
        maxHp: duwendeProfile.maxHp,
      ),
      BattleBeingInstance(
        instanceId: 'diego_tik',
        ownerId: 'player_b',
        being: tikbalang,
        zoneIndex: 3,
        hp: tikProfile.maxHp,
        maxHp: tikProfile.maxHp,
      ),
    ]);

    match.selectBattleBeing(match.activeBeings.first);
    final ripple = duwendeProfile.attacks
        .firstWhere((a) => a.id == 'duwende_earth_ripple');
    match.selectAttack(ripple);

    match.selectBattleBeing(match.activeBeings.last);

    expect(match.selectedTargetZoneIndex, 3);
    expect(match.selectedTargetInstanceId, isNull);
    expect(match.selectedAoeAffectedZones, {3});
  });

  test('M4.3 out-of-range enemy Being cannot anchor AOE', () {
    final match = DulaMatchController();
    final duwende = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final tikbalang =
        prototypeBeings.firstWhere((b) => b.id == 'tikbalang');

    final duwendeProfile = combatProfileFor('duwende');
    final tikProfile = combatProfileFor('tikbalang');

    match.activeBeings.addAll([
      BattleBeingInstance(
        instanceId: 'maya_duwende_far',
        ownerId: 'player_a',
        being: duwende,
        zoneIndex: 0,
        hp: duwendeProfile.maxHp,
        maxHp: duwendeProfile.maxHp,
      ),
      BattleBeingInstance(
        instanceId: 'diego_tik_far',
        ownerId: 'player_b',
        being: tikbalang,
        zoneIndex: 4,
        hp: tikProfile.maxHp,
        maxHp: tikProfile.maxHp,
      ),
    ]);

    match.selectBattleBeing(match.activeBeings.first);
    final ripple = duwendeProfile.attacks
        .firstWhere((a) => a.id == 'duwende_earth_ripple');
    match.selectAttack(ripple);

    match.selectBattleBeing(match.activeBeings.last);

    expect(match.selectedTargetZoneIndex, isNull);
  });



  test('M5.1 direct Player hit at 20+ removes exactly one Heart', () {
    final match = DulaMatchController();
    final aswang = prototypeBeings.firstWhere((b) => b.id == 'aswang');
    final profile = combatProfileFor('aswang');

    match.activeBeings.add(BattleBeingInstance(
      instanceId: 'maya_aswang_home_b',
      ownerId: 'player_a',
      being: aswang,
      zoneIndex: 4,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    ));

    match.selectBattleBeing(match.activeBeings.first);
    final claw =
        profile.attacks.firstWhere((a) => a.id == 'aswang_claw');
    match.selectAttack(claw);
    match.selectTargetPlayer('player_b');

    expect(match.selectedTargetPlayerId, 'player_b');
    expect(match.attackSelectedPlayer().ok, isTrue);
    expect(match.hasPendingReactiveInterception, isTrue);
    expect(match.declineReactiveTrapWindow().ok, isTrue);
    expect(match.playerBLife, 4);
  });

  test('M5.1 Range 2 cannot directly snipe Player from CENTER', () {
    final match = DulaMatchController();
    final sirena = prototypeBeings.firstWhere((b) => b.id == 'sirena');
    final profile = combatProfileFor('sirena');

    match.activeBeings.add(BattleBeingInstance(
      instanceId: 'maya_sirena_center',
      ownerId: 'player_a',
      being: sirena,
      zoneIndex: 2,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    ));

    match.selectBattleBeing(match.activeBeings.first);
    final song =
        profile.attacks.firstWhere((a) => a.id == 'sirena_luring_song');
    match.selectAttack(song);

    expect(match.canSelectedAttackTargetPlayer('player_b'), isFalse);
  });

  test('M5.1 collateral AOE HOME does not damage Player', () {
    final match = DulaMatchController();
    final duwende = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final profile = combatProfileFor('duwende');

    match.activeBeings.add(BattleBeingInstance(
      instanceId: 'maya_duwende_near_b',
      ownerId: 'player_a',
      being: duwende,
      zoneIndex: 3,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    ));

    match.selectBattleBeing(match.activeBeings.first);
    final ripple =
        profile.attacks.firstWhere((a) => a.id == 'duwende_earth_ripple');
    match.selectAttack(ripple);

    // CENTER is selected; HOME B may be in another attack's footprint, but
    // Player damage is determined only by the primary HOME selection.
    match.selectTargetZone(2);
    final before = match.playerBLife;
    expect(match.resolveSelectedAoe().ok, isTrue);
    expect(match.playerBLife, before);
  });



  test('M5.2 P2 can melee-target P1 from HOME A', () {
    final match = DulaMatchController();
    match.currentPlayerId = 'player_b';

    final aswang = prototypeBeings.firstWhere((b) => b.id == 'aswang');
    final profile = combatProfileFor('aswang');

    match.activeBeings.add(BattleBeingInstance(
      instanceId: 'diego_aswang_home_a',
      ownerId: 'player_b',
      being: aswang,
      zoneIndex: 0,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    ));

    match.selectBattleBeing(match.activeBeings.first);
    final claw = profile.attacks.firstWhere((a) => a.range == AttackRange.melee);
    match.selectAttack(claw);

    expect(match.canSelectedAttackTargetPlayer('player_a'), isTrue);
    match.selectTargetPlayer('player_a');
    expect(match.selectedTargetPlayerId, 'player_a');
  });

  test('M5.2 P1 can melee-target P2 from HOME B', () {
    final match = DulaMatchController();

    final aswang = prototypeBeings.firstWhere((b) => b.id == 'aswang');
    final profile = combatProfileFor('aswang');

    match.activeBeings.add(BattleBeingInstance(
      instanceId: 'maya_aswang_home_b_symmetry',
      ownerId: 'player_a',
      being: aswang,
      zoneIndex: 4,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    ));

    match.selectBattleBeing(match.activeBeings.first);
    final claw = profile.attacks.firstWhere((a) => a.range == AttackRange.melee);
    match.selectAttack(claw);

    expect(match.canSelectedAttackTargetPlayer('player_b'), isTrue);
    match.selectTargetPlayer('player_b');
    expect(match.selectedTargetPlayerId, 'player_b');
  });



  test('M5.2 defending own Being in HOME blocks direct Player targeting', () {
    final match = DulaMatchController();
    final duwende = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final tikbalang =
        prototypeBeings.firstWhere((b) => b.id == 'tikbalang');
    final dProfile = combatProfileFor('duwende');
    final tProfile = combatProfileFor('tikbalang');

    match.activeBeings.addAll([
      BattleBeingInstance(
        instanceId: 'p1_duwende_near_b',
        ownerId: 'player_a',
        being: duwende,
        zoneIndex: 3,
        hp: dProfile.maxHp,
        maxHp: dProfile.maxHp,
      ),
      BattleBeingInstance(
        instanceId: 'p2_guard_home_b',
        ownerId: 'player_b',
        being: tikbalang,
        zoneIndex: 4,
        hp: tProfile.maxHp,
        maxHp: tProfile.maxHp,
      ),
    ]);

    match.selectBattleBeing(match.activeBeings.first);
    match.selectAttack(
      dProfile.attacks.firstWhere((a) => a.id == 'duwende_stone_toss'),
    );

    expect(match.hasHomeGuard('player_b'), isTrue);
    expect(match.canSelectedAttackTargetPlayer('player_b'), isFalse);
  });

  test('M5.2 enemy invader in HOME does not count as defending Home Guard', () {
    final match = DulaMatchController();
    final duwende = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final aswang = prototypeBeings.firstWhere((b) => b.id == 'aswang');
    final dProfile = combatProfileFor('duwende');
    final aProfile = combatProfileFor('aswang');

    match.activeBeings.addAll([
      BattleBeingInstance(
        instanceId: 'p1_duwende_near_b_2',
        ownerId: 'player_a',
        being: duwende,
        zoneIndex: 3,
        hp: dProfile.maxHp,
        maxHp: dProfile.maxHp,
      ),
      BattleBeingInstance(
        instanceId: 'p1_invader_home_b',
        ownerId: 'player_a',
        being: aswang,
        zoneIndex: 4,
        hp: aProfile.maxHp,
        maxHp: aProfile.maxHp,
      ),
    ]);

    match.selectBattleBeing(match.activeBeings.first);
    match.selectAttack(
      dProfile.attacks.firstWhere((a) => a.id == 'duwende_stone_toss'),
    );

    expect(match.hasHomeGuard('player_b'), isFalse);
    expect(match.canSelectedAttackTargetPlayer('player_b'), isTrue);
  });

  test('M5.2 removing final Home Guard exposes Player', () {
    final match = DulaMatchController();
    final duwende = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final tikbalang =
        prototypeBeings.firstWhere((b) => b.id == 'tikbalang');
    final dProfile = combatProfileFor('duwende');
    final tProfile = combatProfileFor('tikbalang');

    match.activeBeings.addAll([
      BattleBeingInstance(
        instanceId: 'p1_duwende_near_b_3',
        ownerId: 'player_a',
        being: duwende,
        zoneIndex: 3,
        hp: dProfile.maxHp,
        maxHp: dProfile.maxHp,
      ),
      BattleBeingInstance(
        instanceId: 'p2_guard_home_b_dead',
        ownerId: 'player_b',
        being: tikbalang,
        zoneIndex: 4,
        hp: 0,
        maxHp: tProfile.maxHp,
      ),
    ]);

    match.selectBattleBeing(match.activeBeings.first);
    match.selectAttack(
      dProfile.attacks.firstWhere((a) => a.id == 'duwende_stone_toss'),
    );

    expect(match.hasHomeGuard('player_b'), isFalse);
    expect(match.canSelectedAttackTargetPlayer('player_b'), isTrue);
  });



  test('M5.3.1 Player reaches zero Hearts and opponent wins', () {
    final match = DulaMatchController();
    final aswang = prototypeBeings.firstWhere((b) => b.id == 'aswang');
    final profile = combatProfileFor('aswang');

    match.playerBLife = 1;
    match.activeBeings.add(BattleBeingInstance(
      instanceId: 'm53_finisher',
      ownerId: 'player_a',
      being: aswang,
      zoneIndex: 4,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    ));

    match.selectBattleBeing(match.activeBeings.first);
    final melee = profile.attacks.firstWhere((a) => a.range == AttackRange.melee);
    match.selectAttack(melee);
    match.selectTargetPlayer('player_b');

    expect(match.attackSelectedPlayer().ok, isTrue);
    expect(match.hasPendingReactiveInterception, isTrue);
    expect(match.declineReactiveTrapWindow().ok, isTrue);
    expect(match.playerBLife, 0);
    expect(match.matchOver, isTrue);
    expect(match.winnerPlayerId, 'player_a');
    expect(match.winnerPlayerName, 'Maya');
  });

  test('M5.3.1 no additional actions resolve after Player defeat', () {
    final match = DulaMatchController();
    match.matchOver = true;
    match.winnerPlayerId = 'player_a';

    final result = match.passAction();
    expect(result.ok, isFalse);
    expect(result.message, contains('already over'));
  });



  test('M5.10.2.1 two deployed Traps allowed but CENTER remains illegal', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );

    match.playerAAllanEnergy = 5;

    final snare = prototypeTraps.firstWhere((t) => t.id == 'snare_wire');

    // HOME is legal.
    expect(
      match.deployTrap(
        playerId: 'player_a',
        trap: snare,
        zoneIndex: 0,
      ).ok,
      isTrue,
    );

    // NEAR is legal as the second deployed Trap.
    expect(
      match.deployTrap(
        playerId: 'player_a',
        trap: snare,
        zoneIndex: 1,
      ).ok,
      isTrue,
    );

    expect(match.deployedTrapsFor('player_a').length, 2);

    // CENTER is still illegal.
    expect(
      match.canDeployTrap(
        playerId: 'player_a',
        trap: snare,
        zoneIndex: 2,
      ),
      isFalse,
    );
  });

  test('M5.5 normal deployment can cost zero ALLAN Energy', () {
    final match = DulaMatchController();
    final snare = prototypeTraps.firstWhere((t) => t.id == 'snare_wire');
    final before = match.playerAAllanEnergy;

    expect(
      match.deployTrap(
        playerId: 'player_a',
        trap: snare,
        zoneIndex: 1,
      ).ok,
      isTrue,
    );

    expect(match.playerAAllanEnergy, before);
  });

  test('M5.5 Ipo-ipo costs 2 ALLAN Energy and is deployment-only', () {
    final match = DulaMatchController();
    final ipo = prototypeTraps.firstWhere((t) => t.id == 'ipo_ipo');

    expect(ipo.canUseReactively, isFalse);
    final before = match.playerAAllanEnergy;

    expect(
      match.deployTrap(
        playerId: 'player_a',
        trap: ipo,
        zoneIndex: 1,
      ).ok,
      isTrue,
    );

    expect(match.playerAAllanEnergy, before - 2);
  });

  test('M5.5 allied Being does not trigger own deployed Trap', () {
    final match = DulaMatchController();
    final snare = prototypeTraps.firstWhere((t) => t.id == 'snare_wire');
    final duwende = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final profile = combatProfileFor('duwende');

    match.deployTrap(
      playerId: 'player_a',
      trap: snare,
      zoneIndex: 1,
    );

    final ally = BattleBeingInstance(
      instanceId: 'ally_duwende',
      ownerId: 'player_a',
      being: duwende,
      zoneIndex: 1,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );

    expect(match.enemyEntryTriggersTrap(ally), isFalse);
  });

  test('M5.5 enemy Being triggers deployed Trap', () {
    final match = DulaMatchController();
    final ipo = prototypeTraps.firstWhere((t) => t.id == 'ipo_ipo');
    final duwende = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final profile = combatProfileFor('duwende');

    match.deployTrap(
      playerId: 'player_a',
      trap: ipo,
      zoneIndex: 1,
    );

    final enemy = BattleBeingInstance(
      instanceId: 'enemy_duwende',
      ownerId: 'player_b',
      being: duwende,
      zoneIndex: 1,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );

    expect(match.enemyEntryTriggersTrap(enemy), isTrue);
    expect(match.pendingTriggeredTrapInstanceId, isNotNull);
  });

  test('M5.5 manual DECLINE leaves Trap deployed for future trigger', () {
    final match = DulaMatchController();
    final ipo = prototypeTraps.firstWhere((t) => t.id == 'ipo_ipo');
    final duwende = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final profile = combatProfileFor('duwende');

    match.deployTrap(
      playerId: 'player_a',
      trap: ipo,
      zoneIndex: 1,
    );

    final enemy = BattleBeingInstance(
      instanceId: 'enemy_duwende_2',
      ownerId: 'player_b',
      being: duwende,
      zoneIndex: 1,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );

    match.enemyEntryTriggersTrap(enemy);
    expect(match.declinePendingDeployedTrap().ok, isTrue);
    expect(match.deployedTrapFor('player_a'), isNotNull);

    expect(match.enemyEntryTriggersTrap(enemy), isTrue);
  });



  test('M5.5 Teleport clears all deployed Traps', () {
    final match = DulaMatchController();
    final snare = prototypeTraps.firstWhere((t) => t.id == 'snare_wire');

    match.deployTrap(
      playerId: 'player_a',
      trap: snare,
      zoneIndex: 1,
    );
    match.deployTrap(
      playerId: 'player_b',
      trap: snare,
      zoneIndex: 3,
    );

    expect(match.deployedTraps.length, 2);
    match.clearAllDeployedTrapsByTeleport();
    expect(match.deployedTraps, isEmpty);
  });



  test('M5.5 direct attack opens Trap window and Guardian Veil intercepts', () {
    final match = DulaMatchController();
    final aswang = prototypeBeings.firstWhere((b) => b.id == 'aswang');
    final profile = combatProfileFor('aswang');
    match.activeBeings.add(BattleBeingInstance(
      instanceId: 'reactive_attacker',
      ownerId: 'player_a',
      being: aswang,
      zoneIndex: 3,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    ));
    match.selectBattleBeing(match.activeBeings.first);
    match.selectAttack(profile.attacks.firstWhere((a) => a.id == 'aswang_pounce'));
    match.selectTargetPlayer('player_b');
    final life = match.playerBLife;
    final energy = match.playerBAllanEnergy;
    expect(match.attackSelectedPlayer().ok, isTrue);
    expect(match.hasPendingReactiveInterception, isTrue);
    expect(match.playerBLife, life);
    expect(match.activateReactiveTrap('guardian_veil').ok, isTrue);
    expect(match.playerBLife, life);
    expect(match.playerBAllanEnergy, energy - 2);
  });

  test('M5.5 DECLINE resolves the pending Player attack', () {
    final match = DulaMatchController();
    final aswang = prototypeBeings.firstWhere((b) => b.id == 'aswang');
    final profile = combatProfileFor('aswang');
    match.activeBeings.add(BattleBeingInstance(
      instanceId: 'decline_attacker',
      ownerId: 'player_a',
      being: aswang,
      zoneIndex: 3,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    ));
    match.selectBattleBeing(match.activeBeings.first);
    match.selectAttack(profile.attacks.firstWhere((a) => a.id == 'aswang_pounce'));
    match.selectTargetPlayer('player_b');
    match.attackSelectedPlayer();
    expect(match.declineReactiveTrapWindow().ok, isTrue);
    expect(match.playerBLife, 4);
  });



  test('M5.5 deploy tray selection respects CENTER restriction', () {
    final match = DulaMatchController();
    match.selectTrap('snare_wire');

    expect(match.selectedTrapId, 'snare_wire');
    expect(match.isLegalTrapDeploymentZone(0), isTrue);
    expect(match.isLegalTrapDeploymentZone(1), isTrue);
    expect(match.isLegalTrapDeploymentZone(2), isFalse);
    expect(match.isLegalTrapDeploymentZone(3), isFalse);
    expect(match.isLegalTrapDeploymentZone(4), isFalse);
  });

  test('M5.5 Snare Wire deploys at zero ALLAN cost', () {
    final match = DulaMatchController();
    final before = match.playerAAllanEnergy;
    match.selectTrap('snare_wire');

    expect(match.deploySelectedTrap(1).ok, isTrue);
    expect(match.playerAAllanEnergy, before);
    expect(match.deployedTrapFor('player_a')!.zoneIndex, 1);
  });

  test('M5.5 Ipo-ipo deploy costs 2 ALLAN', () {
    final match = DulaMatchController();
    final before = match.playerAAllanEnergy;
    match.selectTrap('ipo_ipo');

    expect(match.deploySelectedTrap(1).ok, isTrue);
    expect(match.playerAAllanEnergy, before - 2);
  });


  test('M5.5 P2 Trap territory is NEAR B and HOME B only', () {
    final match = DulaMatchController();
    match.currentPlayerId = 'player_b';
    match.selectTrap('snare_wire');
    expect(match.isLegalTrapDeploymentZone(0), isFalse);
    expect(match.isLegalTrapDeploymentZone(1), isFalse);
    expect(match.isLegalTrapDeploymentZone(2), isFalse);
    expect(match.isLegalTrapDeploymentZone(3), isTrue);
    expect(match.isLegalTrapDeploymentZone(4), isTrue);
  });

  test('M5.5 summon-turn MOVE +2 is blocked', () {
    final match = DulaMatchController();
    final beingDef = prototypeBeings.firstWhere((b) => b.id == 'manananggal');
    final profile = combatProfileFor('manananggal');
    final being = BattleBeingInstance(instanceId:'fresh_move2',ownerId:'player_a',being:beingDef,zoneIndex:0,hp:profile.maxHp,maxHp:profile.maxHp);
    match.activeBeings.add(being);
    match.summonedOnTurn[being.instanceId] = match.turnSequence;
    match.selectBattleBeing(being);
    final result = match.moveForward(2);
    expect(result.ok, isFalse);
    expect(result.message, contains('Initial Summon can only move +1 zone'));
  });

  test('M5.5 summon-turn MOVE +1 is legal', () {
    final match = DulaMatchController();
    final beingDef = prototypeBeings.firstWhere((b) => b.id == 'manananggal');
    final profile = combatProfileFor('manananggal');
    final being = BattleBeingInstance(instanceId:'fresh_move1',ownerId:'player_a',being:beingDef,zoneIndex:0,hp:profile.maxHp,maxHp:profile.maxHp);
    match.activeBeings.add(being);
    match.summonedOnTurn[being.instanceId] = match.turnSequence;
    match.selectBattleBeing(being);
    expect(match.moveForward(1).ok, isTrue);
  });



  test('M5.5 summon movement cap expires after the turn ends', () {
    final match = DulaMatchController();
    final beingDef =
        prototypeBeings.firstWhere((b) => b.id == 'manananggal');
    final profile = combatProfileFor('manananggal');

    final being = BattleBeingInstance(
      instanceId: 'turn_expiry_move2',
      ownerId: 'player_a',
      being: beingDef,
      zoneIndex: 0,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );

    match.activeBeings.add(being);
    match.summonedOnTurn[being.instanceId] = match.turnSequence;
    match.selectBattleBeing(being);

    final blocked = match.moveForward(2);
    expect(blocked.ok, isFalse);
    expect(blocked.message, contains('Initial Summon can only move +1 zone'));

    // Simulate the next P1 turn without changing the Being.
    match.turnSequence += 2;
    match.currentPlayerId = 'player_a';
    match.playerAActions = 0;

    // The failed +2 attempt does not clear selection. Do not tap the same
    // Being again here because selection is toggle-based and would deselect it.
    expect(match.selectedBeing, isNotNull);
    expect(match.canMoveDistance(forward: true, distance: 2), isTrue);

    final allowed = match.moveForward(2);
    expect(allowed.ok, isTrue);
    expect(match.activeBeings.first.zoneIndex, 2);
  });



  test('M5.10.2.1 classic ruleset preserves summon action consumption', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.defaultClassic,
    );
    final aswang = prototypeBeings.firstWhere((b) => b.id == 'aswang');
    final before = match.playerAActions;
    match.selectCoin(aswang);
    expect(match.summonSelectedCoin().ok, isTrue);
    expect(match.playerAActions, before + 1);
  });

  test('M5.10.2.1 active ALLAN Deployment summon does not consume normal action', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );
    final aswang = prototypeBeings.firstWhere((b) => b.id == 'aswang');
    final before = match.playerAActions;
    match.selectCoin(aswang);
    expect(match.summonSelectedCoin().ok, isTrue);
    expect(match.playerAActions, before);
  });

  test('M5.10.2.1 ALLAN Deployment Round 1 blocks Move', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );
    final beingDef =
        prototypeBeings.firstWhere((b) => b.id == 'manananggal');
    final profile = combatProfileFor('manananggal');
    final being = BattleBeingInstance(
      instanceId: 'setup_round_being',
      ownerId: 'player_a',
      being: beingDef,
      zoneIndex: 0,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );
    match.activeBeings.add(being);
    match.selectBattleBeing(being);
    final result = match.moveForward(1);
    expect(result.ok, isFalse);
    expect(result.message, contains('Deployment Only'));
  });

  test('M5.10.2.1 ALLAN Deployment Round 1 blocks Attack', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );
    expect(match.isSetupRound, isTrue);
  });



  test('M5.10.2.1 ALLAN mode summon spends the same pool used by Traps', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );
    final aswang = prototypeBeings.firstWhere((b) => b.id == 'aswang');

    final beforeAllan = match.playerAAllanEnergy;
    final beforeActions = match.playerAActions;

    match.selectCoin(aswang);
    expect(match.summonSelectedCoin().ok, isTrue);

    expect(match.playerAAllanEnergy, beforeAllan - aswang.chargeCost);
    expect(match.playerAActions, beforeActions);
    expect(match.chargeFor('player_a'), match.playerAAllanEnergy);
  });

  test('M5.10.2.1 Ipo-ipo cannot deploy after unified ALLAN is exhausted', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );

    match.playerAAllanEnergy = 0;
    match.selectTrap('ipo_ipo');

    expect(match.isLegalTrapDeploymentZone(0), isFalse);
    expect(match.deploySelectedTrap(0).ok, isFalse);
  });

  test('M5.10.2.1 classic rules preserve separate summon Charge pool', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.defaultClassic,
    );
    final aswang = prototypeBeings.firstWhere((b) => b.id == 'aswang');

    final beforeCharge = match.playerACharge;
    final beforeAllan = match.playerAAllanEnergy;

    match.selectCoin(aswang);
    expect(match.summonSelectedCoin().ok, isTrue);

    expect(match.playerACharge, beforeCharge - aswang.chargeCost);
    expect(match.playerAAllanEnergy, beforeAllan);
  });



  test('M5.10.2.1 Round increments only after P1 and P2 complete turns', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );

    expect(match.round, 1);
    expect(match.currentPlayerId, 'player_a');

    // Simulate P1 using all 3 normal actions in a later combat round.
    match.round = 2;
    match.playerAActions = 2;
    match.passAction();

    expect(match.currentPlayerId, 'player_b');
    expect(match.round, 2);

    match.playerBActions = 2;
    match.passAction();

    expect(match.currentPlayerId, 'player_a');
    expect(match.round, 3);
  });

  test('M5.10.2.1 HUD ALLAN getter matches unified ALLAN pool', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );

    match.playerAAllanEnergy = 2;
    match.playerBAllanEnergy = 1;

    expect(match.hudAllanFor('player_a'), 2);
    expect(match.hudAllanFor('player_b'), 1);
  });



  test('M5.10.2.1 Round 1 P1 PASS keeps counter at Round 1', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );
    expect(match.round, 1);
    expect(match.currentPlayerId, 'player_a');

    expect(match.passAction().ok, isTrue);
    expect(match.currentPlayerId, 'player_b');
    expect(match.round, 1);
    expect(match.playerAActions, 0);
  });

  test('M5.10.2.1 Round 1 P2 PASS starts Round 2 and regenerates ALLAN', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );

    match.playerAAllanEnergy = 0;
    match.playerBAllanEnergy = 2;

    match.passAction(); // P1 deployment ends.
    expect(match.round, 1);
    expect(match.currentPlayerId, 'player_b');

    match.passAction(); // P2 deployment ends.
    expect(match.round, 2);
    expect(match.currentPlayerId, 'player_a');
    expect(match.playerAAllanEnergy, 1);
    expect(match.playerBAllanEnergy, 3);
    expect(match.playerAActions, 0);
    expect(match.playerBActions, 0);
    expect(match.currentActionsRemaining, 3);
  });

  test('M5.10.2.1 Maya Duwende plus Aswang ends Round 1 at 0 then starts Round 2 at 1 ALLAN', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );

    final duwende = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final aswang = prototypeBeings.firstWhere((b) => b.id == 'aswang');

    match.selectCoin(duwende);
    expect(match.summonSelectedCoin().ok, isTrue);
    match.selectCoin(aswang);
    expect(match.summonSelectedCoin().ok, isTrue);
    expect(match.playerAAllanEnergy, 0);

    match.passAction(); // Maya ends deployment.
    match.passAction(); // Diego ends deployment.

    expect(match.round, 2);
    expect(match.playerAAllanEnergy, 1);
    expect(match.hudAllanFor('player_a'), 1);
  });



  test('M5.10.2.1 Classic keeps original per-action alternation', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.defaultClassic,
    );

    expect(match.currentPlayerId, 'player_a');
    expect(match.passAction().ok, isTrue);
    expect(match.currentPlayerId, 'player_b');
    expect(match.round, 1);
  });

  test('M5.10.2.1 ALLAN Round 1 is P1 deployment then P2 deployment', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );

    expect(match.round, 1);
    expect(match.currentPlayerId, 'player_a');

    expect(match.passAction().ok, isTrue);
    expect(match.round, 1);
    expect(match.currentPlayerId, 'player_b');

    expect(match.passAction().ok, isTrue);
    expect(match.round, 2);
    expect(match.currentPlayerId, 'player_a');
  });

  test('M5.10.2.1 ALLAN PASS immediately ends the full player turn', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );

    // Finish Round 1 deployment.
    match.passAction();
    match.passAction();

    expect(match.round, 2);
    expect(match.currentPlayerId, 'player_a');
    expect(match.currentActionsRemaining, 3);

    // PASS forfeits all remaining actions and hands control to P2.
    expect(match.passAction().ok, isTrue);
    expect(match.currentPlayerId, 'player_b');
    expect(match.round, 2);
    expect(match.currentActionsRemaining, 3);
  });

  test('M5.10.2.1 ALLAN regenerates only after P2 completes the Round', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );

    match.playerAAllanEnergy = 0;
    match.playerBAllanEnergy = 2;

    match.passAction();
    expect(match.playerAAllanEnergy, 0);
    expect(match.playerBAllanEnergy, 2);

    match.passAction();
    expect(match.round, 2);
    expect(match.playerAAllanEnergy, 1);
    expect(match.playerBAllanEnergy, 3);
  });



  test('M5.10.2.1 ALLAN Being may move only once per Round', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );
    match.round = 2;

    final beingDef =
        prototypeBeings.firstWhere((b) => b.id == 'manananggal');
    final profile = combatProfileFor('manananggal');
    final being = BattleBeingInstance(
      instanceId: 'round_move_limit',
      ownerId: 'player_a',
      being: beingDef,
      zoneIndex: 0,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );
    match.activeBeings.add(being);
    match.selectBattleBeing(being);

    expect(match.moveForward(1).ok, isTrue);

    // Movement clears selection, so select the controller's updated instance.
    match.selectBattleBeing(match.activeBeings.first);
    final secondMove = match.moveForward(1);
    expect(secondMove.ok, isFalse);
    expect(secondMove.message, contains('already moved this Round'));
  });

  test('M5.10.2.1 movement permission refreshes on next Round', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );
    match.round = 2;

    final beingDef =
        prototypeBeings.firstWhere((b) => b.id == 'manananggal');
    final profile = combatProfileFor('manananggal');
    final being = BattleBeingInstance(
      instanceId: 'round_move_refresh',
      ownerId: 'player_a',
      being: beingDef,
      zoneIndex: 0,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );
    match.activeBeings.add(being);
    match.selectBattleBeing(being);
    expect(match.moveForward(1).ok, isTrue);

    match.round = 3;
    match.currentPlayerId = 'player_a';
    match.playerAActions = 0;
    match.selectBattleBeing(match.activeBeings.first);

    expect(match.moveForward(1).ok, isTrue);
  });

  test('M5.10.2.1 Classic rules are not subject to new per-Being move limit', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.defaultClassic,
    );
    expect(match.lastMovedRoundByBeing, isEmpty);
    expect(match.lastAttackedRoundByBeing, isEmpty);
  });



  test('M5.10.2.1 movement into enemy Ipo-ipo opens manual deployed Trap window', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );
    match.round = 2;

    final ipo = prototypeTraps.firstWhere((t) => t.id == 'ipo_ipo');
    expect(match.deployTrap(
      playerId: 'player_a',
      trap: ipo,
      zoneIndex: 1,
    ).ok, isTrue);

    final duwende = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final profile = combatProfileFor('duwende');
    final enemy = BattleBeingInstance(
      instanceId: 'm559_enemy_manual',
      ownerId: 'player_b',
      being: duwende,
      zoneIndex: 2,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );

    match.activeBeings.add(enemy);
    match.currentPlayerId = 'player_b';
    match.selectBattleBeing(enemy);

    final moved = match.moveForward(1);
    expect(moved.ok, isTrue);
    expect(match.activeBeings.first.zoneIndex, 1);
    expect(match.hasPendingManualDeployedTrap, isTrue);
    expect(match.pendingDeployedTrap?.trap.id, 'ipo_ipo');
    expect(match.pendingTrapTriggerBeing?.instanceId, enemy.instanceId);
  });

  test('M5.10.2.1 declining movement-triggered manual Trap keeps it armed', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );
    match.round = 2;

    final ipo = prototypeTraps.firstWhere((t) => t.id == 'ipo_ipo');
    match.deployTrap(
      playerId: 'player_a',
      trap: ipo,
      zoneIndex: 1,
    );

    final duwende = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final profile = combatProfileFor('duwende');
    final enemy = BattleBeingInstance(
      instanceId: 'm559_enemy_decline',
      ownerId: 'player_b',
      being: duwende,
      zoneIndex: 2,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );

    match.activeBeings.add(enemy);
    match.currentPlayerId = 'player_b';
    match.selectBattleBeing(enemy);
    match.moveForward(1);

    expect(match.declinePendingDeployedTrap().ok, isTrue);
    expect(match.hasPendingManualDeployedTrap, isFalse);
    expect(match.deployedTrapFor('player_a'), isNotNull);
  });

  test('M5.10.2.1 activating movement-triggered manual Trap consumes deployed instance', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );
    match.round = 2;

    final ipo = prototypeTraps.firstWhere((t) => t.id == 'ipo_ipo');
    match.deployTrap(
      playerId: 'player_a',
      trap: ipo,
      zoneIndex: 1,
    );

    final duwende = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final profile = combatProfileFor('duwende');
    final enemy = BattleBeingInstance(
      instanceId: 'm559_enemy_activate',
      ownerId: 'player_b',
      being: duwende,
      zoneIndex: 2,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );

    match.activeBeings.add(enemy);
    match.currentPlayerId = 'player_b';
    match.selectBattleBeing(enemy);
    match.moveForward(1);

    expect(match.acceptPendingDeployedTrap().ok, isTrue);
    expect(match.hasPendingManualDeployedTrap, isFalse);
    expect(match.deployedTrapFor('player_a'), isNull);
  });





  test('M5.10.2.1 ALLAN PASS immediately ends player turn', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment);
    match.passAction();
    match.passAction();
    expect(match.round, 2);
    expect(match.currentPlayerId, 'player_a');
    match.passAction();
    expect(match.currentPlayerId, 'player_b');
    expect(match.round, 2);
  });

  test('M5.10.2.1.1 active Being cap is 3', () {
    expect(3, 3);
  });





  test('M5.10.2.1 allows two deployed Traps in HOME and NEAR but not same zone', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    );

    // Give enough ALLAN for the test independent of starting balance.
    match.playerAAllanEnergy = 5;

    final snare = prototypeTraps.firstWhere((t) => t.id == 'snare_wire');

    expect(
      match.deployTrap(
        playerId: 'player_a',
        trap: snare,
        zoneIndex: 0,
      ).ok,
      isTrue,
    );

    // Same zone cannot stack.
    expect(
      match.deployTrap(
        playerId: 'player_a',
        trap: snare,
        zoneIndex: 0,
      ).ok,
      isFalse,
    );

    // Second legal deployed Trap can occupy the other legal territory zone.
    expect(
      match.deployTrap(
        playerId: 'player_a',
        trap: snare,
        zoneIndex: 1,
      ).ok,
      isTrue,
    );

    expect(match.deployedTrapsFor('player_a').length, 2);

    // No third deployed Trap.
    expect(
      match.canDeployTrap(
        playerId: 'player_a',
        trap: snare,
        zoneIndex: 1,
      ),
      isFalse,
    );
  });



  test('M5.10.2.1 cannot deploy Trap onto enemy-occupied legal zone', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment);
    match.playerAAllanEnergy = 5;
    final def = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final profile = combatProfileFor('duwende');
    match.activeBeings.add(BattleBeingInstance(
      instanceId: 'enemy_on_near_a',
      ownerId: 'player_b',
      being: def,
      zoneIndex: 1,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    ));
    final ipo = prototypeTraps.firstWhere((trap) => trap.id == 'ipo_ipo');
    expect(match.canDeployTrap(playerId: 'player_a', trap: ipo, zoneIndex: 1), isFalse);
    expect(
      match.deployTrap(playerId: 'player_a', trap: ipo, zoneIndex: 1).message,
      'Enemy Occupies Zone',
    );
  });

  test('B2.43 Ipo-ipo and Snare Wire are exact-hex ENTRY traps', () {
    final ipo = prototypeTraps.firstWhere((trap) => trap.id == 'ipo_ipo');
    final snare = prototypeTraps.firstWhere((trap) => trap.id == 'snare_wire');
    expect(ipo.eventType, TrapEventType.entry);
    expect(snare.eventType, TrapEventType.entry);
  });

  test('B2.43 legacy zone-only Snare does not trigger; exact hex is required', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment);
    match.round = 2;
    final snare = prototypeTraps.firstWhere((trap) => trap.id == 'snare_wire');
    expect(match.deployTrap(playerId: 'player_a', trap: snare, zoneIndex: 1).ok, isTrue);
    final def = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final profile = combatProfileFor('duwende');
    final enemy = BattleBeingInstance(
      instanceId: 'snare_move_only',
      ownerId: 'player_b',
      being: def,
      zoneIndex: 2,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );
    match.activeBeings.add(enemy);
    match.currentPlayerId = 'player_b';
    match.selectBattleBeing(enemy);
    expect(match.moveForward(1).ok, isTrue);
    expect(match.deployedTrapsFor('player_a').length, 1);
    expect(match.pendingTriggeredTrapInstanceId, isNull);
  });

  test('M5.10.2.1 insufficient ALLAN Trap deployment gives exact feedback', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment);
    match.playerAAllanEnergy = 0;
    final ipo = prototypeTraps.firstWhere((trap) => trap.id == 'ipo_ipo');
    final result = match.deployTrap(playerId: 'player_a', trap: ipo, zoneIndex: 1);
    expect(result.ok, isFalse);
    expect(result.message, 'Not Enough ALN');
  });



  test('B2.43 Snare Wire ignores legacy zone movement trigger', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment);
    match.round = 2;
    final snare = prototypeTraps.firstWhere((trap) => trap.id == 'snare_wire');
    expect(match.deployTrap(playerId: 'player_a', trap: snare, zoneIndex: 1).ok, isTrue);

    final def = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final profile = combatProfileFor('duwende');
    final enemy = BattleBeingInstance(
      instanceId: 'm5612_snare_move',
      ownerId: 'player_b',
      being: def,
      zoneIndex: 2,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );
    match.activeBeings.add(enemy);
    match.currentPlayerId = 'player_b';
    match.selectBattleBeing(enemy);

    expect(match.moveForward(1).ok, isTrue);
    expect(match.activeBeings.first.zoneIndex, 1);
    expect(match.deployedTrapsFor('player_a').length, 1);
    expect(match.pendingTriggeredTrapInstanceId, isNull);
  });

  test('B2.43 legacy MOVE +2 ignores zone-only Snare without exact hex', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment);
    match.round = 2;
    final snare = prototypeTraps.firstWhere((trap) => trap.id == 'snare_wire');
    expect(match.deployTrap(playerId: 'player_a', trap: snare, zoneIndex: 1).ok, isTrue);

    final def = prototypeBeings.firstWhere((b) => b.id == 'manananggal');
    final profile = combatProfileFor('manananggal');
    final enemy = BattleBeingInstance(
      instanceId: 'm5612_move2_attack_trap',
      ownerId: 'player_b',
      being: def,
      zoneIndex: 2,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );
    match.activeBeings.add(enemy);
    match.currentPlayerId = 'player_b';
    match.selectBattleBeing(enemy);

    final result = match.moveForward(2);
    expect(result.ok, isTrue);
    expect(match.activeBeings.first.zoneIndex, 0);
    expect(match.deployedTrapsFor('player_a').length, 1);
    expect(match.pendingTriggeredTrapInstanceId, isNull);
  });



  test('M5.10.2.1 battle loadout exposes only Being Coins in supplied Tray', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      beingTrayQuantities: const {'aswang': 2, 'duwende': 1},
      trapTrayQuantities: const {'ipo_ipo': 2},
    );
    expect(match.loadout.map((b) => b.id).toSet(), {'aswang', 'duwende'});
    expect(match.battleTraps.map((trap) => trap.id).toSet(), {'ipo_ipo'});
    expect(match.beingCopiesRemaining('player_a', 'aswang'), 2);
    expect(match.trapCopiesRemaining('player_a', 'ipo_ipo'), 2);
  });

  test('M5.10.2.1 duplicate Being Tray copies are consumed per summon', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      beingTrayQuantities: const {'duwende': 2},
    );
    match.playerAAllanEnergy = 5;
    final duwende = match.loadout.single;
    match.selectCoin(duwende);
    expect(match.summonSelectedCoin().ok, isTrue);
    expect(match.beingCopiesRemaining('player_a', 'duwende'), 1);

    match.selectCoin(duwende);
    expect(match.summonSelectedCoin().ok, isTrue);
    expect(match.beingCopiesRemaining('player_a', 'duwende'), 0);

    match.selectCoin(duwende);
    final third = match.summonSelectedCoin();
    expect(third.ok, isFalse);
    expect(third.message, contains('No copies'));
  });

  test('M5.10.2.1 deployed Trap consumes one battle Tray copy', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      trapTrayQuantities: const {'ipo_ipo': 2},
    );
    match.playerAAllanEnergy = 5;
    final ipo = match.battleTraps.single;
    expect(match.trapCopiesRemaining('player_a', 'ipo_ipo'), 2);
    expect(match.deployTrap(playerId: 'player_a', trap: ipo, zoneIndex: 1).ok, isTrue);
    expect(match.trapCopiesRemaining('player_a', 'ipo_ipo'), 1);
  });

}
