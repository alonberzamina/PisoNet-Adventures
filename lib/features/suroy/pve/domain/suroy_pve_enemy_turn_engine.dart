import '../../objectives/domain/suroy_book1_endgame_siege_contract.dart';
import '../../court/domain/suroy_hex_rules.dart';
import '../../objectives/domain/suroy_objective_pressure.dart';
import 'suroy_pve_being_stats.dart';
import 'suroy_gaba_modifier_runtime.dart';
import 'suroy_pve_combat_runtime.dart';
import 'suroy_pve_enemy.dart';
import 'suroy_pve_runtime.dart';
import 'suroy_pve_status_state.dart';
import 'suroy_kapre_skill_state.dart';

enum SuroyPveEnemyTurnKind {
  none,
  move,
  attack,
}

class SuroyPveEnemyTarget {
  const SuroyPveEnemyTarget({
    required this.runtimeId,
    required this.hex,
    required this.hp,
    this.damageRecipientId,
    this.damageMultiplierPercent = 100,
    this.rangedAttackPriority = false,
  });

  /// Physical target identity used for deterministic target ordering.
  final String runtimeId;
  final int hex;
  final int hp;

  /// Shared HP recipient. This lets one Being expose multiple physical bodies.
  final String? damageRecipientId;

  /// Body-specific incoming-damage multiplier.
  final int damageMultiplierPercent;

  /// When true, ranged GABA prefer this target if it is currently within
  /// their legal attack range. Melee target ordering is unchanged.
  final bool rangedAttackPriority;
  String get recipientId => damageRecipientId ?? runtimeId;
}

class SuroyPveEnemyTurnAction {
  const SuroyPveEnemyTurnAction({
    required this.enemyId,
    required this.kind,
    required this.fromHex,
    required this.toHex,
    this.damage = 0,
    this.targetBeingId,
    this.attackId,
  });

  final String enemyId;
  final SuroyPveEnemyTurnKind kind;
  final int fromHex;
  final int toHex;
  final int damage;
  final String? targetBeingId;

  /// Optional canonical Being attack id. Null means normal/basic attack.
  /// This lets GABA AOE skills reuse the same copied Being presentation
  /// without coupling enemy-turn gameplay to Dula.
  final String? attackId;
}

class SuroyPveEnemyTurnResult {
  const SuroyPveEnemyTurnResult({
    required this.state,
    required this.actions,
    required this.totalPlayerDamage,
    required this.statusState,
    this.damageByBeingId = const <String, int>{},
    this.movedEnemyIds = const <String>{},
    this.usokSuppressedEnemyIds = const <String>{},
  });

  final SuroyPveRuntimeState state;
  final List<SuroyPveEnemyTurnAction> actions;
  final int totalPlayerDamage;
  final SuroyPveStatusState statusState;
  final Map<String, int> damageByBeingId;
  final Set<String> movedEnemyIds;
  final Set<String> usokSuppressedEnemyIds;
}

class SuroyGabaTacticalDirectives {
  const SuroyGabaTacticalDirectives({
    this.preferredTargetByEnemy = const <String, String>{},
    this.moveGoalHexByEnemy = const <String, int>{},
    this.holdPositionEnemyIds = const <String>{},
    this.maxMoveStepsByEnemy = const <String, int>{},
  });

  final Map<String, String> preferredTargetByEnemy;
  final Map<String, int> moveGoalHexByEnemy;
  final Set<String> holdPositionEnemyIds;
  final Map<String, int> maxMoveStepsByEnemy;

  String? preferredTargetFor(String enemyId) =>
      preferredTargetByEnemy[enemyId];

  int? moveGoalFor(String enemyId) =>
      moveGoalHexByEnemy[enemyId];

  bool holdsPosition(String enemyId) =>
      holdPositionEnemyIds.contains(enemyId);

  int movementStepsFor(String enemyId, int fallback) =>
      maxMoveStepsByEnemy[enemyId] ?? fallback;
}

class SuroyPveEnemyTurnEngine {
  const SuroyPveEnemyTurnEngine({
    this.rules = const SuroyPveCombatRules(),
    this.modifiers = const SuroyGabaModifierRuntime(),
  });

  final SuroyPveCombatRules rules;
  final SuroyGabaModifierRuntime modifiers;

