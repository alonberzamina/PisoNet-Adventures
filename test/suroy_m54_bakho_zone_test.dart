import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_special_skill.dart';

void main() {
  test('M54 Bakho remains Tiyanak hex plus connected adjacent mobility zone', () {
    const tiyanak = SuroyPlayerBeing(
      runtimeId: 'tiyanak',
      kind: SuroyPlayerBeingKind.tiyanak,
      hex: 10,
      maxHp: 39,
      hp: 39,
      attackDamage: 10,
      attackRange: 1,
    );

    final zone = const SuroyTiyanakSkillRuntime().bakhoZone(
      tiyanak: tiyanak,
      adjacency: const <int, Set<int>>{
        10: <int>{6, 7, 9, 11, 12, 13},
      },
    );

    expect(zone, const <int>{6, 7, 9, 10, 11, 12, 13});
  });
}
