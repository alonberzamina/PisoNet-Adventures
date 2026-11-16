import 'suroy_player_being.dart';

class SuroyPlayerPartyState {
  const SuroyPlayerPartyState({
    this.beings = const <String, SuroyPlayerBeing>{},
    this.nextOrdinal = 1,
  });

  final Map<String, SuroyPlayerBeing> beings;
  final int nextOrdinal;

  Iterable<SuroyPlayerBeing> get activeBeings =>
      beings.values.where((being) => being.isActive);

  SuroyPlayerBeing? get firstActive =>
      activeBeings.isEmpty ? null : activeBeings.first;
}

class SuroyPlayerPartyRuntime {
  const SuroyPlayerPartyRuntime();

  SuroyPlayerPartyState manifest({
    required SuroyPlayerPartyState state,
    required SuroyPlayerBeingKind kind,
    required int hex,
  }) {
    final stats = SuroyPlayerBeingStatsCatalog.forKind(kind);
    final id = 'player_${kind.name}_${state.nextOrdinal}';
    final being = SuroyPlayerBeing(
      runtimeId: id,
      kind: kind,
      hex: hex,
      maxHp: stats.maxHp,
      hp: stats.maxHp,
      attackDamage: stats.attackDamage,
      attackRange: stats.attackRange,
      secondaryHex:
          kind == SuroyPlayerBeingKind.manananggal ? hex : null,
    );

    return SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        ...state.beings,
        id: being,
      },
      nextOrdinal: state.nextOrdinal + 1,
    );
  }

  SuroyPlayerPartyState move({
    required SuroyPlayerPartyState state,
    required String runtimeId,
    required int destinationHex,
  }) {
    final being = state.beings[runtimeId];
    if (being == null || !being.isActive) return state;

    return SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        ...state.beings,
        runtimeId: being.copyWith(hex: destinationHex),
      },
      nextOrdinal: state.nextOrdinal,
    );
  }

  SuroyPlayerPartyState heal({
    required SuroyPlayerPartyState state,
    required String runtimeId,
    required int amount,
  }) {
    final being = state.beings[runtimeId];
    if (being == null || !being.isActive || amount <= 0) return state;

    final nextHp = (being.hp + amount).clamp(0, being.maxHp).toInt();
    if (nextHp == being.hp) return state;

    return SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        ...state.beings,
        runtimeId: being.copyWith(hp: nextHp),
      },
      nextOrdinal: state.nextOrdinal,
    );
  }

  SuroyPlayerPartyState applyDamage({
    required SuroyPlayerPartyState state,
    required String runtimeId,
    required int damage,
  }) {
    final being = state.beings[runtimeId];
    if (being == null || !being.isActive) return state;

    final safeDamage = damage < 0 ? 0 : damage;
    final nextHp = (being.hp - safeDamage).clamp(0, being.maxHp);
    final status = nextHp == 0
        ? SuroyPlayerBeingStatus.defeated
        : SuroyPlayerBeingStatus.active;

    return SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        ...state.beings,
        runtimeId: being.copyWith(
          hp: nextHp,
          status: status,
        ),
      },
      nextOrdinal: state.nextOrdinal,
    );
  }
}
