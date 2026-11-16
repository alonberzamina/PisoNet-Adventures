import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_adventure_markers.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_marker_activation.dart';

void main() {
  const campaign = SuroyCampaignState(
    campaignId: 'story',
    currentChapterId: 'chapter_10',
    currentStoryNodeId: 'node_a',
  );

  test('M21 checkpoint records an Adventure checkpoint without using endgame slot', () {
    const marker = SuroyAdventureMarker(
      id: 'cp',
      mapId: 'siquijor',
      hex: 4,
      kind: SuroyAdventureMarkerKind.checkpoint,
      label: 'CHECKPOINT',
      checkpointId: 'trail_4',
    );

    final result = const SuroyAdventureMarkerActivationService().activate(
      marker: marker,
      campaign: campaign,
    );

    expect(
      result.campaign.storyFlags,
      contains('book1.checkpoint.trail_4'),
    );
    expect(result.campaign.activeCheckpointId, isNull);
  });

  test('M21 story marker advances story node and completes prior node', () {
    const marker = SuroyAdventureMarker(
      id: 'story',
      mapId: 'siquijor',
      hex: 5,
      kind: SuroyAdventureMarkerKind.story,
      label: 'STORY',
      nextStoryNodeId: 'node_b',
    );

    final result = const SuroyAdventureMarkerActivationService().activate(
      marker: marker,
      campaign: campaign,
    );

    expect(result.campaign.currentStoryNodeId, 'node_b');
    expect(result.campaign.completedStoryNodeIds, contains('node_a'));
  });
}
