import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_canonical_skill_registry.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

void main() {
  test('M41 canonical skill IDs are globally unique', () {
    final ids = <String>[];
    for (final kind in SuroyPlayerBeingKind.values) {
      ids.addAll(
        SuroyCanonicalSkillRegistry.forKind(kind).map((skill) => skill.id),
      );
    }

    expect(ids.toSet(), hasLength(ids.length));
    expect(ids, hasLength(20));
  });
}
