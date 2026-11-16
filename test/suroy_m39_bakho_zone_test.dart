import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_special_skill.dart';

void main() {
  test('M39 Bakho zone is Tiyanak hex plus radius-1 adjacent hexes', () {
    const tiyanak = SuroyPlayerBeing(
      runtimeId: 'tiyanak',
      kind: SuroyPlayerBeingKind.tiyanak,
      hex: 13,
      maxHp: 35,
      hp: 35,
      attackDamage: 10,
      attackRange: 2,
    );

    final zone = const SuroyTiyanakSkillRuntime().bakhoZone(
      tiyanak: tiyanak,
      adjacency: const <int, Set<int>>{
        13: <int>{9, 10, 12, 14, 15, 16},
      },
    );

    expect(zone, <int>{9, 10, 12, 13, 14, 15, 16});
  });
}
