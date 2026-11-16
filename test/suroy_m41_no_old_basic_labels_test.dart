import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_canonical_skill_registry.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_basic_attack.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

void main() {
  test('M41 old prototype labels are not exposed as Suroy basic attacks', () {
    for (final kind in SuroyPlayerBeingKind.values) {
      final attack = SuroyPlayerBasicAttackCatalog.forKind(kind);
      expect(
        SuroyCanonicalSkillRegistry.legacyPrototypeDisplayNames
            .contains(attack.name),
        isFalse,
        reason: kind.name,
      );
    }
  });
}
