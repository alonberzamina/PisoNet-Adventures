import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_basic_action_reducer.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_match_sync.dart';

void main() {
  test('Local/Wi-Fi Pagaspas activates without a selected target hex', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
    )..round = 2;
    final being = prototypeBeings.firstWhere((item) => item.id == 'manananggal');
    final profile = combatProfileFor(being.id);
    final upper = BattleBeingInstance(
      instanceId: 'maya-manananggal',
      ownerId: 'player_a',
      being: being,
      zoneIndex: 1,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );
    match.activeBeings.add(upper);
    match.setBeingExactHex(
      upper.instanceId,
      HexEngagementRules.globalHexAt(1, 4),
    );

    final updated = LocalDulaBasicActionReducer.reduce(
      <String, Object?>{
        'match': DulaMatchSnapshotCodec.encode(match),
        'currentPlayerId': 'player_a',
        'turnSeconds': 180,
      },
      const LocalDulaSyncAction(
        actionId: 'pagaspas-1',
        playerId: 'player_a',
        expectedRevision: 0,
        kind: LocalDulaSyncActionKind.attackBeing,
        payload: <String, Object?>{
          'attackerInstanceId': 'maya-manananggal',
          'attackId': 'manananggal_pagaspas',
        },
      ),
    );

    expect(updated, isNotNull);
    final restored = DulaMatchSnapshotCodec.decode(
      Map<String, dynamic>.from(updated!['match']! as Map),
    );
    expect(restored.pagaspasLastUsedRoundByBeing[upper.instanceId], 2);
    expect(restored.isPagaspasOnCooldown(upper.instanceId), isTrue);
  });

  test('Court action circle executes Pagaspas immediately', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source, contains("if(attack.id=='manananggal_pagaspas'){"));
    expect(
      source,
      contains('match.resolveSelectedAoe(\n'
          '        attackerGlobalHex:match.exactHexByBeingInstance[being.instanceId],'),
    );
  });
}
