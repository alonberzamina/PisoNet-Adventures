import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_being_stats.dart';

void main() {
  test('M47 Suroy GABA attack-band profiles are explicit', () {
    expect(
      SuroyPveBeingStatsCatalog.forBeing(SuroyGabaBeingKind.duwende)
          .attackBand,
      SuroyPveAttackBand.range1,
    );
    expect(
      SuroyPveBeingStatsCatalog.forBeing(SuroyGabaBeingKind.aswang)
          .attackBand,
      SuroyPveAttackBand.melee,
    );
    expect(
      SuroyPveBeingStatsCatalog.forBeing(SuroyGabaBeingKind.tiyanak)
          .attackBand,
      SuroyPveAttackBand.range2,
    );
    expect(
      SuroyPveBeingStatsCatalog.forBeing(SuroyGabaBeingKind.tikbalang)
          .attackBand,
      SuroyPveAttackBand.melee,
    );
    expect(
      SuroyPveBeingStatsCatalog.forBeing(SuroyGabaBeingKind.sirena)
          .attackBand,
      SuroyPveAttackBand.range2,
    );
    expect(
      SuroyPveBeingStatsCatalog.forBeing(SuroyGabaBeingKind.kapre)
          .attackBand,
      SuroyPveAttackBand.melee,
    );
  });
}
