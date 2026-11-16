import 'kaptan_endgame_definition.dart';
import 'legendary_manifestation.dart';
import 'suroy_campaign_state.dart';
import 'suroy_climax_encounter.dart';
import 'suroy_encounter_state.dart';
import 'suroy_manifestation.dart';
import 'suroy_post_battle_story.dart';
import 'tribute_summon.dart';
import 'tribute_transaction.dart';

/// Stable IDs used by the first Suroy endgame prototype.
abstract final class SuroyEndgamePrototypeIds {
  static const String campaignId = 'suroy_story';
  static const String chapterId = 'chapter_18';
  static const String storyNodeId = 'tribute_choice';
  static const String checkpointId = 'endgame_pre_tribute';
  static const String encounterId = 'leviathan_endgame';
  static const String courtId = 'court_endgame_prototype';
  static const String locationId = 'leviathan_climax';
  static const String tributeReadyFlag = 'kaptan_tribute_ready';
  static const String goldCoinItemId = 'gold_coin_kaptan';

  static const String aswangInstanceId = 'endgame_aswang_01';
  static const String tikbalangInstanceId = 'endgame_tikbalang_01';
  static const String duwendeInstanceId = 'endgame_duwende_01';
}

const SuroyBeingIdentity _aswangIdentity = SuroyBeingIdentity(
  beingId: 'aswang',
  manifestationIdentityId: 'aswang_story_manifestation',
  gameplayIdentityId: 'aswang_suroy_gameplay',
  storyIdentityId: 'story_aswang',
);

const SuroyBeingIdentity _tikbalangIdentity = SuroyBeingIdentity(
  beingId: 'tikbalang',
  manifestationIdentityId: 'tikbalang_story_manifestation',
  gameplayIdentityId: 'tikbalang_suroy_gameplay',
  storyIdentityId: 'story_tikbalang',
);

const SuroyBeingIdentity _duwendeIdentity = SuroyBeingIdentity(
  beingId: 'duwende',
  manifestationIdentityId: 'duwende_story_manifestation',
  gameplayIdentityId: 'duwende_suroy_gameplay',
  storyIdentityId: 'story_duwende',
);

/// Generic Tribute definition used by the prototype.
///
/// The transaction/evaluator remain generic; KAPTAN-specific facts live only
/// in this data definition and in the M3 legendary manifestation definition.
const suroyEndgameKaptanTributeDefinition = TributeSummonDefinition(
  id: 'kaptan_endgame_tribute',
  resultIdentity: kaptanEndgameIdentity,
  requirements: <TributeRequirement>[
    ActiveTributeCountRequirement(id: 'tribute_count_3', minimum: 3),
    SpecificBeingTributeRequirement(id: 'tribute_aswang', beingId: 'aswang'),
    SpecificBeingTributeRequirement(
      id: 'tribute_tikbalang',
      beingId: 'tikbalang',
    ),
    SpecificBeingTributeRequirement(id: 'tribute_duwende', beingId: 'duwende'),
    StoryFlagRequirement(
      id: 'tribute_story_ready',
      flagId: SuroyEndgamePrototypeIds.tributeReadyFlag,
    ),
    LocationRequirement(
      id: 'tribute_location',
      locationId: SuroyEndgamePrototypeIds.locationId,
    ),
    ItemRequirement(
      id: 'tribute_gold_coin',
      itemId: SuroyEndgamePrototypeIds.goldCoinItemId,
    ),
  ],
);

/// Immutable checkpoint containing persistent campaign state plus ephemeral
/// encounter state. Snapshot creation performs collection copies so reset is
/// independent of any list/set object supplied by the caller.
class SuroyEndgameCheckpoint {
  SuroyEndgameCheckpoint({
    required this.id,
    required SuroyCampaignState campaign,
    required SuroyEncounterState encounter,
  })  : campaign = _copyCampaign(campaign),
        encounter = _copyEncounter(encounter);

  final String id;
  final SuroyCampaignState campaign;
  final SuroyEncounterState encounter;

  SuroyCampaignState restoreCampaign() => _copyCampaign(campaign);

  SuroyEncounterState restoreEncounter() => _copyEncounter(encounter);
}

