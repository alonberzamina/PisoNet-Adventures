import 'suroy_campaign_state.dart';
import 'suroy_book1_endgame_resume_projection.dart';

enum SuroyJourneySurface {
  adventureMap,
  unavailable,
}

class SuroyChapterRoute {
  const SuroyChapterRoute({
    required this.destinationId,
    required this.locationLabel,
    required this.surface,
    required this.launchable,
  });

  final String destinationId;
  final String locationLabel;
  final SuroyJourneySurface surface;
  final bool launchable;
}

/// Registry that maps persisted Story progress to an existing Suroy surface.
///
/// Current campaign chapter_0 through chapter_20 belong to the Siquijor
/// journey. Future regional chapter ids can be registered without changing
/// persistence or the Story Mode entry policy.
class SuroyChapterRouteRegistry {
  const SuroyChapterRouteRegistry();

  SuroyChapterRoute resolve(SuroyCampaignState? campaign) {
    if (campaign == null) {
      return const SuroyChapterRoute(
        destinationId: 'siquijor',
        locationLabel: 'SIQUIJOR',
        surface: SuroyJourneySurface.adventureMap,
        launchable: true,
      );
    }

    final canonicalResumeMapId =
        const SuroyBook1EndgameResumeProjection().mapIdForCampaign(campaign);
    if (canonicalResumeMapId != null) {
      return SuroyChapterRoute(
        destinationId: canonicalResumeMapId,
        locationLabel: switch (canonicalResumeMapId) {
          'davao' => 'DAVAO',
          'biringan' => 'BIRINGAN',
          _ => 'SIQUIJOR',
        },
        surface: SuroyJourneySurface.adventureMap,
        launchable: true,
      );
    }
    final chapterId = campaign.currentChapterId.toLowerCase();
    final storyNodeId = campaign.currentStoryNodeId.toLowerCase();

    // Book 1 endgame remains inside chapter_19, so route by authored Story
    // node before the generic chapter_0..20 Siquijor fallback.
    if (storyNodeId == 'book1_endgame_davao_hold') {
      return const SuroyChapterRoute(
        destinationId: 'davao',
        locationLabel: 'DAVAO',
        surface: SuroyJourneySurface.adventureMap,
        launchable: true,
      );
    }

    if (storyNodeId == 'book1_endgame_biringan_hold') {
      return const SuroyChapterRoute(
        destinationId: 'biringan',
        locationLabel: 'BIRINGAN',
        surface: SuroyJourneySurface.adventureMap,
        launchable: true,
      );
    }

    if (storyNodeId == 'book1_endgame_siquijor_hold') {
      return const SuroyChapterRoute(
        destinationId: 'siquijor',
        locationLabel: 'SIQUIJOR',
        surface: SuroyJourneySurface.adventureMap,
        launchable: true,
      );
    }

    if (_isCurrentStoryChapter(chapterId)) {
      return const SuroyChapterRoute(
        destinationId: 'siquijor',
        locationLabel: 'SIQUIJOR',
        surface: SuroyJourneySurface.adventureMap,
        launchable: true,
      );
    }

    if (chapterId.startsWith('davao_') || chapterId.contains('_davao_')) {
      return const SuroyChapterRoute(
        destinationId: 'davao',
        locationLabel: 'DAVAO',
        surface: SuroyJourneySurface.adventureMap,
        launchable: true,
      );
    }

    if (chapterId.startsWith('biringan_') ||
        chapterId.contains('_biringan_')) {
      return const SuroyChapterRoute(
        destinationId: 'biringan',
        locationLabel: 'BIRINGAN',
        surface: SuroyJourneySurface.unavailable,
        launchable: false,
      );
    }

    return const SuroyChapterRoute(
      destinationId: 'unregistered',
      locationLabel: 'UNKNOWN JOURNEY',
      surface: SuroyJourneySurface.unavailable,
      launchable: false,
    );
  }

  static bool _isCurrentStoryChapter(String chapterId) {
    if (!chapterId.startsWith('chapter_')) return false;
    final suffix = chapterId.substring('chapter_'.length);
    final number = int.tryParse(suffix);
    return number != null && number >= 0 && number <= 20;
  }
}
