import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_cross_being_interaction_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_terrain_dispersion.dart';

void main() {
  test('M55 one Pagaspas footprint disperses overlapping Usok and Flash Flood', () {
    final kapre = const SuroyKapreSkillState().activateUsok(
      sourceRuntimeId: 'kapre',
      centerHex: 10,
      hexes: const <int>{7, 9, 10, 11, 12, 13, 14},
    );
    final sirena = const SuroySirenaSkillState().activateFlashFlood(
      runtimeId: 'sirena',
      centerHex: 11,
      hexes: const <int>{8, 10, 11, 12, 13, 14, 15},
    );

    final result = const SuroyCrossBeingInteractionRuntime()
        .resolvePagaspasTerrain(
      kapreState: kapre,
      sirenaState: sirena,
      dispersion: const SuroyTerrainDispersion(
        affectedHexes: <int>{10, 11},
      ),
    );

    expect(result.usokDispersed, isTrue);
    expect(result.flashFloodDispersed, isTrue);
    expect(result.kapreState.hasActiveUsok, isFalse);
    expect(result.sirenaState.hasActiveFlashFlood('sirena'), isFalse);
  });
}
