import '../../objectives/domain/suroy_objective_pressure.dart';
import '../../pve/domain/suroy_pve_combat_runtime.dart';
import '../../pve/domain/suroy_pve_enemy.dart';
import '../../pve/domain/suroy_pve_enemy_turn_engine.dart';

enum SuroyGabaPersonality {
  territorialDuwende,
  isolatedHunterAswang,
  carrierHarrierTiyanak,
  chargingTikbalang,
  waterStalkerSirena,
  zoneAnchorKapre,
}

class SuroyGabaPersonalityProfile {
  const SuroyGabaPersonalityProfile({
    required this.personality,
    required this.label,
    required this.behavior,
  });

  final SuroyGabaPersonality personality;
  final String label;
  final String behavior;
}

class SuroyReplayGabaPersonalityCatalog {
  const SuroyReplayGabaPersonalityCatalog._();

  static SuroyGabaPersonalityProfile forBeing(SuroyGabaBeingKind kind) {
    switch (kind) {
      case SuroyGabaBeingKind.duwende:
        return const SuroyGabaPersonalityProfile(
          personality: SuroyGabaPersonality.territorialDuwende,
          label: 'TERRITORIAL',
          behavior: 'Claims control terrain and resists chasing.',
        );
      case SuroyGabaBeingKind.aswang:
        return const SuroyGabaPersonalityProfile(
          personality: SuroyGabaPersonality.isolatedHunterAswang,
          label: 'ISOLATED HUNTER',
          behavior: 'Stalks the least-supported allied Being.',
        );
      case SuroyGabaBeingKind.tiyanak:
        return const SuroyGabaPersonalityProfile(
          personality: SuroyGabaPersonality.carrierHarrierTiyanak,
          label: 'CARRIER HARRIER',
          behavior: 'Prioritizes the objective carrier.',
        );
      case SuroyGabaBeingKind.tikbalang:
        return const SuroyGabaPersonalityProfile(
          personality: SuroyGabaPersonality.chargingTikbalang,
          label: 'CHARGER',
          behavior: 'Rushes clustered allied formations.',
        );
      case SuroyGabaBeingKind.sirena:
        return const SuroyGabaPersonalityProfile(
          personality: SuroyGabaPersonality.waterStalkerSirena,
          label: 'WATER STALKER',
          behavior: 'Repositions toward active Water.',
        );
      case SuroyGabaBeingKind.kapre:
        return const SuroyGabaPersonalityProfile(
          personality: SuroyGabaPersonality.zoneAnchorKapre,
          label: 'ZONE ANCHOR',
          behavior: 'Claims a control anchor and holds it.',
        );
    }
  }
}

class SuroyReplayGabaTacticalRuntime {
  const SuroyReplayGabaTacticalRuntime({
    this.rules = const SuroyPveCombatRules(),
  });

  final SuroyPveCombatRules rules;

  static const Set<int> _duwendeControlHexes = <int>{3, 5, 13, 21, 23};
  static const Set<int> _kapreAnchorHexes = <int>{5, 13, 21, 23};
  static const Set<int> _naturalWaterHexes = <int>{18};

