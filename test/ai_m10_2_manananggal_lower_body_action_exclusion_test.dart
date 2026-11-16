
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_legal_action_enumerator.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  test('AI-M10.2 legal movement never uses Manananggal Lower Body as actor', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
      beingTrayQuantities: const <String, int>{'manananggal': 1},
    )..playerAAllanEnergy = 5;

    final being =
        prototypeBeings.firstWhere((item) => item.id == 'manananggal');
    final lowerDestination = HexEngagementRules.globalHexAt(1, 1);

    match.selectCoin(being);
    expect(
      match.summonSelectedCoin(destinationHex: lowerDestination).ok,
      isTrue,
    );

    final split = match.manananggalSplitBodies.values.single;
    final hexes = <String, int>{
      for (final entry in match.exactHexByBeingInstance.entries)
        entry.key: entry.value,
    };

    final legal = const DulaLegalActionEnumerator().enumerate(
      match: match,
      playerId: 'player_a',
      occupiedHexes: hexes.values.toSet(),
      courtHexes: List<int>.generate(30, (index) => index),
      beingHexByInstance: hexes,
    );

    final lowerBodyCommands = legal.where(
      (action) =>
          action.actorInstanceId == split.lowerInstanceId &&
          (action.kind == DulaAiActionKind.move ||
              action.kind == DulaAiActionKind.attackBeing ||
              action.kind == DulaAiActionKind.attackZone ||
              action.kind == DulaAiActionKind.attackPlayer),
    );

    expect(
      lowerBodyCommands,
      isEmpty,
      reason:
          'The stationary Manananggal Lower Body must never enter the AI '
          'MOVE/ATTACK candidate set.',
    );

    expect(
      legal.where(
        (action) =>
            action.kind == DulaAiActionKind.move &&
            action.actorInstanceId == split.lowerInstanceId,
      ),
      isEmpty,
    );
  });

  test('AI-M10.2 movement enumerator has explicit Lower Body exclusion', () {
    final source = File(
      'lib/features/dula/ai/dula_legal_action_enumerator.dart',
    ).readAsStringSync();

    final start = source.indexOf('void _addMoves(');
    final end = source.indexOf('void _addAttacks(', start);
    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));

    final moves = source.substring(start, end);

    expect(
      moves,
      contains('match.isManananggalLowerBody(being.instanceId)'),
    );
    expect(
      moves.indexOf('match.isManananggalLowerBody(being.instanceId)'),
      lessThan(moves.indexOf('final profile = combatProfileFor(being.being.id)')),
      reason:
          'Lower Body exclusion must happen before move-profile/range generation.',
    );
  });

  test('AI-M10.2 attack path still excludes Manananggal Lower Body', () {
    final source = File(
      'lib/features/dula/ai/dula_legal_action_enumerator.dart',
    ).readAsStringSync();

    final start = source.indexOf('void _addAttacks(');
    expect(start, greaterThanOrEqualTo(0));
    final attacks = source.substring(start);

    expect(
      attacks,
      contains('match.isManananggalLowerBody(attacker.instanceId)'),
    );
  });
}
