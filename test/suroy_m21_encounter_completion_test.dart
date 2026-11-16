import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_adventure_markers.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_marker_activation.dart';

void main() {
  test('M21 completed encounter is persistently cleared by campaign flag', () {
    const marker = SuroyAdventureMarker(
      id: 'fight_1',
      mapId: 'davao',
      hex: 12,
      kind: SuroyAdventureMarkerKind.encounter,
      label: 'GABA',
      encounterId: 'gaba_1',
    );
    const campaign = SuroyCampaignState(
      campaignId: 'story',
      currentChapterId: 'chapter_10',
      currentStoryNodeId: 'gaba_path',
    );
    const service = SuroyAdventureMarkerActivationService();

    final completed = service.completeEncounter(
      marker: marker,
      campaign: campaign,
    );

    expect(service.isCompleted(marker, completed), isTrue);
  });
}
