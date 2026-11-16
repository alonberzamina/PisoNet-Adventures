import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_bakunawa_final_battle.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_bakunawa_final_battle_runtime.dart';

void main() {
  test('Court follows two rains, Bakunawa blast and final Kidlat', () {
    const runtime = SuroyBakunawaFinalBattleRuntime();
    var state = runtime.begin(runtime.create());
    expect(state.holyRainReady, isTrue);
    state = runtime.castHolyRain(state);
    expect(state.battle.phase, SuroyBakunawaBattlePhase.exposed);
    expect(state.holyRainReady, isFalse);
    state = runtime.fullWaterBlast(state);
    expect(state.holyRainReady, isTrue);
    state = runtime.castHolyRain(state);
    expect(state.bakunawaFullyManifested, isTrue);
    expect(state.battle.kaptanGuard, 2);
    expect(state.pendingBakunawaTurn, isTrue);
    state = runtime.fullWaterBlast(state);
    expect(state.battle.kaptanGuard, 1);
    expect(runtime.kidlatSuntok(state, unitId: 'gaba_bakunawa',
        visibleHexes: const <int>{}), same(state));
    state = runtime.kidlatSuntok(state, unitId: 'gaba_bakunawa',
        visibleHexes: const <int>{26});
    expect(state.battle.phase, SuroyBakunawaBattlePhase.victory);
  });
}
