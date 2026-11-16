import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_basic_attack.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

void main() {
  test('M41 Suroy basic attack labels use revised canonical names', () {
    const expected = <SuroyPlayerBeingKind, String>{
      SuroyPlayerBeingKind.aswang: 'Kalmot',
      SuroyPlayerBeingKind.tikbalang: 'Sipa',
      SuroyPlayerBeingKind.kapre: 'Hampas',
      SuroyPlayerBeingKind.manananggal: 'Dagit',
      SuroyPlayerBeingKind.duwende: 'Pitik-Bato',
      SuroyPlayerBeingKind.sirena: 'Buntot-Hampas',
      SuroyPlayerBeingKind.tiyanak: 'Kagat',
    };

    for (final entry in expected.entries) {
      expect(SuroyPlayerBasicAttackCatalog.forKind(entry.key).name, entry.value);
    }
  });
}
