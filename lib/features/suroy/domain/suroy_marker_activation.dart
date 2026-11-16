import 'suroy_adventure_markers.dart';
import 'suroy_campaign_state.dart';

enum SuroyMarkerActivationKind {
  encounter,
  checkpoint,
  story,
  landmark,
  alreadyCompleted,
}

class SuroyMarkerActivationResult {
  const SuroyMarkerActivationResult({
    required this.kind,
    required this.campaign,
    this.encounterId,
    this.message,
  });

  final SuroyMarkerActivationKind kind;
  final SuroyCampaignState campaign;
  final String? encounterId;
  final String? message;
}

class SuroyAdventureMarkerActivationService {
  const SuroyAdventureMarkerActivationService();

  static String completionFlag(String markerId) =>
      'book1.marker.completed.$markerId';

  static String checkpointFlag(String checkpointId) =>
      'book1.checkpoint.$checkpointId';

  bool isCompleted(
    SuroyAdventureMarker marker,
    SuroyCampaignState campaign,
  ) =>
      campaign.storyFlags.contains(completionFlag(marker.id));

  SuroyMarkerActivationResult activate({
    required SuroyAdventureMarker marker,
    required SuroyCampaignState campaign,
  }) {
    if (isCompleted(marker, campaign)) {
      return SuroyMarkerActivationResult(
        kind: SuroyMarkerActivationKind.alreadyCompleted,
        campaign: campaign,
        message: 'This location has already been completed.',
      );
    }

    switch (marker.kind) {
      case SuroyAdventureMarkerKind.encounter:
        return SuroyMarkerActivationResult(
          kind: SuroyMarkerActivationKind.encounter,
          campaign: campaign,
          encounterId: marker.encounterId ?? marker.id,
        );

      case SuroyAdventureMarkerKind.checkpoint:
        final checkpointId = marker.checkpointId ?? marker.id;
        return SuroyMarkerActivationResult(
          kind: SuroyMarkerActivationKind.checkpoint,
          campaign: campaign.copyWith(
            storyFlags: <String>{
              ...campaign.storyFlags,
              checkpointFlag(checkpointId),
              completionFlag(marker.id),
            },
          ),
          message: 'Adventure checkpoint saved.',
        );

      case SuroyAdventureMarkerKind.story:
        final next = marker.nextStoryNodeId;
        return SuroyMarkerActivationResult(
          kind: SuroyMarkerActivationKind.story,
          campaign: campaign.copyWith(
            currentStoryNodeId: next ?? campaign.currentStoryNodeId,
            completedStoryNodeIds: <String>{
              ...campaign.completedStoryNodeIds,
              campaign.currentStoryNodeId,
            },
            storyFlags: <String>{
              ...campaign.storyFlags,
              completionFlag(marker.id),
              ...marker.grantedStoryFlags,
            },
          ),
          message: 'Story updated.',
        );

      case SuroyAdventureMarkerKind.landmark:
        return SuroyMarkerActivationResult(
          kind: SuroyMarkerActivationKind.landmark,
          campaign: campaign.copyWith(
            storyFlags: <String>{
              ...campaign.storyFlags,
              completionFlag(marker.id),
              ...marker.grantedStoryFlags,
            },
          ),
          message: marker.landmarkText ?? marker.label,
        );
    }
  }

  SuroyCampaignState completeEncounter({
    required SuroyAdventureMarker marker,
    required SuroyCampaignState campaign,
  }) =>
      campaign.copyWith(
        storyFlags: <String>{
          ...campaign.storyFlags,
          completionFlag(marker.id),
          ...marker.grantedStoryFlags,
        },
      );
}
