import '../domain/suroy_campaign_state.dart';
import '../domain/suroy_climax_encounter.dart';
import '../domain/suroy_climax_gameplay.dart';
import '../domain/suroy_encounter_state.dart';

enum SuroyAftermathVisualStage {
  none,
  victorySettling,
  chapter20Ready,
  epilogueReady,
  failure,
}

class SuroyAftermathPresentation {
  const SuroyAftermathPresentation({
    required this.stage,
    required this.title,
    required this.caption,
    required this.restoreCourtLight,
    required this.showKaptanFarewell,
    required this.showLeviathan,
  });

  final SuroyAftermathVisualStage stage;
  final String title;
  final String caption;
  final bool restoreCourtLight;
  final bool showKaptanFarewell;
  final bool showLeviathan;

  static SuroyAftermathPresentation fromState({
    required SuroyCampaignState campaign,
    required SuroyEncounterState encounter,
    required SuroyClimaxGameplayState? gameplay,
  }) {
    if (campaign.campaignCompleted &&
        campaign.epilogueReady &&
        campaign.freeSuroyUnlocked) {
      return const SuroyAftermathPresentation(
        stage: SuroyAftermathVisualStage.epilogueReady,
        title: 'EPILOGUE READY',
        caption: 'The campaign is complete. Free Suroy is now unlocked.',
        restoreCourtLight: true,
        showKaptanFarewell: false,
        showLeviathan: false,
      );
    }

    if (campaign.currentChapterId == 'chapter_20' &&
        campaign.hasStoryFlag('chapter_20_ready')) {
      return const SuroyAftermathPresentation(
        stage: SuroyAftermathVisualStage.chapter20Ready,
        title: 'CHAPTER 20 — THE AFTERMATH',
        caption: 'The storm clears. KAPTAN prepares to return to the void.',
        restoreCourtLight: true,
        showKaptanFarewell: true,
        showLeviathan: false,
      );
    }

    if (encounter.phase == SuroyEncounterPhase.postBattle &&
        gameplay?.resultKind == SuroyClimaxResultKind.victory) {
      return const SuroyAftermathPresentation(
        stage: SuroyAftermathVisualStage.victorySettling,
        title: 'THE LEVIATHAN IS DEFEATED',
        caption: 'Court 15 grows quiet as the holy rain begins to fade.',
        restoreCourtLight: true,
        showKaptanFarewell: true,
        showLeviathan: false,
      );
    }

    if (gameplay?.resultKind == SuroyClimaxResultKind.failure) {
      return const SuroyAftermathPresentation(
        stage: SuroyAftermathVisualStage.failure,
        title: 'THE CLIMAX IS LOST',
        caption: 'Return to the endgame checkpoint and try again.',
        restoreCourtLight: false,
        showKaptanFarewell: false,
        showLeviathan: true,
      );
    }

    return const SuroyAftermathPresentation(
      stage: SuroyAftermathVisualStage.none,
      title: '',
      caption: '',
      restoreCourtLight: false,
      showKaptanFarewell: false,
      showLeviathan: true,
    );
  }
}
