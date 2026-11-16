enum AttackRange {
  melee,
  range1,
  range2,
}

enum AreaPattern {
  single,
  zone,
  zoneAndAdjacent,
}

enum AttackEffectType {
  damage,
  control,
  buff,
  heal,
  terrain,
}

class BeingAttack {
  const BeingAttack({
    required this.id,
    required this.name,
    required this.range,
    required this.area,
    required this.effectType,
    required this.damage,
    this.playerReach = false,
    this.description = '',
  });

  final String id;
  final String name;
  final AttackRange range;
  final AreaPattern area;
  final AttackEffectType effectType;
  final int damage;

  /// True only when this attack may directly declare the opposing Player
  /// as its primary target, provided tactical-zone reach is satisfied.
  final bool playerReach;

  final String description;

  int get maxZoneDistance => switch (range) {
        AttackRange.melee => 0,
        AttackRange.range1 => 1,
        AttackRange.range2 => 2,
      };

  bool canReachZoneDistance(int distance) =>
      distance >= 0 && distance <= maxZoneDistance;
}