/// Read-only view of the current domain prototype state.
class SuroyEndgamePrototypeState {
  const SuroyEndgamePrototypeState({
    required this.campaign,
    required this.encounter,
    required this.checkpointId,
    this.tribute,
    this.legendarySession,
    this.currentLegendaryCue,
    this.climaxSession,
  });

  final SuroyCampaignState campaign;
  final SuroyEncounterState encounter;
  final String checkpointId;
  final TributeTransaction? tribute;
  final LegendaryManifestationSession? legendarySession;
  final LegendaryPresentationCue? currentLegendaryCue;
  final SuroyClimaxSession? climaxSession;
}

class SuroyEndgamePrototypeFailure {
  const SuroyEndgamePrototypeFailure({
    required this.code,
    required this.message,
  });

  final String code;
  final String message;
}

class SuroyEndgamePrototypeOutcome {
  const SuroyEndgamePrototypeOutcome({
    required this.state,
    this.failure,
  });

  final SuroyEndgamePrototypeState state;
  final SuroyEndgamePrototypeFailure? failure;

  bool get succeeded => failure == null;
}

/// Domain-only end-to-end coordinator for the first Suroy endgame prototype.
///
/// It deliberately owns no widgets, timers, camera, audio, animation runtime,
/// Court renderer, Dula controller, AI controller, networking, or persistence.
/// Those layers can drive this deterministic state machine later.
class SuroyEndgamePrototypeOrchestrator {
  SuroyEndgamePrototypeOrchestrator._({
    required SuroyEndgameCheckpoint checkpoint,
    required this._tributeService,
    required this._legendaryService,
    required this._climaxService,
    required this._postBattleStoryService,
  })  : _checkpoint = checkpoint,
        _campaign = checkpoint.restoreCampaign(),
        _encounter = checkpoint.restoreEncounter();

  factory SuroyEndgamePrototypeOrchestrator.restore({
    required SuroyEndgameCheckpoint checkpoint,
    TributeTransactionService tributeService = const TributeTransactionService(),
    LegendaryManifestationService legendaryService =
        const LegendaryManifestationService(),
    SuroyClimaxEncounterService climaxService =
        const SuroyClimaxEncounterService(),
    SuroyPostBattleStoryService postBattleStoryService =
        const SuroyPostBattleStoryService(),
  }) =>
      SuroyEndgamePrototypeOrchestrator._(
        checkpoint: checkpoint,
        tributeService: tributeService,
        legendaryService: legendaryService,
        climaxService: climaxService,
        postBattleStoryService: postBattleStoryService,
      );
  factory SuroyEndgamePrototypeOrchestrator.create({
    TributeTransactionService tributeService = const TributeTransactionService(),
    LegendaryManifestationService legendaryService =
        const LegendaryManifestationService(),
    SuroyClimaxEncounterService climaxService =
        const SuroyClimaxEncounterService(),
    SuroyPostBattleStoryService postBattleStoryService =
        const SuroyPostBattleStoryService(),
  }) {
    final checkpoint = SuroyEndgameCheckpoint(
      id: SuroyEndgamePrototypeIds.checkpointId,
      campaign: _prototypeCampaign(),
      encounter: _prototypeEncounter(),
    );
    return SuroyEndgamePrototypeOrchestrator._(
      checkpoint: checkpoint,
      tributeService: tributeService,
      legendaryService: legendaryService,
      climaxService: climaxService,
      postBattleStoryService: postBattleStoryService,
    );
  }

  final SuroyEndgameCheckpoint _checkpoint;
  final TributeTransactionService _tributeService;
  final LegendaryManifestationService _legendaryService;
  final SuroyClimaxEncounterService _climaxService;
  final SuroyPostBattleStoryService _postBattleStoryService;

  late SuroyCampaignState _campaign;
  late SuroyEncounterState _encounter;
  TributeTransaction? _tribute;
  LegendaryManifestationSession? _legendarySession;
  LegendaryPresentationCue? _currentLegendaryCue;
  SuroyClimaxSession? _climaxSession;

  SuroyEndgamePrototypeState get state => SuroyEndgamePrototypeState(
        campaign: _campaign,
        encounter: _encounter,
        checkpointId: _checkpoint.id,
        tribute: _tribute,
        legendarySession: _legendarySession,
        currentLegendaryCue: _currentLegendaryCue,
        climaxSession: _climaxSession,
      );

