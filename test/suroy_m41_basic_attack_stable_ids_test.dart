import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_basic_attack.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

void main() {
  test('M41 revised display names preserve stable existing basic IDs', () {
    const expected = <SuroyPlayerBeingKind, String>{
      SuroyPlayerBeingKind.aswang: 'aswang_claw',
      SuroyPlayerBeingKind.tikbalang: 'tikbalang_wild_kick',
      SuroyPlayerBeingKind.kapre: 'kapre_heavy_strike',
      SuroyPlayerBeingKind.manananggal: 'manananggal_talon_slash',
      SuroyPlayerBeingKind.duwende: 'duwende_stone_toss',
      SuroyPlayerBeingKind.sirena: 'sirena_claw',
      SuroyPlayerBeingKind.tiyanak: 'tiyanak_kagat',
    };

    for (final entry in expected.entries) {
      expect(SuroyPlayerBasicAttackCatalog.forKind(entry.key).id, entry.value);
    }
  });
}
