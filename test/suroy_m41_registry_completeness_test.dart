import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_canonical_skill_registry.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

void main() {
  test('M41 every Suroy Being has exactly one canonical basic attack', () {
    for (final kind in SuroyPlayerBeingKind.values) {
      final skills = SuroyCanonicalSkillRegistry.forKind(kind);
      expect(skills, isNotEmpty, reason: kind.name);
      expect(
        skills.where(
          (skill) => skill.role == SuroyCanonicalSkillRole.basicAttack,
        ),
        hasLength(1),
        reason: kind.name,
      );
    }
  });
}
