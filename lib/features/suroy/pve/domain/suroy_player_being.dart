enum SuroyPlayerBeingKind {
  duwende,
  aswang,
  tiyanak,
  tikbalang,
  sirena,
  kapre,
  manananggal,
}

enum SuroyPlayerBeingStatus {
  active,
  defeated,
}

class SuroyPlayerBeing {
  const SuroyPlayerBeing({
    required this.runtimeId,
    required this.kind,
    required this.hex,
    required this.maxHp,
    required this.hp,
    required this.attackDamage,
    required this.attackRange,
    this.secondaryHex,
    this.status = SuroyPlayerBeingStatus.active,
  });

  final String runtimeId;
  final SuroyPlayerBeingKind kind;
  final int hex;
  final int maxHp;
  final int hp;
  final int attackDamage;
  final int attackRange;

  /// Manananggal lower-body hex. Null for all other Beings.
  ///
  /// The upper body remains represented by [hex]. Both bodies share this
  /// Being's single HP pool and status.
  final int? secondaryHex;

  final SuroyPlayerBeingStatus status;

  bool get isActive => status == SuroyPlayerBeingStatus.active;

  bool get hasSplitBody =>
      kind == SuroyPlayerBeingKind.manananggal && secondaryHex != null;

  Set<int> get occupiedHexes => <int>{
        hex,
        if (hasSplitBody) secondaryHex!,
      };

  bool occupiesHex(int targetHex) =>
      isActive && occupiedHexes.contains(targetHex);

  SuroyPlayerBeing copyWith({
    int? hex,
    int? hp,
    int? maxHp,
    int? secondaryHex,
    SuroyPlayerBeingStatus? status,
  }) {
    return SuroyPlayerBeing(
      runtimeId: runtimeId,
      kind: kind,
      hex: hex ?? this.hex,
      maxHp: maxHp ?? this.maxHp,
      hp: hp ?? this.hp,
      attackDamage: attackDamage,
      attackRange: attackRange,
      secondaryHex: secondaryHex ?? this.secondaryHex,
      status: status ?? this.status,
    );
  }
}

class SuroyPlayerBeingStats {
  const SuroyPlayerBeingStats({
    required this.maxHp,
    required this.attackDamage,
    required this.attackRange,
  });

  final int maxHp;
  final int attackDamage;
  final int attackRange;
}

class SuroyPlayerBeingStatsCatalog {
  const SuroyPlayerBeingStatsCatalog._();

  static SuroyPlayerBeingStats forKind(SuroyPlayerBeingKind kind) {
    switch (kind) {
      case SuroyPlayerBeingKind.duwende:
        return const SuroyPlayerBeingStats(
          maxHp: 105,
          attackDamage: 10,
          attackRange: 1,
        );
      case SuroyPlayerBeingKind.aswang:
        return const SuroyPlayerBeingStats(
          maxHp: 125,
          attackDamage: 36,
          attackRange: 1,
        );
      case SuroyPlayerBeingKind.tiyanak:
        return const SuroyPlayerBeingStats(
          maxHp: 39,
          attackDamage: 10,
          attackRange: 2,
        );
      case SuroyPlayerBeingKind.tikbalang:
        return const SuroyPlayerBeingStats(
          maxHp: 110,
          attackDamage: 28,
          attackRange: 1,
        );
      case SuroyPlayerBeingKind.sirena:
        return const SuroyPlayerBeingStats(
          maxHp: 85,
          attackDamage: 10,
          attackRange: 2,
        );
      case SuroyPlayerBeingKind.kapre:
        return const SuroyPlayerBeingStats(
          maxHp: 150,
          attackDamage: 32,
          attackRange: 1,
        );
      case SuroyPlayerBeingKind.manananggal:
        return const SuroyPlayerBeingStats(
          maxHp: 100,
          attackDamage: 20,
          attackRange: 1,
        );
    }
  }
}
