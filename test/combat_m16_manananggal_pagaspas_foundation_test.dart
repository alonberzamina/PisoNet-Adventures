import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/personalized_combat_foundation.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

BattleBeingInstance unit(String id, String owner, String beingId, int hex) {
  final being = prototypeBeings.firstWhere((item) => item.id == beingId);
  final profile = combatProfileFor(beingId);
  return BattleBeingInstance(
    instanceId: id,
    ownerId: owner,
    being: being,
    zoneIndex: hex ~/ 6,
    hp: profile.maxHp,
    maxHp: profile.maxHp,
  );
}

void main() {
  test('profile exposes approved self-centered zero-damage Pagaspas', () {
    final attack = combatProfileFor('manananggal').attacks.firstWhere(
          (item) => item.id == 'manananggal_pagaspas',
        );
    expect(attack.name, 'Pagaspas');
    expect(attack.damage, 0);
    expect(attack.area.name, 'zone');
    expect(attack.playerReach, isFalse);
  });

  test('Pagaspas pushes enemies outward and clears whole overlapping effects', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
    )..round = 2;
    final origin = HexEngagementRules.globalHexAt(1, 4);
    final enemyHex = HexEngagementRules.globalHexAt(1, 5);
    final upper = unit('maya-manananggal', 'player_a', 'manananggal', origin);
    final enemy = unit('diego-aswang', 'player_b', 'aswang', enemyHex);
    match.activeBeings.addAll(<BattleBeingInstance>[upper, enemy]);
    match.setBeingExactHex(upper.instanceId, origin);
    match.setBeingExactHex(enemy.instanceId, enemyHex);
    final area = match.pagaspasAffectedHexes(upper);
    expect(area, hasLength(7));
    match.temporaryTerrainEffects.addAll(<TemporaryTerrainEffect>[
      TemporaryTerrainEffect(
        effectId: 'usok',
        kind: TemporaryTerrainKind.kapreUsok,
        sourceInstanceId: 'kapre',
        ownerId: 'player_b',
        hexes: <int>{enemyHex, HexEngagementRules.globalHexAt(0, 6)},
        expiryClock: CombatExpiryClock.roundTransition,
        remainingTicks: 2,
      ),
      TemporaryTerrainEffect(
        effectId: 'flood',
        kind: TemporaryTerrainKind.flashFloodWater,
        sourceInstanceId: 'sirena',
        ownerId: 'player_b',
        hexes: <int>{origin, HexEngagementRules.globalHexAt(2, 2)},
        expiryClock: CombatExpiryClock.roundTransition,
        remainingTicks: 2,
      ),
    ]);
    match.selectBattleBeing(upper);
    match.selectAttack(combatProfileFor('manananggal').attacks.firstWhere(
          (item) => item.id == 'manananggal_pagaspas',
        ));

    expect(match.selectedTargetHexIndex, isNull);
    expect(match.resolveSelectedAoe().ok, isTrue);
    expect(match.temporaryTerrainEffects, isEmpty);
    expect(
      HexEngagementRules.distance(
        origin,
        match.exactHexByBeingInstance[enemy.instanceId]!,
      ),
      2,
    );
    expect(match.isPagaspasOnCooldown(upper.instanceId), isTrue);
    match.round = 3;
    expect(match.isPagaspasOnCooldown(upper.instanceId), isTrue);
    match.round = 4;
    expect(match.isPagaspasOnCooldown(upper.instanceId), isFalse);
  });

  test('edge Pagaspas uses its clipped valid-Court footprint', () {
    final match = DulaMatchController(
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
    );
    final edge = HexEngagementRules.globalHexAt(0, 0);
    final upper = unit('edge-upper', 'player_a', 'manananggal', edge);
    match.activeBeings.add(upper);
    match.setBeingExactHex(upper.instanceId, edge);
    final area = match.pagaspasAffectedHexes(upper);
    expect(area, contains(edge));
    expect(area.length, lessThan(7));
    expect(area.every(HexEngagementRules.isValidHex), isTrue);
  });
}
