import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  test('Flash Flood first action enables immediate connected Water Travel', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
    )..round = 2;
    final origin = HexEngagementRules.globalHexAt(1, 3);
    final floodCenter = HexEngagementRules.globalHexAt(1, 4);
    final sirenaProfile = combatProfileFor('sirena');
    final sirena = BattleBeingInstance(
      instanceId: 'maya-sirena',
      ownerId: 'player_a',
      being: prototypeBeings.firstWhere((being) => being.id == 'sirena'),
      zoneIndex: origin ~/ 6,
      hp: sirenaProfile.maxHp,
      maxHp: sirenaProfile.maxHp,
    );
    match.activeBeings.add(sirena);
    match.setBeingExactHex(sirena.instanceId, origin);
    match.selectBattleBeing(sirena);
    match.selectAttack(sirenaProfile.attacks.firstWhere(
      (attack) => attack.id == 'sirena_water_lash',
    ));
    match.selectTargetHex(floodCenter);

    final actionsBeforeFlood = match.currentActionsRemaining;
    expect(actionsBeforeFlood, greaterThan(1));
    expect(match.resolveSelectedAoe(attackerGlobalHex: origin).ok, isTrue);
    expect(match.currentActionsRemaining, actionsBeforeFlood - 1);
    expect(match.currentPlayerId, 'player_a');
    expect(match.hasMovedThisRound(sirena.instanceId), isFalse);
    expect(match.temporaryWaterHexes, contains(origin));
    expect(match.isSirenaWaterTravelActive(sirena), isTrue);

    final occupied = <int>{};
    final legal = HexEngagementRules.legalMovementHexes(
      beingId: 'sirena',
      origin: match.exactHexByBeingInstance[sirena.instanceId]!,
      baseMove: sirenaProfile.move,
      newlySummoned: false,
      occupiedHexes: occupied,
      enemyHexes: const <int>{},
      temporaryWaterAffinity: match.temporaryWaterHexes.contains(origin),
      temporaryWaterHexes: match.temporaryWaterHexes,
    );
    final destination = legal.firstWhere(
      (hex) => HexEngagementRules.distance(origin, hex) > sirenaProfile.move,
    );

    match.selectBattleBeing(sirena);
    final move = match.moveSelectedToExactHexZone(
      destinationZone: destination ~/ 6,
      steps: HexEngagementRules.distance(origin, destination),
      destinationHex: destination,
    );
    expect(move.ok, isTrue);
    expect(match.exactHexByBeingInstance[sirena.instanceId], destination);
  });

  test('Court movement uses authoritative positions after terrain actions', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(
      source,
      contains('match.exactHexByBeingInstance[being.instanceId] ??'),
    );
    expect(
      source,
      contains('match.exactHexByBeingInstance[other.instanceId]'),
    );
  });
}
