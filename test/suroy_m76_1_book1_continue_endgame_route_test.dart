import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_chapter_route.dart';

void main() {
  const registry = SuroyChapterRouteRegistry();

  test('M76.1 Book 1 Continue routes chapter 19 Davao endgame to Davao', () {
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId: 'chapter_19',
      currentStoryNodeId: 'book1_endgame_davao_hold',
    );

    final route = registry.resolve(campaign);

    expect(route.destinationId, 'davao');
    expect(route.locationLabel, 'DAVAO');
    expect(route.surface, SuroyJourneySurface.adventureMap);
    expect(route.launchable, isTrue);
  });

  test('M76.1 Biringan continuation stays on the same production Continue path', () {
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId: 'chapter_19',
      currentStoryNodeId: 'book1_endgame_biringan_hold',
    );

    final route = registry.resolve(campaign);

    expect(route.destinationId, 'biringan');
    expect(route.locationLabel, 'BIRINGAN');
    expect(route.surface, SuroyJourneySurface.adventureMap);
    expect(route.launchable, isTrue);
  });

  test('M76.1 ordinary Chapter 2 remains Siquijor', () {
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId: 'chapter_2',
      currentStoryNodeId: 'whispering_grove_search',
    );

    final route = registry.resolve(campaign);

    expect(route.destinationId, 'siquijor');
    expect(route.launchable, isTrue);
  });
}
