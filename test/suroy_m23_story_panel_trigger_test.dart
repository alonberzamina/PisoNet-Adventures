import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/story_panels/domain/story_panel_sequence.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_bakunawa_final_battle.dart';

void main() {
  test('Manifestation and final Kidlat emit established panel events', () {
    const service = SuroyBakunawaBattleService();
    final reveal = service.apply(
      state: SuroyBakunawaBattleState.initial(service.rules),
      action: SuroyBakunawaActionKind.beginBattle);
    expect(reveal.panelEvent, StoryPanelSemanticEvent.bossPhaseChanged);
    final rain1 = service.apply(state: reveal.state,
        action: SuroyBakunawaActionKind.castHolyRain);
    expect(rain1.panelEvent, StoryPanelSemanticEvent.bossPhaseChanged);
    final rain2 = service.apply(state: rain1.state,
        action: SuroyBakunawaActionKind.castHolyRain);
    expect(rain2.panelEvent, StoryPanelSemanticEvent.bossPhaseChanged);
    expect(service.apply(state: rain2.state,
        action: SuroyBakunawaActionKind.kidlatSuntok).panelEvent,
        StoryPanelSemanticEvent.victory);
  });
}
