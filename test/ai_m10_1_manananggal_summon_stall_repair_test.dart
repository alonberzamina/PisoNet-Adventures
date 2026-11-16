
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action_executor.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

String _section(String source, String start, String end) {
  final startIndex = source.indexOf(start);
  expect(startIndex, greaterThanOrEqualTo(0), reason: 'Missing start anchor: $start');
  final endIndex = source.indexOf(end, startIndex + start.length);
  expect(endIndex, greaterThan(startIndex), reason: 'Missing end anchor: $end');
  return source.substring(startIndex, endIndex);
}

void main() {
  test('AI-M10.1 Manananggal AI summon publishes both split body hexes', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
      beingTrayQuantities: const <String, int>{'manananggal': 1},
    )..playerAAllanEnergy = 5;

    // Mirror the already-approved live split-summon test geometry so this
    // regression verifies the AI executor rather than inventing a new setup.
    final destinationHex = HexEngagementRules.globalHexAt(1, 1);
    final hexes = <String, int>{};

    final action = DulaAiAction(
      kind: DulaAiActionKind.summon,
      beingId: 'manananggal',
      destinationZone: destinationHex ~/ 6,
      globalHex: destinationHex,
    );

    final result = const DulaAiActionExecutor().execute(
      match: match,
      aiPlayerId: 'player_a',
      expectedTurnSequence: match.turnSequence,
      action: action,
      beingHexByInstance: hexes,
    );

    expect(result.ok, isTrue, reason: result.message);
    expect(match.activeBeings, hasLength(2));

    final split = match.manananggalSplitBodies.values.single;

    expect(hexes.keys, contains(split.upperInstanceId));
    expect(hexes.keys, contains(split.lowerInstanceId));

    expect(
      hexes[split.upperInstanceId],
      match.exactHexByBeingInstance[split.upperInstanceId],
    );
    expect(
      hexes[split.lowerInstanceId],
      match.exactHexByBeingInstance[split.lowerInstanceId],
    );

    expect(result.spawnedInstanceId, split.upperInstanceId);
    expect(match.isManananggalLowerBody(result.spawnedInstanceId!), isFalse);
  });

  test('AI-M10.1 Court recovers stale and null AI decisions', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    final nullDecision = _section(
      source,
      'if(decision==null){',
      'final dramaticIpo=',
    );

    expect(nullDecision, contains('_aiDecisionInFlight=false;'));
    expect(nullDecision, contains('setState(()=>_aiStatusText=null);'));
    expect(
      nullDecision,
      contains(
        '_scheduleAiTurn(delay:const Duration(milliseconds:250));',
      ),
    );
    expect(nullDecision, contains('return;'));

    final failedExecution = _section(
      source,
      'if(!result.ok){',
      '_playAiActionAudio(decision.action);',
    );

    expect(failedExecution, contains('setState(()=>_aiStatusText=null);'));
    expect(
      failedExecution,
      contains(
        '_scheduleAiTurn(delay:const Duration(milliseconds:250));',
      ),
    );
    expect(failedExecution, contains('return;'));
    expect(
      failedExecution,
      isNot(contains('if(!result.stale)_scheduleAiTurn(')),
    );
  });

  test('AI-M10.1 executor publishes every new split summon figure', () {
    final source = File(
      'lib/features/dula/ai/dula_ai_action_executor.dart',
    ).readAsStringSync();

    final summonSection = _section(
      source,
      'case DulaAiActionKind.summon:',
      'case DulaAiActionKind.move:',
    );

    expect(summonSection, contains('final spawnedBeings = match.activeBeings'));
    expect(
      summonSection,
      contains('!beforeAlive.contains(item.instanceId)'),
    );
    expect(
      summonSection,
      contains('!match.isManananggalLowerBody(spawned.instanceId)'),
    );
    expect(
      summonSection,
      contains('for (final spawned in spawnedBeings)'),
    );
    expect(
      summonSection,
      contains('match.exactHexByBeingInstance[spawned.instanceId]'),
    );
    expect(
      summonSection,
      contains('beingHexByInstance[spawned.instanceId] = authoritativeHex;'),
    );
    expect(
      summonSection,
      isNot(contains('match.activeBeings.lastWhere(')),
    );
  });
}
