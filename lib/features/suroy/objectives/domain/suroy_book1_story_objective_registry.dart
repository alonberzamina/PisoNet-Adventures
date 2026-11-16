import 'suroy_book1_endgame_siquijor_profile.dart';
import '../../domain/suroy_campaign_state.dart';
import '../../domain/suroy_book1_endgame_phase.dart';
import '../../domain/suroy_book1_endgame_authored_runtime_seed.dart';
import 'suroy_book1_endgame_biringan_profile.dart';
import 'suroy_book1_endgame_davao_profile.dart';
import 'suroy_objective_definition.dart';

class SuroyBook1StoryObjectiveBinding {
  const SuroyBook1StoryObjectiveBinding({
    required this.chapterId,
    required this.storyNodeId,
    required this.objective,
  });

  final String chapterId;
  final String storyNodeId;
  final SuroyObjectiveDefinition objective;
}

/// Authored Book 1 chapter-objective registry.
///
/// M30 intentionally keeps the first narrative payload generic. The binding
/// proves that persisted Story state can select an objective automatically
/// without exposing the underlying map implementation to the player.
class SuroyBook1StoryObjectiveRegistry {
  const SuroyBook1StoryObjectiveRegistry();

  static const String firstSearchChapterId = 'chapter_2';
  static const String firstSearchStoryNodeId = 'whispering_grove_search';
  static const String firstSearchCompleteFlag =
      'book1.whispering_grove_search_complete';

  static const String firstSearchObjectiveId =
      'book1.chapter_2.whispering_grove_search';

  static const firstSearchObjective = SuroyObjectiveDefinition(
    id: firstSearchObjectiveId,
    kind: SuroyObjectiveKind.searchRetrieval,
    title: 'Find the Missing Item',
    source: SuroyObjectiveSource.book1Story,
    itemId: 'book1_missing_item',
    possibleItemHexes: <int>{5, 13, 21, 23},
    requiredItemCount: 1,
    randomizedPlacement: true,
    extractionHex: 27,
    wavesEnabled: false,
    carrierRules: SuroyCarrierRules(
      required: true,
      dropOnDefeat: false,
      carrierMustReachExtraction: true,
    ),
    storyFlagOnComplete: firstSearchCompleteFlag,
  );

  // M31 prototype binding. The technical IDs and generic title are
  // intentionally non-canonical until the Book 1 story chapter is approved.
  static const String firstHoldGroundChapterId =
      'chapter_hold_ground_prototype';
  static const String firstHoldGroundStoryNodeId =
      'hold_ground_objective';
  static const String firstHoldGroundCompleteFlag =
      'book1.hold_ground_prototype_complete';

  static const String firstHoldGroundObjectiveId =
      'book1.prototype.hold_ground';

  static const firstHoldGroundObjective = SuroyObjectiveDefinition(
    id: firstHoldGroundObjectiveId,
    kind: SuroyObjectiveKind.holdGround,
    title: 'Hold the Ground',
    source: SuroyObjectiveSource.book1Story,
    holdHexes: <int>{12, 13, 15},
    holdRounds: 3,
    wavesEnabled: false,
    storyFlagOnComplete: firstHoldGroundCompleteFlag,
  );

  SuroyBook1StoryObjectiveBinding? resolve(SuroyCampaignState? campaign) {
    if (campaign == null) return null;

    // M77.36K.10.20: checkpoint identity binds the authored objective while
    // keeping canonical chronology. Completion state belongs to the snapshot;
    // keep the definition available when restoring a completed objective.
    const phaseCatalog = SuroyBook1EndgamePhaseCatalog();
    final phase = phaseCatalog.phaseForCampaign(campaign);
    if (phase == SuroyBook1EndgamePhase.ch17SiquijorHoldGround) {
      return const SuroyBook1StoryObjectiveBinding(
        chapterId: SuroyBook1EndgameSiquijorProfile.chapterId,
        storyNodeId: SuroyBook1EndgameSiquijorProfile.storyNodeId,
        objective: SuroyBook1EndgameSiquijorProfile.objective);
    }
    if (phase != null) {
      final seed = const SuroyBook1EndgameAuthoredRuntimeSeedCatalog()
          .seedForPhase(phase);
      if (seed == null || seed.bossRevealed) return null;
      return SuroyBook1StoryObjectiveBinding(
        chapterId: phaseCatalog.definitionFor(phase).chapterId,
        storyNodeId: seed.isDavao
            ? SuroyBook1EndgameDavaoProfile.storyNodeId
            : SuroyBook1EndgameBiringanProfile.storyNodeId,
        objective: seed.isDavao
            ? SuroyBook1EndgameDavaoProfile.objective
            : SuroyBook1EndgameBiringanProfile.objective,
      );
    }

    if (campaign.currentChapterId ==
            SuroyBook1EndgameBiringanProfile.chapterId &&
        campaign.currentStoryNodeId ==
            SuroyBook1EndgameBiringanProfile.storyNodeId &&
        !campaign.storyFlags
            .contains(SuroyBook1EndgameBiringanProfile.completeFlag)) {
      return const SuroyBook1StoryObjectiveBinding(
        chapterId: SuroyBook1EndgameBiringanProfile.chapterId,
        storyNodeId: SuroyBook1EndgameBiringanProfile.storyNodeId,
        objective: SuroyBook1EndgameBiringanProfile.objective,
      );
    }

    if (campaign.currentChapterId ==
            SuroyBook1EndgameDavaoProfile.chapterId &&
        campaign.currentStoryNodeId ==
            SuroyBook1EndgameDavaoProfile.storyNodeId &&
        !campaign.storyFlags
            .contains(SuroyBook1EndgameDavaoProfile.completeFlag)) {
      return const SuroyBook1StoryObjectiveBinding(
        chapterId: SuroyBook1EndgameDavaoProfile.chapterId,
        storyNodeId: SuroyBook1EndgameDavaoProfile.storyNodeId,
        objective: SuroyBook1EndgameDavaoProfile.objective,
      );
    }

    if (campaign.currentChapterId == firstSearchChapterId &&
        campaign.currentStoryNodeId == firstSearchStoryNodeId &&
        !campaign.storyFlags.contains(firstSearchCompleteFlag)) {
      return const SuroyBook1StoryObjectiveBinding(
        chapterId: firstSearchChapterId,
        storyNodeId: firstSearchStoryNodeId,
        objective: firstSearchObjective,
      );
    }

    if (campaign.currentChapterId == firstHoldGroundChapterId &&
        campaign.currentStoryNodeId == firstHoldGroundStoryNodeId &&
        !campaign.storyFlags.contains(firstHoldGroundCompleteFlag)) {
      return const SuroyBook1StoryObjectiveBinding(
        chapterId: firstHoldGroundChapterId,
        storyNodeId: firstHoldGroundStoryNodeId,
        objective: firstHoldGroundObjective,
      );
    }

    return null;
  }
}
