import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

BattleBeingInstance unit(
  String beingId,
  String instanceId,
  String ownerId,
  int zone,
) {
  final being = prototypeBeings.firstWhere((item) => item.id == beingId);
  return BattleBeingInstance(
    instanceId: instanceId,
    ownerId: ownerId,
    being: being,
    zoneIndex: zone,
    hp: 100,
    maxHp: 100,
  );
}

void main() {
  test('IPO-M10.5 all Being types receive authoritative unique Home hexes', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
      powerTrayQuantities: const {'ipo_ipo': 1},
    )
      ..round = 2
      ..currentPlayerId = 'player_a'
      ..playerAAllanEnergy = 5;

    final beings = <BattleBeingInstance>[
      unit('aswang', 'a_aswang', 'player_a', 3),
      unit('duwende', 'a_duwende', 'player_a', 2),
      unit('sirena', 'a_sirena', 'player_a', 3),
      unit('tiyanak', 'a_tiyanak', 'player_a', 1),
      unit('tikbalang', 'b_tikbalang', 'player_b', 1),
      unit('kapre', 'b_kapre', 'player_b', 2),
      unit('manananggal', 'b_manananggal', 'player_b', 1),
    ];
    match.activeBeings.addAll(beings);

    final oldHexes = <String, int>{
      'a_aswang': 23,
      'a_duwende': 17,
      'a_sirena': 21,
      'a_tiyanak': 10,
      'b_tikbalang': 7,
      'b_kapre': 14,
      'b_manananggal': 8,
    };
    for (final entry in oldHexes.entries) {
      match.setBeingExactHex(entry.key, entry.value);
    }

    match.lastMovedRoundByBeing['a_aswang'] = match.round;

    final result = match.activateIpoIpo();
    expect(result.ok, isTrue);

    final aHexes = <int>{};
    final bHexes = <int>{};

    for (final being in match.activeBeings) {
      final expectedHome = match.homeZoneIndexFor(being.ownerId);
      expect(being.zoneIndex, expectedHome, reason: being.instanceId);

      final exactHex = match.exactHexByBeingInstance[being.instanceId];
      expect(exactHex, isNotNull, reason: being.instanceId);
      expect(exactHex! ~/ 6, expectedHome, reason: being.instanceId);

      if (being.ownerId == 'player_a') {
        expect(aHexes.add(exactHex), isTrue, reason: being.instanceId);
      } else {
        expect(bHexes.add(exactHex), isTrue, reason: being.instanceId);
      }
    }

    expect(match.lastMovedRoundByBeing['a_aswang'], match.round);
    expect(match.hasMovedThisRound('a_aswang'), isTrue);
  });

  test('IPO-M10.5 presentation and AI mirror controller exact positions', () {
    final court = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final executor = File(
      'lib/features/dula/ai/dula_ai_action_executor.dart',
    ).readAsStringSync();
    final controller = File(
      'lib/features/dula/domain/dula_match_controller.dart',
    ).readAsStringSync();

    expect(
      controller,
      contains('exactHexByBeingInstance[entry.key] = entry.value'),
    );
    expect(
      court,
      contains('if (match.courtDefinition.usesHexEngagement)'),
    );
    expect(
      court,
      contains(
        'match.exactHexByBeingInstance[being.instanceId]',
      ),
    );
    expect(
      court,
      contains('relocated[being.instanceId] = authoritativeHex'),
    );
    expect(
      executor,
      contains('final authoritativeHex ='),
    );
    expect(
      executor,
      contains(
        'match.exactHexByBeingInstance[being.instanceId]',
      ),
    );
    expect(
      executor,
      contains(
        'beingHexByInstance[being.instanceId] = authoritativeHex',
      ),
    );
    expect(
      court,
      isNot(contains('final preferred=(oldHexes[being.instanceId]??0)%6')),
    );
    expect(
      court,
      contains(
        '(_beingHexByInstance[being.instanceId] ?? home * 6) % 6',
      ),
    );
    expect(
      executor,
      isNot(
        contains('final preferred=(beingHexByInstance[being.instanceId]??0)%6'),
      ),
    );
  });
}
