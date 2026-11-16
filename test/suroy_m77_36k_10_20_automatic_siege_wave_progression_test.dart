import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siquijor_profile.dart';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_biringan_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_definition.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_catalog.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_runtime_controller.dart';

void main() {
  const controller = SuroyStoryObjectiveRuntimeController();
  const pressureEngine = SuroyObjectivePressureEngine();
  const catalog = SuroyBook1EndgamePhaseCatalog();
  const registry = SuroyBook1StoryObjectiveRegistry();
  const holds = <SuroyBook1EndgamePhase, SuroyObjectiveDefinition>{
    SuroyBook1EndgamePhase.ch17SiquijorHoldGround: SuroyBook1EndgameSiquijorProfile.objective,
    SuroyBook1EndgamePhase.ch16DavaoArrival:
        SuroyBook1EndgameDavaoProfile.objective,
    SuroyBook1EndgamePhase.ch16DavaoHoldGround:
        SuroyBook1EndgameDavaoProfile.objective,
    SuroyBook1EndgamePhase.ch16BiringanArrival:
        SuroyBook1EndgameBiringanProfile.objective,
    SuroyBook1EndgamePhase.ch16BiringanHoldGround:
        SuroyBook1EndgameBiringanProfile.objective,
  };

  for (final definition in const <SuroyObjectiveDefinition>[
    SuroyBook1EndgameSiquijorProfile.objective,
    SuroyBook1EndgameDavaoProfile.objective,
    SuroyBook1EndgameBiringanProfile.objective,
  ]) {
    test('${definition.id}: three completed rounds emit authored waves once', () {
      var state = controller.begin(definition);
      var pressure = const SuroyObjectivePressureState();
      final profile = SuroyBook1ObjectivePressureCatalog.forObjective(
        definition.id,
      )!;
      for (var round = 1; round <= 3; round++) {
        final result = controller.completeHoldCombatRound(
          definition: definition,
          state: state,
          completedCombatRound: round,
          currentHex: definition.holdHexes.first,
        );
        expect(result.state.heldRounds, round);
        expect(result.state.round, round + 1);
        expect(result.pressureTrigger, SuroyObjectivePressureTrigger.onHoldProgress);
        expect(result.pressureSequence, round);
        final emitted = pressureEngine.resolve(
          profile: profile,
          state: pressure,
          trigger: result.pressureTrigger!,
          progressSequence: result.pressureSequence,
        );
        expect(emitted.directives, hasLength(1));
        expect(emitted.directives.single.waveId, profile.waves[round - 1].id);
        state = result.state;
        pressure = emitted.state;
        final duplicate = controller.completeHoldCombatRound(
          definition: definition,
          state: state,
          completedCombatRound: round,
          currentHex: definition.holdHexes.first,
        );
        expect(duplicate.kind, SuroyStoryObjectiveActionKind.none);
        expect(duplicate.state, same(state));
        expect(duplicate.pressureTrigger, isNull);
      }
      expect(state.status, SuroyObjectiveStatus.completed);
      expect(pressure.emittedWaveIds, profile.waves.map((wave) => wave.id).toSet());
      final later = controller.completeHoldCombatRound(
        definition: definition,
        state: state,
        completedCombatRound: 20,
        currentHex: definition.holdHexes.first,
      );
      expect(later.state, same(state));
      expect(later.pressureTrigger, isNull);
    });
  }

  test('serialized progress rejects replay and emits only the next wave', () {
    const definition = SuroyBook1EndgameDavaoProfile.objective;
    const profile = SuroyBook1EndgameDavaoProfile.pressure;
    final first = controller.completeHoldCombatRound(
      definition: definition,
      state: controller.begin(definition),
      completedCombatRound: 1,
      currentHex: definition.holdHexes.first,
    );
    final firstPressure = pressureEngine.resolve(
      profile: profile,
      state: const SuroyObjectivePressureState(),
      trigger: first.pressureTrigger!,
      progressSequence: first.pressureSequence,
    );
    final restored = SuroyBook1EndgameRuntimeStateCodec.objectiveFromJson(
      SuroyBook1EndgameRuntimeStateCodec.objectiveToJson(first.state),
    );
    final restoredPressure = SuroyBook1EndgameRuntimeStateCodec.pressureFromJson(
      SuroyBook1EndgameRuntimeStateCodec.pressureToJson(firstPressure.state),
    );
    final replay = controller.completeHoldCombatRound(
      definition: definition,
      state: restored,
      completedCombatRound: 1,
      currentHex: definition.holdHexes.first,
    );
    expect(replay.state, same(restored));
    expect(replay.pressureTrigger, isNull);
    expect(pressureEngine.resolve(
      profile: profile,
      state: restoredPressure,
      trigger: SuroyObjectivePressureTrigger.onHoldProgress,
      progressSequence: 1,
    ).directives, isEmpty);
    final next = controller.completeHoldCombatRound(
      definition: definition,
      state: restored,
      completedCombatRound: 2,
      currentHex: definition.holdHexes.first,
    );
    final nextPressure = pressureEngine.resolve(
      profile: profile,
      state: restoredPressure,
      trigger: next.pressureTrigger!,
      progressSequence: next.pressureSequence,
    );
    expect(next.state.heldRounds, 2);
    expect(nextPressure.directives.single.waveId, profile.waves[1].id);
    expect(nextPressure.state.emittedWaveIds, hasLength(2));
  });

  test('old manual progress advances once, without replaying skipped rounds', () {
    const definition = SuroyBook1EndgameDavaoProfile.objective;
    final result = controller.completeHoldCombatRound(
      definition: definition,
      state: controller.begin(definition),
      completedCombatRound: 9,
      currentHex: definition.holdHexes.first,
    );
    expect(result.state.heldRounds, 1);
    expect(result.state.round, 10);
    expect(result.pressureSequence, 1);
    final stale = controller.completeHoldCombatRound(
      definition: definition,
      state: result.state,
      completedCombatRound: 8,
      currentHex: definition.holdHexes.first,
    );
    expect(stale.state, same(result.state));
    expect(stale.pressureTrigger, isNull);
  });

  test('Wave 3 seed completes without fourth hold or pressure replay', () {
    const definition = SuroyBook1EndgameDavaoProfile.objective;
    final seeded = controller.begin(definition).copyWith(heldRounds: 3, round: 4);
    final result = controller.completeHoldCombatRound(
      definition: definition,
      state: seeded,
      completedCombatRound: 1,
      currentHex: definition.holdHexes.first,
    );
    expect(result.state.status, SuroyObjectiveStatus.completed);
    expect(result.state.heldRounds, 3);
    expect(result.state.round, 4);
    expect(result.pressureTrigger, isNull);
  });

  test('non-hold, mismatched, failed and invalid events cannot progress', () {
    const definition = SuroyBook1EndgameDavaoProfile.objective;
    final state = controller.begin(definition);
    for (final round in <int>[0, -1]) {
      expect(controller.completeHoldCombatRound(
        definition: definition,
        state: state,
        completedCombatRound: round,
        currentHex: definition.holdHexes.first,
      ).state, same(state));
    }
    expect(controller.completeHoldCombatRound(
      definition: definition,
      state: state,
      completedCombatRound: 1,
      currentHex: -1,
    ).state, same(state));
    final failed = state.copyWith(status: SuroyObjectiveStatus.failed);
    expect(controller.completeHoldCombatRound(
      definition: definition,
      state: failed,
      completedCombatRound: 1,
      currentHex: definition.holdHexes.first,
    ).state, same(failed));
    expect(controller.completeHoldCombatRound(
      definition: SuroyBook1EndgameBiringanProfile.objective,
      state: state,
      completedCombatRound: 1,
      currentHex: definition.holdHexes.first,
    ).state, same(state));
    const search = SuroyBook1StoryObjectiveRegistry.firstSearchObjective;
    final searchState = controller.begin(search);
    expect(controller.completeHoldCombatRound(
      definition: search,
      state: searchState,
      completedCombatRound: 1,
      currentHex: 15,
    ).state, same(searchState));
  });

  test('canonical binding keeps Chapter 16 and completed-state definitions', () {
    for (final entry in holds.entries) {
      final phase = catalog.definitionFor(entry.key);
      final campaign = SuroyCampaignState(
        campaignId: 'suroy_story',
        currentChapterId: phase.chapterId,
        currentStoryNodeId: 'qa_canonical_phase',
        activeCheckpointId: phase.savepointId,
      );
      final binding = registry.resolve(campaign)!;
      expect(binding.chapterId, phase.chapterId);
      expect(binding.objective, same(entry.value));
      final complete = campaign.copyWith(
        storyFlags: <String>{entry.value.storyFlagOnComplete!},
      );
      expect(registry.resolve(complete)!.objective, same(entry.value));
    }
    for (final phase in SuroyBook1EndgamePhase.values) {
      if (holds.containsKey(phase)) continue;
      expect(registry.resolve(SuroyCampaignState(
        campaignId: 'suroy_story',
        currentChapterId: SuroyBook1EndgameDavaoProfile.chapterId,
        currentStoryNodeId: SuroyBook1EndgameDavaoProfile.storyNodeId,
        activeCheckpointId: catalog.definitionFor(phase).savepointId,
      )), isNull);
    }
  });

  test('legacy objective completion keeps its existing binding behavior', () {
    const campaign = SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: SuroyBook1EndgameDavaoProfile.chapterId,
      currentStoryNodeId: SuroyBook1EndgameDavaoProfile.storyNodeId,
    );
    expect(registry.resolve(campaign)!.objective,
        same(SuroyBook1EndgameDavaoProfile.objective));
    expect(registry.resolve(campaign.copyWith(storyFlags: const <String>{
      SuroyBook1EndgameDavaoProfile.completeFlag,
    })), isNull);
  });

  final screen = File(
    'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
  ).readAsStringSync();
  String block(String start, String end) {
    final from = screen.indexOf(start);
    final to = screen.indexOf(end, from + 1);
    expect(from, greaterThanOrEqualTo(0));
    expect(to, greaterThan(from));
    return screen.substring(from, to);
  }

  test('actual end-turn callback routes through the guarded automatic hook', () {
    final end = block('void _endPlayerPhase()',
        'Future<void> _holdEndgameObjectivePosition');
    expect(end, contains('_canonicalDavaoPendingCommits > 0'));
    expect(end, contains('_canonicalDavaoAttackCommitInProgress'));
    expect(end, contains('_automaticSiegeRoundInProgress'));
    expect(
      RegExp(
        r'if \(_usesAutomaticSiegeHold \|\|\s*'
        r'_usesDavaoBossRound \|\|\s*'
        r'_usesBiringanBossRound \|\|\s*'
        r'_usesSiquijorSirenaBossRound\)',
      ).hasMatch(end),
      isTrue,
    );
    expect(end.indexOf('_completeAutomaticSiegeRound();'),
        lessThan(end.indexOf('_advanceEmptyGabaRound();')));
    final hud = block('SuroyHudObjective? _endgameHudObjective(',
        'String? _pixelPartyRuntimeId(');
    expect(RegExp(r'definition.kind == SuroyObjectiveKind.holdGround\s*&&'
        r'\s*!_isAuthoredSiegeHoldObjective').hasMatch(hud), isTrue);
    final manual = block('Future<void> _holdEndgameObjectivePosition',
        'String _endgameObjectiveProgressLabel');
    expect(manual, contains('if (_isAuthoredSiegeHoldObjective) return;'));
  });

  test('round owner settles combat and waves before one party-first save', () {
    final round = block('Future<void> _completeAutomaticSiegeRound()',
        '// M77.36K.10.20 END:');
    expect(round, contains('_advanceEmptyGabaRound();'));
    expect(round, contains('_runGabaTurn();'));
    expect(round, contains('_combatTurn.round <= completedCombatRound'));
    expect(round, contains('final result = _playerParty.activeBeings.isEmpty'));
    expect(round.indexOf('_runGabaTurn();'),
        lessThan(round.indexOf('.completeHoldCombatRound(')));
    expect(round.indexOf('.completeHoldCombatRound('),
        lessThan(round.indexOf('_applyObjectivePressure(result);')));
    final holdPressure = round.indexOf('_applyObjectivePressure(result);');
    final holdSave = round.indexOf('await _saveCanonicalDavaoPartyAndRuntime()', holdPressure);
    expect(holdPressure, isNonNegative);
    expect(holdSave, greaterThan(holdPressure));
    expect(holdSave, lessThan(round.indexOf('await _commitObjectiveCompletion();')));
    expect(round, contains('if (!saved || !mounted) return;'));
    expect(round, contains('finally {'));
    expect(round, isNot(contains('_savePlayerParty(')));
    expect(RegExp(r'!\(_automaticSiegeRoundInProgress && '
        r'_canSaveCanonicalDavaoRuntime\)').allMatches(screen), hasLength(2));
    final save = block('Future<bool> _saveCanonicalDavaoPartyAndRuntime()',
        '// M77.36K.10.15 END:');
    expect(save, contains('final saved = await _saveCanonicalDavaoRuntime();'));
    expect(save.indexOf('final saved = await _saveCanonicalDavaoRuntime();'),
        lessThan(save.indexOf('_canonicalDavaoPendingCommits--;')));
  });

  test('loading and player attacks never auto-advance hold rounds', () {
    final load = block('Future<void> _load()',
        'SuroyBook1EndgameAuthoredRuntimeSeed? _authoredRuntimeSeedForQaPreset');
    expect(load, isNot(contains('completeHoldCombatRound')));
    expect(load, contains('if (_isAuthoredSiegeHoldObjective &&'));
    expect(load, contains('_campaign?.storyFlags.contains(completeFlag)'));
    expect(load, contains('heldRounds: objective.holdRounds'));
    expect(load, isNot(contains('_applyObjectivePressure(')));
    expect(block('void _loadCanonicalPhaseQaPreset()',
        'void _loadChapter16SiquijorQaPreset()'),
        isNot(contains('completeHoldCombatRound')));
    expect(block('Future<void> _commitCompletedCanonicalDavaoPlayerAttack(',
        '// M77.36K.10.18 END:'), isNot(contains('completeHoldCombatRound')));
    final eligibility = block('bool get _usesAutomaticSiegeHold',
        'Future<void> _completeAutomaticSiegeRound');
    expect(eligibility, contains('!seed.bossRevealed'));
    expect(eligibility, contains('resolution.phaseDefinition.mapId == widget.mapId'));
    expect(eligibility, contains('_pveState.activeBook1Bosses.isNotEmpty'));
  });
}
