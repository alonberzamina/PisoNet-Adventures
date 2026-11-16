import '../pve/domain/suroy_player_being.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import 'suroy_campaign_state.dart';
import 'suroy_exploration_state.dart';

/// Small Story transition bridge for the authored Book 1 endgame siege.
///
/// This deliberately composes the existing campaign + party states. It is not
/// a second encounter runtime.
class SuroyBook1EndgameTransitionBridge {
  const SuroyBook1EndgameTransitionBridge();

  static const String chapterId = 'chapter_19';
  static const String davaoStoryNodeId = 'book1_endgame_davao_hold';
  static const String biringanStoryNodeId = 'book1_endgame_biringan_hold';
  static const String davaoCompleteFlag = 'book1.endgame.davao_hold_complete';

  static const String sourceMapId = SuroyBook1MapIds.davao;
  static const String destinationMapId = SuroyBook1MapIds.biringan;

  // Biringan transition landing formation. M76 owns the full authored combat
  // profile, hidden Manananggal, pressure waves, and boss/fog rules.
  static const int kapreAnchorHex = 15;
  static const int aswangEntryHex = 14;
  static const int tikbalangEntryHex = 20;
  static const int duwendeEntryHex = 17;

  static const Set<int> initialBiringanReveal = <int>{
    aswangEntryHex,
    kapreAnchorHex,
    tikbalangEntryHex,
    duwendeEntryHex,
  };

  SuroyCampaignState advanceCampaign(SuroyCampaignState campaign) {
    if (campaign.currentChapterId != chapterId) return campaign;
    if (campaign.currentStoryNodeId != davaoStoryNodeId) return campaign;

    return campaign.copyWith(
      currentStoryNodeId: biringanStoryNodeId,
      completedStoryNodeIds: <String>{
        ...campaign.completedStoryNodeIds,
        davaoStoryNodeId,
      },
      storyFlags: <String>{
        ...campaign.storyFlags,
        davaoCompleteFlag,
      },
      unlockedCourtIds: <String>{
        ...campaign.unlockedCourtIds,
        destinationMapId,
      },
    );
  }

  /// Relocates only the canonical Story trio while preserving runtime IDs,
  /// HP, status, attack data, and any defeated state already held by the
  /// existing SuroyPlayerBeing objects.
  SuroyPlayerPartyState relocateStoryParty(
    SuroyPlayerPartyState party,
  ) {
    final next = <String, SuroyPlayerBeing>{};

    for (final entry in party.beings.entries) {
      final being = entry.value;
      final destination = switch (being.kind) {
        SuroyPlayerBeingKind.aswang => aswangEntryHex,
        SuroyPlayerBeingKind.tikbalang => tikbalangEntryHex,
        SuroyPlayerBeingKind.duwende => duwendeEntryHex,
        _ => null,
      };

      next[entry.key] =
          destination == null ? being : being.copyWith(hex: destination);
    }

    return SuroyPlayerPartyState(
      beings: next,
      nextOrdinal: party.nextOrdinal,
    );
  }

  bool canTransition(SuroyCampaignState campaign) =>
      campaign.currentChapterId == chapterId &&
      campaign.currentStoryNodeId == davaoStoryNodeId;
}
