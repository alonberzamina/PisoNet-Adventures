import 'suroy_player_being.dart';
import 'suroy_pve_combat_runtime.dart';
import 'suroy_pve_enemy.dart';
import 'suroy_pve_runtime.dart';
import 'suroy_sirena_skill_contract.dart';
import 'suroy_sirena_skill_state.dart';

enum SuroySirenaSkillResultKind {
  applied,
  invalidUser,
  invalidTarget,
  outOfRange,
  blocked,
  cooldown,
  activeTerrain,
}

class SuroySirenaAttackResult {
  const SuroySirenaAttackResult({
    required this.kind,
    required this.pveState,
    required this.message,
    this.damageApplied = 0,
  });

  final SuroySirenaSkillResultKind kind;
  final SuroyPveRuntimeState pveState;
  final String message;
  final int damageApplied;

  bool get applied => kind == SuroySirenaSkillResultKind.applied;
}

class SuroySirenaFlashFloodResult {
  const SuroySirenaFlashFloodResult({
    required this.kind,
    required this.skillState,
    required this.message,
    this.affectedHexes = const <int>{},
  });

  final SuroySirenaSkillResultKind kind;
  final SuroySirenaSkillState skillState;
  final String message;
  final Set<int> affectedHexes;

  bool get applied => kind == SuroySirenaSkillResultKind.applied;
}

class SuroySirenaLuringSongResult {
  const SuroySirenaLuringSongResult({
    required this.kind,
    required this.pveState,
    required this.skillState,
    required this.message,
    this.destinationHex,
  });

  final SuroySirenaSkillResultKind kind;
  final SuroyPveRuntimeState pveState;
  final SuroySirenaSkillState skillState;
  final String message;
  final int? destinationHex;

  bool get applied => kind == SuroySirenaSkillResultKind.applied;
}

class SuroySirenaWaterTravelResult {
  const SuroySirenaWaterTravelResult({
    required this.allowed,
    required this.message,
    this.path = const <int>[],
  });

  final bool allowed;
  final String message;
  final List<int> path;
}

class SuroySirenaSkillRuntime {
  const SuroySirenaSkillRuntime({
    this.combat = const SuroyPveCombatRuntime(),
    this.rules = const SuroyPveCombatRules(),
  });

  final SuroyPveCombatRuntime combat;
  final SuroyPveCombatRules rules;

  SuroySirenaAttackResult useBuntotHampas({
    required SuroyPlayerBeing attacker,
    required SuroyPveRuntimeState pveState,
    required String targetId,
  }) {
    if (!attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.sirena) {
      return SuroySirenaAttackResult(
        kind: SuroySirenaSkillResultKind.invalidUser,
        pveState: pveState,
        message: 'Only an active Sirena can use Buntot-Hampas.',
      );
    }

    final target = pveState.enemies[targetId];
    if (target == null || !target.isActive) {
      return SuroySirenaAttackResult(
        kind: SuroySirenaSkillResultKind.invalidTarget,
        pveState: pveState,
        message: 'Choose an active GABA Being.',
      );
    }

    final result = combat.playerAttack(
      state: pveState,
      playerHex: attacker.hex,
      targetId: targetId,
      damage: SuroySirenaSkillContract.buntotHampasDamage,
      range: SuroySirenaSkillContract.buntotHampasRange,
    );

    if (result.kind == SuroyPveCombatActionKind.invalidTarget) {
      return SuroySirenaAttackResult(
        kind: SuroySirenaSkillResultKind.outOfRange,
        pveState: pveState,
        message: 'Buntot-Hampas target is out of melee range.',
      );
    }

    return SuroySirenaAttackResult(
      kind: SuroySirenaSkillResultKind.applied,
      pveState: result.state,
      damageApplied: result.damageApplied,
      message:
          'Buntot-Hampas dealt ${result.damageApplied} damage.',
    );
  }