  // Legacy compatibility path retained for older focused tests and callers.
  SuroyPveEnemyTurnResult resolve({
    required SuroyPveRuntimeState state,
    required int playerHex,
    required List<int> accessibleHexes,
    SuroyPveStatusState statusState = const SuroyPveStatusState(),
    Set<String> randomizedMoveEnemyIds = const <String>{},
    SuroyKapreSkillState usokState = const SuroyKapreSkillState(),
    int damagePercent = 100,
    SuroyGabaTacticalDirectives tactics =
        const SuroyGabaTacticalDirectives(),
  }) {
    return resolveAgainstTargets(
      state: state,
      targets: <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(
          runtimeId: 'story_player',
          hex: playerHex,
          hp: 1000000,
        ),
      ],
      accessibleHexes: accessibleHexes,
      statusState: statusState,
      randomizedMoveEnemyIds: randomizedMoveEnemyIds,
      usokState: usokState,
      damagePercent: damagePercent,
      tactics: tactics,
    );
  }

  SuroyPveEnemyTurnResult resolveAgainstTargets({
    required SuroyPveRuntimeState state,
    required List<SuroyPveEnemyTarget> targets,
    required List<int> accessibleHexes,
    Set<int> reservedHexes = const <int>{},
    bool resolveDavaoTiyanakBoss = false,
    String? actingEnemyId,
    bool advanceStatus = true,
    SuroyPveStatusState statusState = const SuroyPveStatusState(),
    Set<String> randomizedMoveEnemyIds = const <String>{},
    SuroyKapreSkillState usokState = const SuroyKapreSkillState(),
    int damagePercent = 100,
    SuroyGabaTacticalDirectives tactics =
        const SuroyGabaTacticalDirectives(),
  }) {
    // M77.36K.10.27: opt-in adapter for the authored Davao Tiyanak.
    // Delegate one turn to this same proven engine using its existing Tiyanak
    // profile. The temporary view is never persisted or returned as a wave.
    if (resolveDavaoTiyanakBoss) {
      final bosses = state.activeBook1Bosses
          .where((boss) => boss.boss == SuroyBook1EndgameBoss.tiyanak)
          .toList();
      if (bosses.isNotEmpty) {
        final ids = bosses.map((boss) => boss.runtimeId).toSet();
        if (ids.any(state.enemies.containsKey)) {
          throw StateError('A Book 1 boss ID cannot also identify a wave enemy.');
        }
        final projected = SuroyPveRuntimeState(
          enemies: <String, SuroyPveEnemy>{
            ...state.enemies,
            for (final boss in bosses)
              boss.runtimeId: SuroyPveEnemy(
                runtimeId: boss.runtimeId, waveId: 'book1.authored.boss',
                being: SuroyGabaBeingKind.tiyanak,
                modifiers: const <SuroyGabaModifier>{}, hex: boss.hex,
                maxHp: boss.maxHp, hp: boss.hp,
              ),
          },
          book1Bosses: {
            for (final entry in state.book1Bosses.entries)
              if (!ids.contains(entry.key)) entry.key: entry.value,
          },
          waves: state.waves, completedWaveIds: state.completedWaveIds,
          nextRuntimeOrdinal: state.nextRuntimeOrdinal,
        );
        final result = resolveAgainstTargets(
          state: projected, targets: targets, accessibleHexes: accessibleHexes,
          actingEnemyId: actingEnemyId, advanceStatus: advanceStatus,
          reservedHexes: <int>{
            ...reservedHexes.difference(bosses.map((boss) => boss.hex).toSet()),
          },
          statusState: statusState, randomizedMoveEnemyIds: randomizedMoveEnemyIds,
          usokState: usokState, damagePercent: damagePercent, tactics: tactics,
        );
        return SuroyPveEnemyTurnResult(
          state: SuroyPveRuntimeState(
            enemies: {
              for (final entry in result.state.enemies.entries)
                if (!ids.contains(entry.key)) entry.key: entry.value,
            },
            book1Bosses: {
              ...state.book1Bosses,
              for (final boss in bosses)
                boss.runtimeId: boss.copyWith(hex: result.state.enemies[boss.runtimeId]!.hex),
            },
            waves: result.state.waves,
            completedWaveIds: result.state.completedWaveIds,
            nextRuntimeOrdinal: result.state.nextRuntimeOrdinal,
          ),
          actions: result.actions, totalPlayerDamage: result.totalPlayerDamage,
          statusState: result.statusState, damageByBeingId: result.damageByBeingId,
          movedEnemyIds: result.movedEnemyIds,
          usokSuppressedEnemyIds: result.usokSuppressedEnemyIds,
        );
      }
    }
    var next = state;
    var nextStatus = statusState;
    final actions = <SuroyPveEnemyTurnAction>[];
    final damageByBeingId = <String, int>{};
    final movedEnemyIds = <String>{};
    final usokSuppressedEnemyIds = <String>{};
    final remainingHp = <String, int>{
      for (final target in targets) target.recipientId: target.hp,
    };
    var totalDamage = 0;

    final enemies = state.activeEnemies.toList()
      ..sort((a, b) => a.runtimeId.compareTo(b.runtimeId));

    for (final originalEnemy in enemies) {
      if (actingEnemyId != null && originalEnemy.runtimeId != actingEnemyId) continue;
      final enemy = next.enemies[originalEnemy.runtimeId] ?? originalEnemy;
      final stats = SuroyPveBeingStatsCatalog.forBeing(enemy.being);

      final preferredTarget =
          tactics.preferredTargetFor(enemy.runtimeId);
      final malicious = modifiers.prefersLowestHp(enemy);
      final rangedAttacker = stats.attackBand != SuroyPveAttackBand.melee;
      final activeTargets = targets
          .where((target) => (remainingHp[target.recipientId] ?? 0) > 0)
          .toList()
        ..sort((a, b) {
          if (rangedAttacker) {
            final aPriority = a.rangedAttackPriority &&
                rules.hexDistance3x10(enemy.hex, a.hex) <= stats.attackRange;
            final bPriority = b.rangedAttackPriority &&
                rules.hexDistance3x10(enemy.hex, b.hex) <= stats.attackRange;
            if (aPriority != bPriority) return aPriority ? -1 : 1;
          }
          if (preferredTarget != null) {
            final aPreferred = a.recipientId == preferredTarget;
            final bPreferred = b.recipientId == preferredTarget;
            if (aPreferred != bPreferred) return aPreferred ? -1 : 1;
          }
          if (malicious) {
            final hpCompare = (remainingHp[a.recipientId] ?? 0)
                .compareTo(remainingHp[b.recipientId] ?? 0);
            if (hpCompare != 0) return hpCompare;
          }
          final distanceCompare = rules
              .hexDistance3x10(enemy.hex, a.hex)
              .compareTo(rules.hexDistance3x10(enemy.hex, b.hex));
          if (distanceCompare != 0) return distanceCompare;
          return a.runtimeId.compareTo(b.runtimeId);
        });

      if (activeTargets.isEmpty) {
        actions.add(
          SuroyPveEnemyTurnAction(
            enemyId: enemy.runtimeId,
            kind: SuroyPveEnemyTurnKind.none,
            fromHex: enemy.hex,
            toHex: enemy.hex,
          ),
        );
        if (advanceStatus) nextStatus = nextStatus.afterEnemyTurn(enemy.runtimeId);
        continue;
      }

      final attackDisabled = nextStatus.attackDisabled(enemy.runtimeId);

      if (!attackDisabled &&
          enemy.being == SuroyGabaBeingKind.kapre) {
        // M77.34.2: AOE-capable GABA choose the best legal Hampas primary
        // BEFORE generic single-target ordering. This mirrors the Dula skill
        // footprint and prevents a poor single-target choice from collapsing
        // a valid multi-target AOE.
        final legalPrimaries = activeTargets
            .where(
              (candidate) =>
                  SuroyHexRules.adjacentHexes(enemy.hex)
                      .contains(candidate.hex),
            )
            .toList();

        if (legalPrimaries.isNotEmpty) {
          SuroyPveEnemyTarget? bestPrimary;
          Map<String, SuroyPveEnemyTarget> bestTargets =
              <String, SuroyPveEnemyTarget>{};

          for (final primary in legalPrimaries) {
            final footprint = <int>{
              primary.hex,
              ...SuroyHexRules.adjacentHexes(enemy.hex).intersection(
                SuroyHexRules.adjacentHexes(primary.hex),
              ),
            };

            final recipients = <String, SuroyPveEnemyTarget>{};
            for (final candidate in activeTargets) {
              if (!footprint.contains(candidate.hex)) continue;
              final prior = recipients[candidate.recipientId];
              if (prior == null ||
                  candidate.damageMultiplierPercent >
                      prior.damageMultiplierPercent) {
                recipients[candidate.recipientId] = candidate;
              }
            }

            final shouldReplace = bestPrimary == null ||
                recipients.length > bestTargets.length ||
                (recipients.length == bestTargets.length &&
                    primary.runtimeId.compareTo(bestPrimary.runtimeId) < 0);

            if (shouldReplace) {
              bestPrimary = primary;
              bestTargets = recipients;
            }
          }

          final kapreUsokSuppressed = usokState.suppressesEnemyAttack(
            attackerKind: enemy.being,
            attackerHex: enemy.hex,
            attackBand: _toUsokBand(stats.attackBand),
          );

          if (kapreUsokSuppressed) {
            usokSuppressedEnemyIds.add(enemy.runtimeId);
          } else if (bestPrimary != null && bestTargets.isNotEmpty) {
            final modifierScaledDamage = _scaleDamage(
              stats.attackDamage,
              modifiers.attackDamagePercent(enemy),
            );
            final difficultyScaledDamage = _scaleDamage(
              modifierScaledDamage,
              damagePercent,
            );

            final orderedTargets = bestTargets.values.toList()
              ..sort((a, b) => a.recipientId.compareTo(b.recipientId));

            for (final aoeTarget in orderedTargets) {
              final recipientId = aoeTarget.recipientId;
              final recipientHp = remainingHp[recipientId] ?? 0;
              if (recipientHp <= 0) continue;

              final scaledDamage = _scaleDamage(
                difficultyScaledDamage,
                aoeTarget.damageMultiplierPercent,
              );

              actions.add(
                SuroyPveEnemyTurnAction(
                  enemyId: enemy.runtimeId,
                  kind: SuroyPveEnemyTurnKind.attack,
                  fromHex: enemy.hex,
                  toHex: enemy.hex,
                  damage: scaledDamage,
                  targetBeingId: recipientId,
                  attackId: 'kapre_heavy_strike',
                ),
              );

              totalDamage += scaledDamage;
              damageByBeingId[recipientId] =
                  (damageByBeingId[recipientId] ?? 0) + scaledDamage;
              remainingHp[recipientId] = recipientHp - scaledDamage;
            }

            if (advanceStatus) nextStatus = nextStatus.afterEnemyTurn(enemy.runtimeId);
            continue;
          }
        }
      }

      final target = activeTargets.first;
      final distance = rules.hexDistance3x10(enemy.hex, target.hex);
      final movementDisabled =
          nextStatus.movementDisabled(enemy.runtimeId);
      final usokSuppressed = !attackDisabled &&
          distance <= stats.attackRange &&
          usokState.suppressesEnemyAttack(
            attackerKind: enemy.being,
            attackerHex: enemy.hex,
            attackBand: _toUsokBand(stats.attackBand),
          );

      if (usokSuppressed) {
        usokSuppressedEnemyIds.add(enemy.runtimeId);
      }

      if (distance <= stats.attackRange &&
          !attackDisabled &&
          !usokSuppressed &&
          enemy.being == SuroyGabaBeingKind.kapre &&
          SuroyHexRules.adjacentHexes(enemy.hex).contains(target.hex)) {
        // M77.34: first real enemy-side AOE path. Mirror frozen Dula Hampas:
        // primary adjacent target hex + shared flank hexes.
        final footprint = <int>{
          target.hex,
          ...SuroyHexRules.adjacentHexes(enemy.hex).intersection(
            SuroyHexRules.adjacentHexes(target.hex),
          ),
        };

        // A split Being may expose multiple physical targets. Hampas damages
        // one shared HP recipient once, using the strongest body multiplier
        // touched by the AOE rather than double-damaging the same Being.
        final aoeTargetByRecipient = <String, SuroyPveEnemyTarget>{};
        for (final candidate in activeTargets) {
          if (!footprint.contains(candidate.hex)) continue;
          final prior = aoeTargetByRecipient[candidate.recipientId];
          if (prior == null ||
              candidate.damageMultiplierPercent >
                  prior.damageMultiplierPercent) {
            aoeTargetByRecipient[candidate.recipientId] = candidate;
          }
        }

        final orderedAoeTargets = aoeTargetByRecipient.values.toList()
          ..sort((a, b) => a.recipientId.compareTo(b.recipientId));

        final modifierScaledDamage = _scaleDamage(
          stats.attackDamage,
          modifiers.attackDamagePercent(enemy),
        );
        final difficultyScaledDamage = _scaleDamage(
          modifierScaledDamage,
          damagePercent,
        );

        for (final aoeTarget in orderedAoeTargets) {
          final recipientId = aoeTarget.recipientId;
          final recipientHp = remainingHp[recipientId] ?? 0;
          if (recipientHp <= 0) continue;

          final scaledDamage = _scaleDamage(
            difficultyScaledDamage,
            aoeTarget.damageMultiplierPercent,
          );

          actions.add(
            SuroyPveEnemyTurnAction(
              enemyId: enemy.runtimeId,
              kind: SuroyPveEnemyTurnKind.attack,
              fromHex: enemy.hex,
              toHex: enemy.hex,
              damage: scaledDamage,
              targetBeingId: recipientId,
              attackId: 'kapre_heavy_strike',
            ),
          );

          totalDamage += scaledDamage;
          damageByBeingId[recipientId] =
              (damageByBeingId[recipientId] ?? 0) + scaledDamage;
          remainingHp[recipientId] = recipientHp - scaledDamage;
        }

        if (advanceStatus) nextStatus = nextStatus.afterEnemyTurn(enemy.runtimeId);
        continue;
      }

      if (distance <= stats.attackRange &&
          !attackDisabled &&
          !usokSuppressed) {
        final modifierScaledDamage = _scaleDamage(
          stats.attackDamage,
          modifiers.attackDamagePercent(enemy),
        );
        final difficultyScaledDamage = _scaleDamage(
          modifierScaledDamage,
          damagePercent,
        );
        final scaledDamage = _scaleDamage(
          difficultyScaledDamage,
          target.damageMultiplierPercent,
        );
        final recipientId = target.recipientId;

        actions.add(
          SuroyPveEnemyTurnAction(
            enemyId: enemy.runtimeId,
            kind: SuroyPveEnemyTurnKind.attack,
            fromHex: enemy.hex,
            toHex: enemy.hex,
            damage: scaledDamage,
            targetBeingId: recipientId,
          ),
        );

        totalDamage += scaledDamage;
        damageByBeingId[recipientId] =
            (damageByBeingId[recipientId] ?? 0) + scaledDamage;
        remainingHp[recipientId] =
            (remainingHp[recipientId] ?? 0) - scaledDamage;

        if (modifiers.echoesAttack(enemy) &&
            (remainingHp[recipientId] ?? 0) > 0) {
          final echo = modifiers.echoDamage(scaledDamage);
          final echoApplied =
              echo > (remainingHp[recipientId] ?? 0)
                  ? (remainingHp[recipientId] ?? 0)
                  : echo;
          if (echoApplied > 0) {
            actions.add(
              SuroyPveEnemyTurnAction(
                enemyId: enemy.runtimeId,
                kind: SuroyPveEnemyTurnKind.attack,
                fromHex: enemy.hex,
                toHex: enemy.hex,
                damage: echoApplied,
                targetBeingId: recipientId,
              ),
            );
            totalDamage += echoApplied;
            damageByBeingId[recipientId] =
                (damageByBeingId[recipientId] ?? 0) + echoApplied;
            remainingHp[recipientId] =
                (remainingHp[recipientId] ?? 0) - echoApplied;
          }
        }

        if (advanceStatus) nextStatus = nextStatus.afterEnemyTurn(enemy.runtimeId);
        continue;
      }

      if (movementDisabled) {
        actions.add(
          SuroyPveEnemyTurnAction(
            enemyId: enemy.runtimeId,
            kind: SuroyPveEnemyTurnKind.none,
            fromHex: enemy.hex,
            toHex: enemy.hex,
            targetBeingId: target.recipientId,
          ),
        );
        if (advanceStatus) nextStatus = nextStatus.afterEnemyTurn(enemy.runtimeId);
        continue;
      }
      final enemyOccupied = next.activeEnemies
          .where((other) => other.runtimeId != enemy.runtimeId)
          .map((other) => other.hex)
          .toSet();
      // Damage is finalized by the party owner after this engine returns.
      // Keep physical bodies blocked throughout this resolution, including
      // targets predicted defeated before external shield absorption.
      final alliedOccupied = <int>{
        ...reservedHexes,
        for (final ally in targets)
          if (ally.hp > 0) ally.hex,
        for (final boss in next.activeBook1Bosses) boss.hex,
      };

      final canMove = modifiers.canMove(enemy) &&
          !tactics.holdsPosition(enemy.runtimeId);
      final candidates = canMove
          ? _reachableMoveHexes(
              origin: enemy.hex,
              maxSteps: tactics.movementStepsFor(
                enemy.runtimeId,
                modifiers.maxMoveSteps(enemy),
              ),
              accessibleHexes: accessibleHexes,
              blockedHexes: <int>{...enemyOccupied, ...alliedOccupied},
            )
          : <int>[];

      final randomizedMove =
          randomizedMoveEnemyIds.contains(enemy.runtimeId);
      final moveGoalHex =
          tactics.moveGoalFor(enemy.runtimeId) ?? target.hex;

      if (randomizedMove) {
        candidates.sort();
      } else {
        candidates.sort((a, b) {
          final distanceCompare = rules
              .hexDistance3x10(a, moveGoalHex)
              .compareTo(rules.hexDistance3x10(b, moveGoalHex));
          if (distanceCompare != 0) return distanceCompare;
          return a.compareTo(b);
        });
      }

      if (candidates.isEmpty) {
        actions.add(
          SuroyPveEnemyTurnAction(
            enemyId: enemy.runtimeId,
            kind: SuroyPveEnemyTurnKind.none,
            fromHex: enemy.hex,
            toHex: enemy.hex,
            targetBeingId: target.runtimeId,
          ),
        );
        if (advanceStatus) nextStatus = nextStatus.afterEnemyTurn(enemy.runtimeId);
        continue;
      }

      final destination = randomizedMove
          ? candidates[_stableIndex(enemy.runtimeId, candidates.length)]
          : candidates.first;
      final moved = enemy.copyWith(hex: destination);
      next = SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{
          ...next.enemies,
          enemy.runtimeId: moved,
        },
        book1Bosses: next.book1Bosses,
        waves: next.waves,
        completedWaveIds: next.completedWaveIds,
        nextRuntimeOrdinal: next.nextRuntimeOrdinal,
      );

      actions.add(
        SuroyPveEnemyTurnAction(
          enemyId: enemy.runtimeId,
          kind: SuroyPveEnemyTurnKind.move,
          fromHex: enemy.hex,
          toHex: destination,
          targetBeingId: target.runtimeId,
        ),
      );
      movedEnemyIds.add(enemy.runtimeId);
      if (advanceStatus) nextStatus = nextStatus.afterEnemyTurn(enemy.runtimeId);
    }

    return SuroyPveEnemyTurnResult(
      state: next,
      actions: List.unmodifiable(actions),
      totalPlayerDamage: totalDamage,
      statusState: nextStatus,
      damageByBeingId: Map.unmodifiable(damageByBeingId),
      movedEnemyIds: Set.unmodifiable(movedEnemyIds),
      usokSuppressedEnemyIds:
          Set.unmodifiable(usokSuppressedEnemyIds),
    );
  }

  int _scaleDamage(int baseDamage, int damagePercent) {
    if (baseDamage <= 0) return 0;
    final percent = damagePercent < 0 ? 0 : damagePercent;
    return ((baseDamage * percent) + 50) ~/ 100;
  }

  SuroyUsokAttackBand _toUsokBand(SuroyPveAttackBand band) {
    switch (band) {
      case SuroyPveAttackBand.melee:
        return SuroyUsokAttackBand.melee;
      case SuroyPveAttackBand.range1:
        return SuroyUsokAttackBand.range1;
      case SuroyPveAttackBand.range2:
        return SuroyUsokAttackBand.range2;
    }
  }

  List<int> _reachableMoveHexes({
    required int origin,
    required int maxSteps,
    required List<int> accessibleHexes,
    required Set<int> blockedHexes,
  }) {
    if (maxSteps <= 0) return const <int>[];
    final accessible = accessibleHexes.toSet();
    final visited = <int>{origin};
    var frontier = <int>{origin};
    final result = <int>[];

    for (var step = 1; step <= maxSteps; step++) {
      final next = <int>{};
      for (final current in frontier) {
        for (final candidate in accessible) {
          if (visited.contains(candidate) || blockedHexes.contains(candidate)) {
            continue;
          }
          if (rules.hexDistance3x10(current, candidate) == 1) {
            next.add(candidate);
          }
        }
      }
      final ordered = next.toList()..sort();
      result.addAll(ordered);
      visited.addAll(next);
      frontier = next;
      if (frontier.isEmpty) break;
    }
    return result;
  }
  int _stableIndex(String runtimeId, int length) {
    var value = 0;
    for (final codeUnit in runtimeId.codeUnits) {
      value = ((value * 31) + codeUnit) & 0x7fffffff;
    }
    return value % length;
  }
}
