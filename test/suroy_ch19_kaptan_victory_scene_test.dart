import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_codec.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_kaptan_victory_scene_progress.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_kaptan_victory_scene.dart';

void main() {
  testWidgets('four distinct illustrated panels are bundled', (tester) async {
    expect(SuroyKaptanVictoryPanels.panelAssets.length, 4);
    expect(SuroyKaptanVictoryPanels.panelAssets.toSet().length, 4);
    for (final asset in SuroyKaptanVictoryPanels.panelAssets) {
      final bytes = await rootBundle.load(asset);
      expect(bytes.lengthInBytes, greaterThan(100000), reason: asset);
    }
  });

  test('four victory panels precede Court dialogue and resume exactly', () {
    var campaign = const SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: 'chapter_19',
      currentStoryNodeId: 'chapter_19_kaptan_climax',
    );
    expect(SuroyKaptanVictorySceneProgress.read(campaign).step, 0);
    expect(SuroyKaptanVictoryCourtDialogue.messages,
      <String>['I heard them.', 'And they heard you.', 'Remember that.']);
    for (var step = 0; step < SuroyKaptanVictorySceneProgress.stepCount;
        step++) {
      final progress = SuroyKaptanVictorySceneProgress.read(campaign);
      expect(progress.step, step);
      expect(progress.inPanels, step < 4);
      expect(progress.complete, isFalse);
      campaign = progress.advance(campaign);
      campaign = const SuroyPersistenceCodec().decodeCampaign(
        const SuroyPersistenceCodec().encodeCampaign(campaign));
    }
    expect(SuroyKaptanVictorySceneProgress.read(campaign).complete, isTrue);
    expect(() => SuroyKaptanVictorySceneProgress.read(campaign)
      .advance(campaign), throwsStateError);
  });
}
