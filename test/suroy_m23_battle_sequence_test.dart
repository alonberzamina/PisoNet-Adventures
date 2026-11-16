import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_bakunawa_final_battle.dart';

void main() {
  test('Two Holy Rains manifest Bakunawa; Water Blast hits; Kidlat wins', () {
    const service = SuroyBakunawaBattleService();
    var state = service.apply(
      state: SuroyBakunawaBattleState.initial(service.rules),
      action: SuroyBakunawaActionKind.beginBattle,
    ).state;
    expect(state.phase, SuroyBakunawaBattlePhase.holyRainOneReady);
    expect(service.apply(state: state,
        action: SuroyBakunawaActionKind.kidlatSuntok).state, same(state));
    state = service.apply(state: state,
        action: SuroyBakunawaActionKind.castHolyRain).state;
    expect(state.phase, SuroyBakunawaBattlePhase.exposed);
    expect(state.holyRainCasts, 1);
    expect(state.kaptanGuard, 3);
    state = service.apply(state: state,
        action: SuroyBakunawaActionKind.fullWaterBlast).state;
    expect(state.kaptanGuard, 2);
    state = service.apply(state: state,
        action: SuroyBakunawaActionKind.castHolyRain).state;
    expect(state.phase, SuroyBakunawaBattlePhase.finalInvocation);
    expect(state.holyRainCasts, 2);
    state = service.apply(state: state,
        action: SuroyBakunawaActionKind.fullWaterBlast).state;
    expect(state.kaptanGuard, 1);
    state = service.apply(state: state,
        action: SuroyBakunawaActionKind.kidlatSuntok).state;
    expect(state.phase, SuroyBakunawaBattlePhase.victory);
  });
}