  TributeEligibility get tributeEligibility => const TributeSummonEvaluator().evaluate(
        definition: suroyEndgameKaptanTributeDefinition,
        campaign: _campaign,
        encounter: _encounter,
      );

  SuroyEndgamePrototypeOutcome prepareTribute() {
    if (_tribute != null) {
      return _fail('tribute_already_prepared', 'A Tribute transaction already exists.');
    }
    if (_encounter.phase != SuroyEncounterPhase.tributeAvailable) {
      return _fail('wrong_phase', 'Encounter is not ready to prepare Tribute.');
    }

    final result = _tributeService.prepare(
      definition: suroyEndgameKaptanTributeDefinition,
      campaign: _campaign,
      encounter: _encounter,
      participantInstanceIds: const <String>[
        SuroyEndgamePrototypeIds.aswangInstanceId,
        SuroyEndgamePrototypeIds.tikbalangInstanceId,
        SuroyEndgamePrototypeIds.duwendeInstanceId,
      ],
    );
    if (!result.succeeded) {
      return _fail(
        result.failures.first.code,
        result.failures.map((failure) => failure.message).join(' | '),
      );
    }

    _tribute = result.transaction;
    return SuroyEndgamePrototypeOutcome(state: state);
  }

  SuroyEndgamePrototypeOutcome startTributeTransition() {
    final tribute = _tribute;
    if (tribute == null) {
      return _fail('tribute_not_prepared', 'Prepare Tribute before starting its transition.');
    }
    final result = _tributeService.startTransition(
      transaction: tribute,
      encounter: _encounter,
    );
    if (!result.succeeded) {
      return _fail(result.failures.first.code, result.failures.first.message);
    }

    _encounter = result.encounter;
    _tribute = result.transaction;
    return SuroyEndgamePrototypeOutcome(state: state);
  }

  SuroyEndgamePrototypeOutcome commitTribute() {
    final tribute = _tribute;
    if (tribute == null) {
      return _fail('tribute_not_prepared', 'Prepare Tribute before committing it.');
    }
    final result = _tributeService.commit(
      transaction: tribute,
      encounter: _encounter,
    );
    if (!result.succeeded) {
      return _fail(result.failures.first.code, result.failures.first.message);
    }

    _encounter = result.encounter;
    _tribute = result.transaction;
    return SuroyEndgamePrototypeOutcome(state: state);
  }

  SuroyEndgamePrototypeOutcome abortTribute() {
    final tribute = _tribute;
    if (tribute == null) {
      return _fail('tribute_not_prepared', 'There is no Tribute transaction to abort.');
    }
    final result = _tributeService.abort(
      transaction: tribute,
      encounter: _encounter,
    );
    if (!result.succeeded) {
      return _fail(result.failures.first.code, result.failures.first.message);
    }

    _encounter = result.encounter;
    _tribute = null;
    return SuroyEndgamePrototypeOutcome(state: state);
  }

  SuroyEndgamePrototypeOutcome beginLegendaryManifestation() {
    final tribute = _tribute;
    if (tribute == null) {
      return _fail('tribute_missing', 'Committed Tribute is required for KAPTAN manifestation.');
    }
    if (_legendarySession != null) {
      return _fail(
        'legendary_already_started',
        'Legendary manifestation has already started.',
      );
    }

    final result = _legendaryService.begin(
      definition: kaptanEndgameManifestationDefinition,
      tribute: tribute,
      encounter: _encounter,
    );
    if (!result.succeeded) {
      return _fail(result.failures.first.code, result.failures.first.message);
    }

    _encounter = result.encounter;
    _legendarySession = result.session;
    _currentLegendaryCue = result.cue;
    return SuroyEndgamePrototypeOutcome(state: state);
  }

  SuroyEndgamePrototypeOutcome advanceLegendaryManifestation() {
    final session = _legendarySession;
    if (session == null) {
      return _fail(
        'legendary_not_started',
        'Begin legendary manifestation before advancing it.',
      );
    }
    if (session.stage == LegendaryManifestationStage.complete) {
      return _fail('legendary_complete', 'Legendary manifestation is already complete.');
    }

    final result = _legendaryService.advance(
      definition: kaptanEndgameManifestationDefinition,
      session: session,
      encounter: _encounter,
    );
    if (!result.succeeded) {
      return _fail(result.failures.first.code, result.failures.first.message);
    }

    _encounter = result.encounter;
    _legendarySession = result.session;
    _currentLegendaryCue = result.cue;
    return SuroyEndgamePrototypeOutcome(state: state);
  }

