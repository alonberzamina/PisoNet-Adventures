enum DulaAiActionKind {
  summon,
  move,
  attackBeing,
  attackZone,
  attackPlayer,
  deployTrap,
  activatePower,
  acceptTrap,
  declineTrap,
  activateReactiveTrap,
  endTurn,
}

/// Immutable command considered by Dula AI. Execution is deliberately deferred
/// to a later milestone so every command can be revalidated by the live match.
class DulaAiAction implements Comparable<DulaAiAction> {
  const DulaAiAction({
    required this.kind,
    this.actorInstanceId,
    this.beingId,
    this.attackId,
    this.targetInstanceId,
    this.targetPlayerId,
    this.destinationZone,
    this.targetZone,
    this.globalHex,
    this.trapId,
    this.powerId,
  });

  final DulaAiActionKind kind;
  final String? actorInstanceId;
  final String? beingId;
  final String? attackId;
  final String? targetInstanceId;
  final String? targetPlayerId;
  final int? destinationZone;
  final int? targetZone;
  final int? globalHex;
  final String? trapId;
  final String? powerId;

  String get stableKey => <Object?>[
        kind.index.toString().padLeft(2, '0'),
        actorInstanceId,
        beingId,
        attackId,
        targetInstanceId,
        targetPlayerId,
        destinationZone,
        targetZone,
        globalHex,
        trapId,
        powerId,
      ].map((value) => value ?? '').join('|');

  @override
  int compareTo(DulaAiAction other) => stableKey.compareTo(other.stableKey);

  @override
  bool operator ==(Object other) =>
      other is DulaAiAction && stableKey == other.stableKey;

  @override
  int get hashCode => stableKey.hashCode;

  @override
  String toString() => stableKey;
}
