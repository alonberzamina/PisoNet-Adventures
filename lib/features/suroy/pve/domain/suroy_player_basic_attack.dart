import 'suroy_canonical_skill_registry.dart';
import 'suroy_player_being.dart';

class SuroyPlayerBasicAttack {
  const SuroyPlayerBasicAttack({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}

class SuroyPlayerBasicAttackCatalog {
  const SuroyPlayerBasicAttackCatalog._();

  static SuroyPlayerBasicAttack forKind(SuroyPlayerBeingKind kind) {
    final canonical = SuroyCanonicalSkillRegistry.basicForKind(kind);
    return SuroyPlayerBasicAttack(
      id: canonical.id,
      name: canonical.name,
    );
  }
}
