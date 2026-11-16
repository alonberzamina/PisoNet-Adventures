import '../data/suroy_persistence_repository.dart';
import 'suroy_campaign_state.dart';
import 'suroy_book1_endgame_phase.dart';
import 'suroy_encounter_state.dart';
import 'suroy_endgame_prototype.dart';
import 'tribute_summon.dart';

enum SuroyStoryEntryKind {
  currentJourney,
  endgame,
  chapter20,
  epilogue,
  recovery,
}

class SuroyStoryEntryDecision {
  const SuroyStoryEntryDecision({
    required this.kind,
    this.campaign,
    this.checkpoint,
    this.message,
  });

  final SuroyStoryEntryKind kind;
  final SuroyCampaignState? campaign;
  final SuroyEndgameCheckpoint? checkpoint;
  final String? message;

  bool get entersEndgame => kind == SuroyStoryEntryKind.endgame;
}

/// Production entry policy for Suroy Story Mode.
///
/// It never invents an endgame checkpoint. Court15 can only be entered from a
/// persisted, matching, Tribute-eligible checkpoint. Earlier Story Mode
/// chapters remain owned by the existing Suroy journey UI.
class SuroyStoryEntryResolver {
  const SuroyStoryEntryResolver();

  SuroyStoryEntryDecision resolve(SuroyStartupRestore restore) {
    final campaign = restore.campaign;
    if (campaign == null) {
      return const SuroyStoryEntryDecision(
        kind: SuroyStoryEntryKind.currentJourney,
      );
    }

    if (campaign.campaignCompleted && campaign.epilogueReady) {
      return SuroyStoryEntryDecision(
        kind: SuroyStoryEntryKind.epilogue,
        campaign: campaign,
      );
    }

    if (campaign.currentChapterId == 'chapter_20' &&
        campaign.hasStoryFlag('chapter_20_ready')) {
      return SuroyStoryEntryDecision(
        kind: SuroyStoryEntryKind.chapter20,
        campaign: campaign,
        checkpoint: restore.endgameCheckpoint,
      );
    }

    // Canonical Chapter 16–19 owners persist phase snapshots independently.
    // They must never enter the older prototype Tribute-checkpoint recovery UI.
    if (const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) != null) {
      return SuroyStoryEntryDecision(
        kind: SuroyStoryEntryKind.currentJourney, campaign: campaign);
    }

    if (campaign.activeCheckpointId == null) {
      return SuroyStoryEntryDecision(
        kind: SuroyStoryEntryKind.currentJourney,
        campaign: campaign,
      );
    }

    final checkpoint = restore.endgameCheckpoint;
    if (checkpoint == null) {
      return SuroyStoryEntryDecision(
        kind: SuroyStoryEntryKind.recovery,
        campaign: campaign,
        message: restore.checkpointDiscardReason ??
            'The saved endgame checkpoint is unavailable.',
      );
    }

    if (checkpoint.id != SuroyEndgamePrototypeIds.checkpointId ||
        campaign.activeCheckpointId != checkpoint.id) {
      return SuroyStoryEntryDecision(
        kind: SuroyStoryEntryKind.recovery,
        campaign: campaign,
        message: 'The saved endgame checkpoint does not match this journey.',
      );
    }

    if (checkpoint.encounter.phase != SuroyEncounterPhase.tributeAvailable) {
      return SuroyStoryEntryDecision(
        kind: SuroyStoryEntryKind.recovery,
        campaign: campaign,
        message: 'The saved endgame checkpoint is not at the Tribute gate.',
      );
    }

    final eligibility = const TributeSummonEvaluator().evaluate(
      definition: suroyEndgameKaptanTributeDefinition,
      campaign: checkpoint.campaign,
      encounter: checkpoint.encounter,
    );
    if (!eligibility.eligible) {
      return SuroyStoryEntryDecision(
        kind: SuroyStoryEntryKind.recovery,
        campaign: campaign,
        checkpoint: checkpoint,
        message: 'The Tribute requirements are not satisfied yet.',
      );
    }

    return SuroyStoryEntryDecision(
      kind: SuroyStoryEntryKind.endgame,
      campaign: campaign,
      checkpoint: checkpoint,
    );
  }
}
