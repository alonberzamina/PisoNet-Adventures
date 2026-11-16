import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_bakunawa_final_battle_runtime.dart';

void main() {
  test('M24 begin battle spawns authored GABA wave units', () {
    const runtime = SuroyBakunawaFinalBattleRuntime();
    final state = runtime.begin(runtime.create());

    expect(state.units, isNotEmpty);
    expect(state.units.first.wave, 1);
    expect(state.units.first.beingId, isNotEmpty);
  });
}
