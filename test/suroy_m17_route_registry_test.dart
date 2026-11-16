import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_chapter_route.dart';

void main() {
  const registry = SuroyChapterRouteRegistry();

  test('M17 current story chapters route to Siquijor Adventure Map', () {
    const campaign = SuroyCampaignState(
      campaignId: 'story',
      currentChapterId: 'chapter_12',
      currentStoryNodeId: 'balete_crossing',
    );

    final route = registry.resolve(campaign);
    expect(route.destinationId, 'siquijor');
    expect(route.surface, SuroyJourneySurface.adventureMap);
    expect(route.launchable, isTrue);
  });

  test('M17 future Davao ids can use the same bridge', () {
    const campaign = SuroyCampaignState(
      campaignId: 'story',
      currentChapterId: 'davao_chapter_1',
      currentStoryNodeId: 'arrival',
    );

    final route = registry.resolve(campaign);
    expect(route.destinationId, 'davao');
    expect(route.launchable, isTrue);
  });

  test('M17 locked Biringan is not launchable', () {
    const campaign = SuroyCampaignState(
      campaignId: 'story',
      currentChapterId: 'biringan_chapter_1',
      currentStoryNodeId: 'gate',
    );

    final route = registry.resolve(campaign);
    expect(route.destinationId, 'biringan');
    expect(route.launchable, isFalse);
  });

  test('M17 unknown chapter fails closed instead of guessing', () {
    const campaign = SuroyCampaignState(
      campaignId: 'story',
      currentChapterId: 'mystery_region',
      currentStoryNodeId: 'unknown',
    );

    final route = registry.resolve(campaign);
    expect(route.destinationId, 'unregistered');
    expect(route.launchable, isFalse);
  });
}
