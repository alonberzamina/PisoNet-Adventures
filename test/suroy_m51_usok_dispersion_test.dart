import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_terrain_dispersion.dart';

void main() {
  test('M51 overlapping Pagaspas dispersion clears whole Usok cloud', () {
    final usok = const SuroyKapreSkillState().activateUsok(
      sourceRuntimeId: 'kapre',
      centerHex: 10,
      hexes: const <int>{7, 9, 10, 11, 12, 13, 14},
    );
    const dispersion = SuroyTerrainDispersion(
      affectedHexes: <int>{10, 11},
    );

    expect(dispersion.overlaps(usok.usokHexes), isTrue);
    final cleared = usok.disperseUsokOverlapping(dispersion.affectedHexes);
    expect(cleared.hasActiveUsok, isFalse);
  });
}
