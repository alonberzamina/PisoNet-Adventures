import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_story_access_registry.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_hex_access.dart';

void main() {
  test('M20 Siquijor access expands with later story state', () {
    const campaign = SuroyCampaignState(
      campaignId: 'story',
      currentChapterId: 'chapter_17',
      currentStoryNodeId: 'gold_coin',
    );

    final profile = const SuroyBook1StoryAccessRegistry().resolve(
      mapId: SuroyBook1MapIds.siquijor,
      campaign: campaign,
    );

    expect(profile.id, 'book1.siquijor.late_story');
    expect(profile.accessibleHexes, contains(17));
  });

  test('M20 KAPTAN gate reveals final Siquijor profile only with story flag', () {
    const campaign = SuroyCampaignState(
      campaignId: 'story',
      currentChapterId: 'chapter_19',
      currentStoryNodeId: 'tribute_ready',
      storyFlags: <String>{SuroyBook1StoryGates.kaptanEndgame},
    );

    final profile = const SuroyBook1StoryAccessRegistry().resolve(
      mapId: SuroyBook1MapIds.siquijor,
      campaign: campaign,
    );

    expect(profile.id, 'book1.siquijor.kaptan_endgame');
    expect(profile.accessibleHexes.length, 30);
    expect(profile.forcedRevealHexes, contains(19));
  });
}
