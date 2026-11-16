import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_cross_being_interaction_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_terrain_dispersion.dart';

void main() {
  test('M55 non-overlapping Pagaspas preserves unrelated terrain', () {
    final kapre = const SuroyKapreSkillState().activateUsok(
      sourceRuntimeId: 'kapre',
      centerHex: 1,
      hexes: const <int>{0, 1, 2, 3},
    );
    final sirena = const SuroySirenaSkillState().activateFlashFlood(
      runtimeId: 'sirena',
      centerHex: 20,
      hexes: const <int>{18, 19, 20, 21, 22},
    );

    final result = const SuroyCrossBeingInteractionRuntime()
        .resolvePagaspasTerrain(
      kapreState: kapre,
      sirenaState: sirena,
      dispersion: const SuroyTerrainDispersion(
        affectedHexes: <int>{10, 11},
      ),
    );

    expect(result.usokDispersed, isFalse);
    expect(result.flashFloodDispersed, isFalse);
    expect(result.kapreState.hasActiveUsok, isTrue);
    expect(result.sirenaState.hasActiveFlashFlood('sirena'), isTrue);
  });
}
