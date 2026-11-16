import 'package:flutter/foundation.dart';

/// Stable identifiers for approved personalized combat states.
///
/// This milestone defines transport-safe contracts only. Being-specific
/// milestones will activate their behavior one kit at a time.
enum PersonalizedCombatStatusKind {
  taeThrowAttackDenied,
  nakalinis,
  luringSongMoveDenied,
  songResistance,
  paikotIkot,
  nakatunton,
  balatKayo,
  lantad,
  pahintulot,
  salag,
  nagAabang,
  nakaugat,
  nakakubli,
  punsoMoveDenied,
  tabiTabiShield,
}

enum CombatExpiryClock {
  roundTransition,
  sourceTurnStart,
  targetTurnEnd,
}

@immutable
class PersonalizedCombatStatus {
  const PersonalizedCombatStatus({
    required this.kind,
    required this.sourceInstanceId,
    required this.targetInstanceId,
    required this.expiryClock,
    required this.remainingTicks,
  }) : assert(remainingTicks > 0);

  final PersonalizedCombatStatusKind kind;
  final String sourceInstanceId;
  final String targetInstanceId;
  final CombatExpiryClock expiryClock;
  final int remainingTicks;

  PersonalizedCombatStatus withRemainingTicks(int value) =>
      PersonalizedCombatStatus(
        kind: kind,
        sourceInstanceId: sourceInstanceId,
        targetInstanceId: targetInstanceId,
        expiryClock: expiryClock,
        remainingTicks: value,
      );

  Map<String, Object?> toJson() => <String, Object?>{
        'kind': kind.name,
        'sourceInstanceId': sourceInstanceId,
        'targetInstanceId': targetInstanceId,
        'expiryClock': expiryClock.name,
        'remainingTicks': remainingTicks,
      };

  factory PersonalizedCombatStatus.fromJson(Map<String, Object?> json) =>
      PersonalizedCombatStatus(
        kind: PersonalizedCombatStatusKind.values.byName(
          json['kind']! as String,
        ),
        sourceInstanceId: json['sourceInstanceId']! as String,
        targetInstanceId: json['targetInstanceId']! as String,
        expiryClock: CombatExpiryClock.values.byName(
          json['expiryClock']! as String,
        ),
        remainingTicks: json['remainingTicks']! as int,
      );
}

enum TemporaryTerrainKind {
  flashFloodWater,
  kapreUsok,
  malinawNaHangin,
  punso,
}

@immutable
class TemporaryTerrainEffect {
  const TemporaryTerrainEffect({
    required this.effectId,
    required this.kind,
    required this.sourceInstanceId,
    required this.ownerId,
    required this.hexes,
    required this.expiryClock,
    required this.remainingTicks,
  }) : assert(remainingTicks > 0);

  final String effectId;
  final TemporaryTerrainKind kind;
  final String sourceInstanceId;
  final String ownerId;
  final Set<int> hexes;
  final CombatExpiryClock expiryClock;
  final int remainingTicks;

  TemporaryTerrainEffect withRemainingTicks(int value) =>
      TemporaryTerrainEffect(
        effectId: effectId,
        kind: kind,
        sourceInstanceId: sourceInstanceId,
        ownerId: ownerId,
        hexes: hexes,
        expiryClock: expiryClock,
        remainingTicks: value,
      );

  Map<String, Object?> toJson() => <String, Object?>{
        'effectId': effectId,
        'kind': kind.name,
        'sourceInstanceId': sourceInstanceId,
        'ownerId': ownerId,
        'hexes': hexes.toList()..sort(),
        'expiryClock': expiryClock.name,
        'remainingTicks': remainingTicks,
      };

  factory TemporaryTerrainEffect.fromJson(Map<String, Object?> json) =>
      TemporaryTerrainEffect(
        effectId: json['effectId']! as String,
        kind: TemporaryTerrainKind.values.byName(json['kind']! as String),
        sourceInstanceId: json['sourceInstanceId']! as String,
        ownerId: json['ownerId']! as String,
        hexes: (json['hexes']! as List<Object?>).cast<int>().toSet(),
        expiryClock: CombatExpiryClock.values.byName(
          json['expiryClock']! as String,
        ),
        remainingTicks: json['remainingTicks']! as int,
      );
}

enum ManananggalBodyPart { upper, lower }

/// Transport-safe identity for one approved split Manananggal summon.
@immutable
class ManananggalSplitBodyState {
  const ManananggalSplitBodyState({
    required this.linkId,
    required this.ownerId,
    required this.upperInstanceId,
    required this.lowerInstanceId,
    required this.sharedHp,
    required this.maxHp,
  })  : assert(sharedHp >= 0),
        assert(sharedHp <= maxHp),
        assert(maxHp > 0);

  final String linkId;
  final String ownerId;
  final String upperInstanceId;
  final String lowerInstanceId;
  final int sharedHp;
  final int maxHp;

  bool get isDefeated => sharedHp <= 0;

  ManananggalSplitBodyState takeDamage(
    int baseDamage,
    ManananggalBodyPart bodyPart,
  ) {
    final applied = bodyPart == ManananggalBodyPart.lower
        ? (baseDamage * 3 + 1) ~/ 2
        : baseDamage;
    return ManananggalSplitBodyState(
      linkId: linkId,
      ownerId: ownerId,
      upperInstanceId: upperInstanceId,
      lowerInstanceId: lowerInstanceId,
      sharedHp: (sharedHp - applied).clamp(0, maxHp).toInt(),
      maxHp: maxHp,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'linkId': linkId,
        'ownerId': ownerId,
        'upperInstanceId': upperInstanceId,
        'lowerInstanceId': lowerInstanceId,
        'sharedHp': sharedHp,
        'maxHp': maxHp,
      };

  factory ManananggalSplitBodyState.fromJson(Map<String, Object?> json) =>
      ManananggalSplitBodyState(
        linkId: json['linkId']! as String,
        ownerId: json['ownerId']! as String,
        upperInstanceId: json['upperInstanceId']! as String,
        lowerInstanceId: json['lowerInstanceId']! as String,
        sharedHp: json['sharedHp']! as int,
        maxHp: json['maxHp']! as int,
      );
}
