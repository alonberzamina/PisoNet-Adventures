import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_bakunawa_story_panels.dart';

void main() {
  test('M26 final battle catalog contains all locked story beats', () {
    final ids = SuroyBakunawaStoryPanelCatalog.sequences.keys.toSet();
    expect(ids, contains(SuroyBakunawaStoryPanelIds.tributeAftermath));
    expect(ids, contains(SuroyBakunawaStoryPanelIds.kaptanEntrance));
    expect(ids, contains(SuroyBakunawaStoryPanelIds.firstBakunawaSign));
    expect(ids, contains(SuroyBakunawaStoryPanelIds.bakunawaRecognized));
    expect(ids, contains(SuroyBakunawaStoryPanelIds.firstAnchorBroken));
    expect(ids, contains(SuroyBakunawaStoryPanelIds.holyRainOne));
    expect(ids, contains(SuroyBakunawaStoryPanelIds.bakunawaExposed));
    expect(ids, contains(SuroyBakunawaStoryPanelIds.finalInvocation));
    expect(ids, contains(SuroyBakunawaStoryPanelIds.holyRainTwo));
    expect(ids, contains(SuroyBakunawaStoryPanelIds.bakunawaDefeated));
    expect(ids, contains(SuroyBakunawaStoryPanelIds.kaptanFarewell));
    expect(ids, contains(SuroyBakunawaStoryPanelIds.chapter20Handoff));
  });
}