  SuroySirenaFlashFloodResult useFlashFlood({
    required SuroyPlayerBeing attacker,
    required SuroySirenaSkillState skillState,
    required int targetHex,
    required List<int> accessibleHexes,
  }) {
    if (!attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.sirena) {
      return SuroySirenaFlashFloodResult(
        kind: SuroySirenaSkillResultKind.invalidUser,
        skillState: skillState,
        message: 'Only an active Sirena can use Flash Flood.',
      );
    }

    if (skillState.hasActiveFlashFlood(attacker.runtimeId)) {
      return SuroySirenaFlashFloodResult(
        kind: SuroySirenaSkillResultKind.activeTerrain,
        skillState: skillState,
        message: 'Sirena already has an active Flash Flood.',
      );
    }

    if (rules.hexDistance3x10(attacker.hex, targetHex) >
        SuroySirenaSkillContract.flashFloodRange) {
      return SuroySirenaFlashFloodResult(
        kind: SuroySirenaSkillResultKind.outOfRange,
        skillState: skillState,
        message: 'Flash Flood target is out of Range 1.',
      );
    }

    final accessible = accessibleHexes.toSet();
    final footprint = <int>{
      for (final hex in accessibleHexes)
        if (rules.hexDistance3x10(targetHex, hex) <=
            SuroySirenaSkillContract.flashFloodRadius)
          hex,
    };

    // M77.29: mirror frozen Dula Flash Flood. Unlike Usok, Flash Flood does
    // not require a complete seven-hex footprint; valid Court edges clip
    // naturally to the center plus whatever adjacent Court hexes exist.
    if (!accessible.contains(targetHex)) {
      return SuroySirenaFlashFloodResult(
        kind: SuroySirenaSkillResultKind.blocked,
        skillState: skillState,
        message: 'Flash Flood target is not on a legal Court hex.',
      );
    }

    final next = skillState.activateFlashFlood(
      runtimeId: attacker.runtimeId,
      centerHex: targetHex,
      hexes: footprint,
    );

    return SuroySirenaFlashFloodResult(
      kind: SuroySirenaSkillResultKind.applied,
      skillState: next,
      affectedHexes: Set<int>.unmodifiable(footprint),
      message:
          'Flash Flood created ${footprint.length} Water hexes for '
          '${SuroySirenaSkillContract.flashFloodDurationRoundTransitions} rounds.',
    );
  }

  SuroySirenaLuringSongResult useLuringSong({
    required SuroyPlayerBeing attacker,
    required SuroyPveRuntimeState pveState,
    required SuroySirenaSkillState skillState,
    required String targetId,
    required int round,
    required List<int> accessibleHexes,
    Set<int> alliedOccupiedHexes = const <int>{},
  }) {
    if (!attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.sirena) {
      return SuroySirenaLuringSongResult(
        kind: SuroySirenaSkillResultKind.invalidUser,
        pveState: pveState,
        skillState: skillState,
        message: 'Only an active Sirena can use Luring Song.',
      );
    }

    if (skillState.isLuringSongOnCooldown(attacker.runtimeId, round)) {
      final ready = skillState.luringSongReadyRound(attacker.runtimeId) ?? round;
      return SuroySirenaLuringSongResult(
        kind: SuroySirenaSkillResultKind.cooldown,
        pveState: pveState,
        skillState: skillState,
        message: 'Luring Song is unavailable until ROUND $ready.',
      );
    }

    final target = pveState.enemies[targetId];
    if (target == null || !target.isActive) {
      return SuroySirenaLuringSongResult(
        kind: SuroySirenaSkillResultKind.invalidTarget,
        pveState: pveState,
        skillState: skillState,
        message: 'Choose an active GABA Being.',
      );
    }

    final distance = rules.hexDistance3x10(attacker.hex, target.hex);
    // M77.26: Dula exact-hex Range 2 spans non-adjacent distances 2..3.
    // Adjacent targets stay illegal; targets beyond the Range-2 boundary stay
    // out of range.
    if (distance <= 1 ||
        distance > SuroySirenaSkillContract.luringSongRange) {
      return SuroySirenaLuringSongResult(
        kind: SuroySirenaSkillResultKind.outOfRange,
        pveState: pveState,
        skillState: skillState,
        message:
            'Luring Song requires a non-adjacent enemy within Range 2.',
      );
    }

    final occupiedByEnemies = <int>{
      for (final enemy in pveState.activeEnemies)
        if (enemy.runtimeId != targetId) enemy.hex,
    };

    final candidates = accessibleHexes
        .where(
          (hex) =>
              rules.hexDistance3x10(target.hex, hex) ==
              SuroySirenaSkillContract.luringSongPullHexes,
        )
        .where(
          (hex) =>
              rules.hexDistance3x10(attacker.hex, hex) < distance,
        )
        .where((hex) => !alliedOccupiedHexes.contains(hex))
        .where((hex) => !occupiedByEnemies.contains(hex))
        .toList()
      ..sort((a, b) {
        final distanceOrder = rules
            .hexDistance3x10(attacker.hex, a)
            .compareTo(rules.hexDistance3x10(attacker.hex, b));
        return distanceOrder != 0 ? distanceOrder : a.compareTo(b);
      });

    if (candidates.isEmpty) {
      return SuroySirenaLuringSongResult(
        kind: SuroySirenaSkillResultKind.blocked,
        pveState: pveState,
        skillState: skillState,
        message: 'Luring Song has no legal empty pull destination.',
      );
    }

    final destination = candidates.first;
    final movedTarget = target.copyWith(hex: destination);
    final nextPve = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{
        ...pveState.enemies,
        targetId: movedTarget,
      },
      waves: pveState.waves,
      completedWaveIds: pveState.completedWaveIds,
      nextRuntimeOrdinal: pveState.nextRuntimeOrdinal,
    );

