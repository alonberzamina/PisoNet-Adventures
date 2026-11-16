import 'suroy_campaign_state.dart';

enum SuroyJourneyResumeKind {
  freshJourney,
  activeJourney,
  checkpointRecovery,
}

class SuroyJourneyResumeSnapshot {
  const SuroyJourneyResumeSnapshot({
    required this.kind,
    required this.locationLabel,
    required this.chapterLabel,
    required this.storyNodeLabel,
    required this.completedNodeCount,
    required this.hasCheckpoint,
    this.recoveryMessage,
  });

  final SuroyJourneyResumeKind kind;
  final String locationLabel;
  final String chapterLabel;
  final String storyNodeLabel;
  final int completedNodeCount;
  final bool hasCheckpoint;
  final String? recoveryMessage;

  static SuroyJourneyResumeSnapshot fromCampaign({
    required SuroyCampaignState? campaign,
    String? recoveryMessage,
  }) {
    if (campaign == null) {
      return const SuroyJourneyResumeSnapshot(
        kind: SuroyJourneyResumeKind.freshJourney,
        locationLabel: 'SIQUIJOR',
        chapterLabel: 'CHAPTER 2',
        storyNodeLabel: 'THE WHISPERING GROVE',
        completedNodeCount: 0,
        hasCheckpoint: false,
      );
    }

    return SuroyJourneyResumeSnapshot(
      kind: recoveryMessage == null
          ? SuroyJourneyResumeKind.activeJourney
          : SuroyJourneyResumeKind.checkpointRecovery,
      locationLabel: _locationFromChapter(campaign.currentChapterId),
      chapterLabel: _humanize(campaign.currentChapterId),
      storyNodeLabel: _humanize(campaign.currentStoryNodeId),
      completedNodeCount: campaign.completedStoryNodeIds.length,
      hasCheckpoint: campaign.activeCheckpointId != null,
      recoveryMessage: recoveryMessage,
    );
  }

  static SuroyCampaignState clearStaleCheckpoint(
    SuroyCampaignState campaign,
  ) =>
      campaign.copyWith(clearActiveCheckpoint: true);

  static String _locationFromChapter(String chapterId) {
    final lower = chapterId.toLowerCase();
    if (lower.contains('davao')) return 'DAVAO';
    if (lower.contains('biringan')) return 'BIRINGAN';
    return 'SIQUIJOR';
  }

  static String _humanize(String value) {
    final text = value
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .trim()
        .toUpperCase();
    return text.isEmpty ? 'CURRENT JOURNEY' : text;
  }
}