  SuroyGabaTacticalDirectives build({
    required Iterable<SuroyPveEnemy> enemies,
    required List<SuroyPveEnemyTarget> targets,
    String? carrierBeingId,
    Set<int> activeWaterHexes = const <int>{},
  }) {
    final preferredTargets = <String, String>{};
    final moveGoals = <String, int>{};
    final hold = <String>{};
    final moveSteps = <String, int>{};
    final waterHexes = <int>{..._naturalWaterHexes, ...activeWaterHexes};

    for (final enemy in enemies.where((enemy) => enemy.isActive)) {
      switch (enemy.being) {
        case SuroyGabaBeingKind.aswang:
          final target = _isolatedTarget(enemy, targets);
          if (target != null) preferredTargets[enemy.runtimeId] = target.recipientId;
        case SuroyGabaBeingKind.tikbalang:
          final target = _clusteredTarget(enemy, targets);
          if (target != null) preferredTargets[enemy.runtimeId] = target.recipientId;
          moveSteps[enemy.runtimeId] = 2;
        case SuroyGabaBeingKind.kapre:
          final anchor = _nearestHex(enemy.hex, _kapreAnchorHexes);
          if (anchor != null) {
            moveGoals[enemy.runtimeId] = anchor;
            if (enemy.hex == anchor) hold.add(enemy.runtimeId);
          }
        case SuroyGabaBeingKind.tiyanak:
          if (carrierBeingId != null &&
              targets.any((target) => target.recipientId == carrierBeingId)) {
            preferredTargets[enemy.runtimeId] = carrierBeingId;
          }
        case SuroyGabaBeingKind.sirena:
          final water = _nearestHex(enemy.hex, waterHexes);
          if (water != null) moveGoals[enemy.runtimeId] = water;
        case SuroyGabaBeingKind.duwende:
          final control = _nearestHex(enemy.hex, _duwendeControlHexes);
          if (control != null) {
            moveGoals[enemy.runtimeId] = control;
            if (enemy.hex == control) hold.add(enemy.runtimeId);
          }
      }
    }

    return SuroyGabaTacticalDirectives(
      preferredTargetByEnemy: Map<String, String>.unmodifiable(preferredTargets),
      moveGoalHexByEnemy: Map<String, int>.unmodifiable(moveGoals),
      holdPositionEnemyIds: Set<String>.unmodifiable(hold),
      maxMoveStepsByEnemy: Map<String, int>.unmodifiable(moveSteps),
    );
  }

  SuroyPveEnemyTarget? _isolatedTarget(
    SuroyPveEnemy enemy,
    List<SuroyPveEnemyTarget> targets,
  ) {
    if (targets.isEmpty) return null;
    final ordered = [...targets]..sort((a, b) {
      final support = _adjacentSupport(a, targets)
          .compareTo(_adjacentSupport(b, targets));
      if (support != 0) return support;
      final hp = a.hp.compareTo(b.hp);
      if (hp != 0) return hp;
      final distance = rules.hexDistance3x10(enemy.hex, a.hex)
          .compareTo(rules.hexDistance3x10(enemy.hex, b.hex));
      if (distance != 0) return distance;
      return a.runtimeId.compareTo(b.runtimeId);
    });
    return ordered.first;
  }

  SuroyPveEnemyTarget? _clusteredTarget(
    SuroyPveEnemy enemy,
    List<SuroyPveEnemyTarget> targets,
  ) {
    if (targets.isEmpty) return null;
    final ordered = [...targets]..sort((a, b) {
      final support = _adjacentSupport(b, targets)
          .compareTo(_adjacentSupport(a, targets));
      if (support != 0) return support;
      final distance = rules.hexDistance3x10(enemy.hex, a.hex)
          .compareTo(rules.hexDistance3x10(enemy.hex, b.hex));
      if (distance != 0) return distance;
      return a.runtimeId.compareTo(b.runtimeId);
    });
    return ordered.first;
  }

  int _adjacentSupport(
    SuroyPveEnemyTarget target,
    List<SuroyPveEnemyTarget> targets,
  ) =>
      targets
          .where((other) => other.recipientId != target.recipientId)
          .where((other) => rules.hexDistance3x10(target.hex, other.hex) <= 1)
          .map((other) => other.recipientId)
          .toSet()
          .length;

  int? _nearestHex(int origin, Set<int> candidates) {
    if (candidates.isEmpty) return null;
    final ordered = candidates.toList()..sort((a, b) {
      final distance = rules.hexDistance3x10(origin, a)
          .compareTo(rules.hexDistance3x10(origin, b));
      if (distance != 0) return distance;
      return a.compareTo(b);
    });
    return ordered.first;
  }
}