    return SuroySirenaLuringSongResult(
      kind: SuroySirenaSkillResultKind.applied,
      pveState: nextPve,
      skillState: skillState.useLuringSong(
        runtimeId: attacker.runtimeId,
        round: round,
      ),
      destinationHex: destination,
      message:
          'Luring Song pulled the target to HEX ${destination + 1}.',
    );
  }

  SuroySirenaWaterTravelResult validateWaterTravel({
    required int originHex,
    required int destinationHex,
    required Map<int, Set<int>> adjacency,
    required Set<int> waterHexes,
    required Set<int> blockedHexes,
  }) {
    if (!waterHexes.contains(originHex) ||
        !waterHexes.contains(destinationHex)) {
      return const SuroySirenaWaterTravelResult(
        allowed: false,
        message: 'Water Travel requires Water at origin and destination.',
      );
    }

    if (blockedHexes.contains(destinationHex)) {
      return const SuroySirenaWaterTravelResult(
        allowed: false,
        message: 'Water Travel destination is occupied.',
      );
    }

    final queue = <List<int>>[
      <int>[originHex],
    ];
    final visited = <int>{originHex};

    while (queue.isNotEmpty) {
      final path = queue.removeAt(0);
      final current = path.last;
      final traveled = path.length - 1;

      if (current == destinationHex) {
        return SuroySirenaWaterTravelResult(
          allowed: traveled <=
              SuroySirenaSkillContract.waterTravelMaxHexes,
          path: List<int>.unmodifiable(path),
          message: traveled <=
                  SuroySirenaSkillContract.waterTravelMaxHexes
              ? 'Water Travel route accepted.'
              : 'Water Travel exceeds the Suroy movement limit.',
        );
      }

      if (traveled >=
          SuroySirenaSkillContract.waterTravelMaxHexes) {
        continue;
      }

      final nextHexes = (adjacency[current] ?? const <int>{}).toList()
        ..sort();
      for (final next in nextHexes) {
        if (visited.contains(next) ||
            !waterHexes.contains(next) ||
            (blockedHexes.contains(next) &&
                next != destinationHex)) {
          continue;
        }
        visited.add(next);
        queue.add(<int>[...path, next]);
      }
    }

    return const SuroySirenaWaterTravelResult(
      allowed: false,
      message: 'No connected Water route reaches that destination.',
    );
  }
}
