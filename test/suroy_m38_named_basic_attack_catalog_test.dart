import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_basic_attack.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

void main() {
  test('M38 exposes the established basic attack name for every Suroy Being', () {
    const expected = <SuroyPlayerBeingKind, String>{
      SuroyPlayerBeingKind.aswang: 'Kalmot',
      SuroyPlayerBeingKind.duwende: 'Pitik-Bato',
      SuroyPlayerBeingKind.kapre: 'Hampas',
      SuroyPlayerBeingKind.manananggal: 'Dagit',
      SuroyPlayerBeingKind.sirena: 'Buntot-Hampas',
      SuroyPlayerBeingKind.tikbalang: 'Sipa',
      SuroyPlayerBeingKind.tiyanak: 'Kagat',
    };

    for (final entry in expected.entries) {
      expect(
        SuroyPlayerBasicAttackCatalog.forKind(entry.key).name,
        entry.value,
      );
    }
  });
}
