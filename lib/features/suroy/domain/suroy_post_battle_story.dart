import 'suroy_campaign_state.dart';
import 'suroy_climax_encounter.dart';
import 'suroy_encounter_state.dart';

/// Story-facing IDs and flags for converting a combat-facing climax result
/// into persistent Suroy campaign semantics.
class SuroyPostBattleStoryDefinition {
  const SuroyPostBattleStoryDefinition({
    required this.id,
    required this.victoryResultId,
    required this.failureResultId,
    required this.aftermathChapterId,
    required this.aftermathStoryNodeId,
    required this.epilogueChapterId,
    required this.epilogueStoryNodeId,
    required this.chapter19CompleteNodeId,
    required this.chapter20CompleteNodeId,
    required this.victoryFlagId,
    required this.failureFlagId,
    required this.chapter19CompleteFlagId,
    required this.chapter20ReadyFlagId,
    required this.chapter20CompleteFlagId,
    required this.epilogueReadyFlagId,
    required this.campaignCompleteFlagId,
    required this.freeSuroyUnlockedFlagId,
  });

  final String id;
  final String victoryResultId;
  final String failureResultId;
  final String aftermathChapterId;
  final String aftermathStoryNodeId;
  final String epilogueChapterId;
  final String epilogueStoryNodeId;
  final String chapter19CompleteNodeId;
  final String chapter20CompleteNodeId;
  final String victoryFlagId;
  final String failureFlagId;
  final String chapter19CompleteFlagId;
  final String chapter20ReadyFlagId;
  final String chapter20CompleteFlagId;
  final String epilogueReadyFlagId;
  final String campaignCompleteFlagId;
  final String freeSuroyUnlockedFlagId;
}

class SuroyPostBattleStoryFailure {
  const SuroyPostBattleStoryFailure({
    required this.code,
    required this.message,
  });

  final String code;
  final String message;
}

class SuroyPostBattleStoryOutcome {
  SuroyPostBattleStoryOutcome({
    required this.campaign,
    required this.encounter,
    required List<SuroyPostBattleStoryFailure> failures,
  }) : failures = List<SuroyPostBattleStoryFailure>.unmodifiable(failures);

  final SuroyCampaignState campaign;
  final SuroyEncounterState encounter;
  final List<SuroyPostBattleStoryFailure> failures;

  bool get succeeded => failures.isEmpty;
}

/// Converts the resolved M5 climax contract into Story Mode progression.
///
/// This layer intentionally does not persist data. It only returns new
/// immutable campaign/encounter states so a later repository can save them.
class SuroyPostBattleStoryService {
  const SuroyPostBattleStoryService();

  SuroyPostBattleStoryOutcome commitClimaxResult({
    required SuroyPostBattleStoryDefinition definition,
    required SuroyCampaignState campaign,
    required SuroyEncounterState encounter,
    required SuroyClimaxSession climaxSession,
  }) {
    final failures = <SuroyPostBattleStoryFailure>[];
    final result = climaxSession.result;

    if (encounter.phase != SuroyEncounterPhase.postBattle ||
        climaxSession.stage != SuroyClimaxStage.postBattle) {
      failures.add(
        const SuroyPostBattleStoryFailure(
          code: 'post_battle_not_ready',
          message: 'A resolved climax in post-battle phase is required.',
        ),
      );
    }
    if (result == null || encounter.result != result.resultId) {
      failures.add(
        const SuroyPostBattleStoryFailure(
          code: 'climax_result_missing',
          message: 'Climax session and encounter must share one result.',
        ),
      );
    }
    if (campaign.campaignCompleted) {
      failures.add(
        const SuroyPostBattleStoryFailure(
          code: 'campaign_already_completed',
          message: 'A completed campaign cannot commit another endgame result.',
        ),
      );
    }

    if (failures.isNotEmpty) {
      return SuroyPostBattleStoryOutcome(
        campaign: campaign,
        encounter: encounter,
        failures: failures,
      );
    }

    final resolvedResult = result!;
    final expectedResultId = resolvedResult.kind == SuroyClimaxResultKind.victory
        ? definition.victoryResultId
        : definition.failureResultId;
    if (resolvedResult.resultId != expectedResultId) {
      return SuroyPostBattleStoryOutcome(
        campaign: campaign,
        encounter: encounter,
        failures: const <SuroyPostBattleStoryFailure>[
          SuroyPostBattleStoryFailure(
            code: 'unexpected_result_id',
            message: 'Climax result does not match the post-battle definition.',
          ),
        ],
      );
    }

    if (resolvedResult.kind == SuroyClimaxResultKind.failure) {
      final flags = Set<String>.of(campaign.storyFlags)
        ..add(definition.failureFlagId)
        ..add('endgame_resolved');
      return SuroyPostBattleStoryOutcome(
        campaign: campaign.copyWith(
          storyFlags: flags,
          endgameResult: resolvedResult.resultId,
        ),
        encounter: encounter.copyWith(
          phase: SuroyEncounterPhase.resolved,
          completed: true,
          result: resolvedResult.resultId,
        ),
        failures: const <SuroyPostBattleStoryFailure>[],
      );
    }

    final completedNodes = Set<String>.of(campaign.completedStoryNodeIds)
      ..add(definition.chapter19CompleteNodeId);
    final flags = Set<String>.of(campaign.storyFlags)
      ..add(definition.victoryFlagId)
      ..add(definition.chapter19CompleteFlagId)
      ..add(definition.chapter20ReadyFlagId)
      ..add('endgame_resolved');

    return SuroyPostBattleStoryOutcome(
      campaign: campaign.copyWith(
        currentChapterId: definition.aftermathChapterId,
        currentStoryNodeId: definition.aftermathStoryNodeId,
        completedStoryNodeIds: completedNodes,
        storyFlags: flags,
        endgameResult: resolvedResult.resultId,
        campaignCompleted: false,
        epilogueReady: false,
        freeSuroyUnlocked: false,
      ),
      encounter: encounter.copyWith(
        phase: SuroyEncounterPhase.resolved,
        completed: true,
        result: resolvedResult.resultId,
      ),
      failures: const <SuroyPostBattleStoryFailure>[],
    );
  }

