import 'suroy_book1_endgame_phase.dart';
import 'suroy_campaign_state.dart';

class SuroyBook1EndgameResumeProjection {
  const SuroyBook1EndgameResumeProjection();

  SuroyBook1EndgamePhase? phaseForCampaign(SuroyCampaignState? campaign) {
    if (campaign == null) return null;
    return const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign);
  }

  String? mapIdForCampaign(SuroyCampaignState? campaign) {
    final phase = phaseForCampaign(campaign);
    if (phase == null) return null;
    return const SuroyBook1EndgamePhaseCatalog()
        .definitionFor(phase)
        .mapId;
  }

  String? compatibilityStoryNodeForPhase(SuroyBook1EndgamePhase phase) {
    switch (phase) {
      case SuroyBook1EndgamePhase.ch16SiquijorPreTeleport:
        return 'chapter16_siquijor_leviathan';
      case SuroyBook1EndgamePhase.ch16DavaoArrival:
      case SuroyBook1EndgamePhase.ch16DavaoHoldGround:
      case SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss:
        return 'book1_endgame_davao_hold';
      case SuroyBook1EndgamePhase.ch16BiringanArrival:
      case SuroyBook1EndgamePhase.ch16BiringanHoldGround:
      case SuroyBook1EndgamePhase.ch16BiringanManananggalBoss:
        return 'book1_endgame_biringan_hold';
      case SuroyBook1EndgamePhase.ch16SiquijorReturn:
      case SuroyBook1EndgamePhase.ch17SiquijorHoldGround:
      case SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss:
      case SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated:
      case SuroyBook1EndgamePhase.ch17KapreDefeatCinematic:
      case SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand:
      case SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic:
      case SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal:
        return 'book1_endgame_siquijor_hold';
      case SuroyBook1EndgamePhase.ch19KaptanTributeCinematic:
        return 'chapter_19_kaptan_climax';
    }
  }

  SuroyCampaignState? projectCampaignForResume(SuroyCampaignState? campaign) {
    if (campaign == null) return null;
    final phase = phaseForCampaign(campaign);
    if (phase == null) return campaign;

    final definition =
        const SuroyBook1EndgamePhaseCatalog().definitionFor(phase);
    final compatibilityNode = compatibilityStoryNodeForPhase(phase);
    if (compatibilityNode == null) return campaign;

    return campaign.copyWith(
      currentChapterId: definition.chapterId,
      currentStoryNodeId: compatibilityNode,
      unlockedCourtIds: <String>{
        ...campaign.unlockedCourtIds,
        definition.mapId,
      },
    );
  }
}