  /// Begins the richer M5 combat-facing climax contract in parallel with the
  /// legacy M4 resolveClimax shortcut.
  SuroyEndgamePrototypeOutcome beginClimaxEncounter() {
    if (_climaxSession != null) {
      return _fail('climax_already_started', 'Climax encounter has already started.');
    }

    final result = _climaxService.begin(
      definition: kaptanLeviathanClimaxDefinition,
      encounter: _encounter,
    );
    if (!result.succeeded) {
      return _fail(result.failures.first.code, result.failures.first.message);
    }

    _encounter = result.encounter;
    _climaxSession = result.session;
    return SuroyEndgamePrototypeOutcome(state: state);
  }

  /// Resolves the M5 climax into post-battle state. Campaign/post-story commit
  /// remains a later milestone; M4's legacy resolveClimax remains unchanged.
  SuroyEndgamePrototypeOutcome resolveClimaxEncounter(
    SuroyClimaxResultKind resultKind,
  ) {
    final session = _climaxSession;
    if (session == null) {
      return _fail('climax_not_started', 'Begin the climax encounter before resolving it.');
    }

    final result = _climaxService.resolve(
      definition: kaptanLeviathanClimaxDefinition,
      session: session,
      encounter: _encounter,
      resultKind: resultKind,
    );
    if (!result.succeeded) {
      return _fail(result.failures.first.code, result.failures.first.message);
    }

    _encounter = result.encounter;
    _climaxSession = result.session;
    return SuroyEndgamePrototypeOutcome(state: state);
  }

  /// Commits the richer M5 post-battle result into Story Mode progression.
  /// Victory advances to Chapter 20; failure stays replayable from checkpoint.
  SuroyEndgamePrototypeOutcome commitPostBattleStory() {
    final session = _climaxSession;
    if (session == null) {
      return _fail(
        'climax_result_missing',
        'Resolve the M5 climax before committing post-battle story state.',
      );
    }

    final result = _postBattleStoryService.commitClimaxResult(
      definition: suroyEndgamePostBattleStoryDefinition,
      campaign: _campaign,
      encounter: _encounter,
      climaxSession: session,
    );
    if (!result.succeeded) {
      return _fail(result.failures.first.code, result.failures.first.message);
    }

    _campaign = result.campaign;
    _encounter = result.encounter;
    return SuroyEndgamePrototypeOutcome(state: state);
  }

  /// Completes Chapter 20 after a committed victory. This is the only M6
  /// transition that marks Story Mode complete, enables Epilogue readiness,
  /// unlocks Free Suroy, and clears the endgame checkpoint.
  SuroyEndgamePrototypeOutcome completeVictoryAftermath() {
    final result = _postBattleStoryService.completeVictoryAftermath(
      definition: suroyEndgamePostBattleStoryDefinition,
      campaign: _campaign,
      encounter: _encounter,
    );
    if (!result.succeeded) {
      return _fail(result.failures.first.code, result.failures.first.message);
    }

    _campaign = result.campaign;
    _encounter = result.encounter;
    return SuroyEndgamePrototypeOutcome(state: state);
  }

  /// Records the prototype climax result after a future combat/presentation
  /// layer has determined the outcome. M4 intentionally does not simulate the
  /// Leviathan fight itself.
  SuroyEndgamePrototypeOutcome resolveClimax(String resultId) {
    if (_encounter.phase != SuroyEncounterPhase.climax) {
      return _fail('climax_not_ready', 'KAPTAN must manifest before resolving the climax.');
    }
    if (resultId.trim().isEmpty) {
      return _fail('empty_result', 'Endgame result ID must not be empty.');
    }

    final flags = Set<String>.of(_campaign.storyFlags)..add('endgame_resolved');
    _campaign = _campaign.copyWith(
      storyFlags: flags,
      endgameResult: resultId,
    );
    _encounter = _encounter.copyWith(
      phase: SuroyEncounterPhase.resolved,
      completed: true,
      result: resultId,
    );
    _currentLegendaryCue = null;
    _climaxSession = null;
    return SuroyEndgamePrototypeOutcome(state: state);
  }

