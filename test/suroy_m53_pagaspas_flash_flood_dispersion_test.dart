import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_terrain_dispersion.dart';

void main() {
  test('M53 overlapping Pagaspas disperses whole Flash Flood field', () {
    final state = const SuroySirenaSkillState().activateFlashFlood(
      runtimeId: 'sirena',
      centerHex: 10,
      hexes: const <int>{6, 7, 9, 10, 11, 12, 13},
    );

    final next = state.disperseFlashFloodOverlapping(
      const SuroyTerrainDispersion(affectedHexes: <int>{10, 11}),
    );

    expect(next.hasActiveFlashFlood('sirena'), isFalse);
  });
}