  SuroyPostBattleStoryOutcome completeVictoryAftermath({
    required SuroyPostBattleStoryDefinition definition,
    required SuroyCampaignState campaign,
    required SuroyEncounterState encounter,
  }) {
    final failures = <SuroyPostBattleStoryFailure>[];
    if (campaign.endgameResult != definition.victoryResultId) {
      failures.add(
        const SuroyPostBattleStoryFailure(
          code: 'victory_not_committed',
          message: 'The successful climax result must be committed first.',
        ),
      );
    }
    if (campaign.currentChapterId != definition.aftermathChapterId ||
        campaign.currentStoryNodeId != definition.aftermathStoryNodeId) {
      failures.add(
        const SuroyPostBattleStoryFailure(
          code: 'aftermath_not_ready',
          message: 'Chapter 20 aftermath must be the active story state.',
        ),
      );
    }
    if (!encounter.completed || encounter.phase != SuroyEncounterPhase.resolved) {
      failures.add(
        const SuroyPostBattleStoryFailure(
          code: 'encounter_not_resolved',
          message: 'The endgame encounter must already be resolved.',
        ),
      );
    }

    if (failures.isNotEmpty) {
      return SuroyPostBattleStoryOutcome(
        campaign: campaign,
        encounter: encounter,
        failures: failures,
      );
    }

    final completedNodes = Set<String>.of(campaign.completedStoryNodeIds)
      ..add(definition.chapter20CompleteNodeId);
    final flags = Set<String>.of(campaign.storyFlags)
      ..remove(definition.chapter20ReadyFlagId)
      ..add(definition.chapter20CompleteFlagId)
      ..add(definition.epilogueReadyFlagId)
      ..add(definition.campaignCompleteFlagId)
      ..add(definition.freeSuroyUnlockedFlagId);

    return SuroyPostBattleStoryOutcome(
      campaign: campaign.copyWith(
        currentChapterId: definition.epilogueChapterId,
        currentStoryNodeId: definition.epilogueStoryNodeId,
        completedStoryNodeIds: completedNodes,
        storyFlags: flags,
        campaignCompleted: true,
        epilogueReady: true,
        freeSuroyUnlocked: true,
        clearActiveCheckpoint: true,
      ),
      encounter: encounter,
      failures: const <SuroyPostBattleStoryFailure>[],
    );
  }
}

const suroyEndgamePostBattleStoryDefinition = SuroyPostBattleStoryDefinition(
  id: 'suroy_endgame_post_battle_story',
  victoryResultId: 'leviathan_defeated',
  failureResultId: 'leviathan_prevails',
  aftermathChapterId: 'chapter_20',
  aftermathStoryNodeId: 'chapter_20_aftermath',
  epilogueChapterId: 'epilogue',
  epilogueStoryNodeId: 'epilogue_ready',
  chapter19CompleteNodeId: 'chapter_19_kaptan_climax',
  chapter20CompleteNodeId: 'chapter_20_aftermath',
  victoryFlagId: 'leviathan_defeated',
  failureFlagId: 'leviathan_prevails',
  chapter19CompleteFlagId: 'chapter_19_complete',
  chapter20ReadyFlagId: 'chapter_20_ready',
  chapter20CompleteFlagId: 'chapter_20_complete',
  epilogueReadyFlagId: 'epilogue_ready',
  campaignCompleteFlagId: 'campaign_complete',
  freeSuroyUnlockedFlagId: 'free_suroy_unlocked',
);