  /// Restores the exact pre-Tribute prototype checkpoint and clears all
  /// in-progress transaction/presentation state.
  SuroyEndgamePrototypeOutcome resetToCheckpoint() {
    _campaign = _checkpoint.restoreCampaign();
    _encounter = _checkpoint.restoreEncounter();
    _tribute = null;
    _legendarySession = null;
    _currentLegendaryCue = null;
    _climaxSession = null;
    return SuroyEndgamePrototypeOutcome(state: state);
  }

  /// Replay uses the same authoritative checkpoint as reset in M4.
  SuroyEndgamePrototypeOutcome replay() => resetToCheckpoint();

  SuroyEndgamePrototypeOutcome _fail(String code, String message) =>
      SuroyEndgamePrototypeOutcome(
        state: state,
        failure: SuroyEndgamePrototypeFailure(code: code, message: message),
      );
}

SuroyCampaignState _prototypeCampaign() => const SuroyCampaignState(
      campaignId: SuroyEndgamePrototypeIds.campaignId,
      currentChapterId: SuroyEndgamePrototypeIds.chapterId,
      currentStoryNodeId: SuroyEndgamePrototypeIds.storyNodeId,
      storyFlags: <String>{SuroyEndgamePrototypeIds.tributeReadyFlag},
      inventoryItemIds: <String>{SuroyEndgamePrototypeIds.goldCoinItemId},
      activeCheckpointId: SuroyEndgamePrototypeIds.checkpointId,
    );

SuroyEncounterState _prototypeEncounter() => const SuroyEncounterState(
      encounterId: SuroyEndgamePrototypeIds.encounterId,
      courtId: SuroyEndgamePrototypeIds.courtId,
      locationId: SuroyEndgamePrototypeIds.locationId,
      phase: SuroyEncounterPhase.tributeAvailable,
      manifestations: <SuroyManifestation>[
        SuroyManifestation(
          instanceId: SuroyEndgamePrototypeIds.aswangInstanceId,
          identity: _aswangIdentity,
          state: SuroyManifestationState.battleActive,
          currentHex: 7,
          sourceCoinId: 'coin_aswang_story',
        ),
        SuroyManifestation(
          instanceId: SuroyEndgamePrototypeIds.tikbalangInstanceId,
          identity: _tikbalangIdentity,
          state: SuroyManifestationState.battleActive,
          currentHex: 14,
          sourceCoinId: 'coin_tikbalang_story',
        ),
        SuroyManifestation(
          instanceId: SuroyEndgamePrototypeIds.duwendeInstanceId,
          identity: _duwendeIdentity,
          state: SuroyManifestationState.battleActive,
          currentHex: 21,
          sourceCoinId: 'coin_duwende_story',
        ),
      ],
      availableItemIds: <String>{SuroyEndgamePrototypeIds.goldCoinItemId},
    );

SuroyCampaignState _copyCampaign(SuroyCampaignState source) =>
    SuroyCampaignState(
      campaignId: source.campaignId,
      currentChapterId: source.currentChapterId,
      currentStoryNodeId: source.currentStoryNodeId,
      completedStoryNodeIds: Set<String>.of(source.completedStoryNodeIds),
      storyFlags: Set<String>.of(source.storyFlags),
      unlockedCourtIds: Set<String>.of(source.unlockedCourtIds),
      inventoryItemIds: Set<String>.of(source.inventoryItemIds),
      consumedCoinIds: Set<String>.of(source.consumedCoinIds),
      freeSuroyUnlocked: source.freeSuroyUnlocked,
      campaignCompleted: source.campaignCompleted,
      epilogueReady: source.epilogueReady,
      activeCheckpointId: source.activeCheckpointId,
      endgameResult: source.endgameResult,
    );

SuroyEncounterState _copyEncounter(SuroyEncounterState source) =>
    SuroyEncounterState(
      encounterId: source.encounterId,
      courtId: source.courtId,
      locationId: source.locationId,
      phase: source.phase,
      manifestations: List<SuroyManifestation>.of(source.manifestations),
      activeLocationAffinities: Set.of(source.activeLocationAffinities),
      localStoryFlags: Set<String>.of(source.localStoryFlags),
      availableItemIds: Set<String>.of(source.availableItemIds),
      karma: source.karma,
      gaba: source.gaba,
      completed: source.completed,
      result: source.result,
    );
