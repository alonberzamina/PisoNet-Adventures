import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_special_skill.dart';

void main() {
  test('M41 Tiyanak Suroy specials use canonical stable IDs', () {
    expect(SuroyTiyanakSkillCatalog.taeThrow.id, 'tiyanak_tae_throw');
    expect(SuroyTiyanakSkillCatalog.taeThrow.name, 'Tae Throw');
    expect(SuroyTiyanakSkillCatalog.bakho.id, 'tiyanak_cry');
    expect(SuroyTiyanakSkillCatalog.bakho.name, 'Bakho');
  });
}
