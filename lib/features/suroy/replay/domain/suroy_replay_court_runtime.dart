import '../../objectives/domain/suroy_objective_pressure.dart';
import '../../pve/domain/suroy_aswang_skill_runtime.dart';
import '../../pve/domain/suroy_cross_being_interaction_runtime.dart';
import '../../pve/domain/suroy_duwende_skill_runtime.dart';
import '../../pve/domain/suroy_encounter_difficulty.dart';
import '../../pve/domain/suroy_kapre_skill_runtime.dart';
import '../../pve/domain/suroy_kapre_nakaugat.dart';
import '../../pve/domain/suroy_manananggal_skill_runtime.dart';
import '../../pve/domain/suroy_player_being.dart';
import '../../pve/domain/suroy_sirena_skill_runtime.dart';
import '../../pve/domain/suroy_special_skill.dart';
import '../../pve/domain/suroy_tikbalang_skill_runtime.dart';
import '../../pve/domain/suroy_tiyanak_skill_contract.dart';
import '../../pve/domain/suroy_player_being_combat_runtime.dart';
import '../../pve/domain/suroy_player_party_runtime.dart';
import '../../pve/domain/suroy_pve_combat_runtime.dart';
import '../../pve/domain/suroy_pve_enemy_turn_engine.dart';
import '../../pve/domain/suroy_pve_turn_state.dart';
import 'suroy_replay_gaba_tactical_runtime.dart';
import 'suroy_replay_runtime.dart';
import 'suroy_replay_skill_runtime.dart';
import 'suroy_replay_session.dart';

class SuroyReplayCourtState {
  const SuroyReplayCourtState({
    required this.session,
    required this.party,
    required this.turn,
    this.selectedBeingId,
    this.selectedEnemyId,
    this.skillState = const SuroyReplaySkillState(),
    this.message = 'Replay Court ready.',
  });

  final SuroyReplaySession session;
  final SuroyPlayerPartyState party;
  final SuroyPveTurnState turn;
  final String? selectedBeingId;
  final String? selectedEnemyId;
  final SuroyReplaySkillState skillState;
  final String message;

  SuroyReplayCourtState copyWith({
    SuroyReplaySession? session,
    SuroyPlayerPartyState? party,
    SuroyPveTurnState? turn,
    String? selectedBeingId,
    String? selectedEnemyId,
    bool clearSelectedEnemy = false,
    SuroyReplaySkillState? skillState,
    String? message,
  }) =>
      SuroyReplayCourtState(
        session: session ?? this.session,
        party: party ?? this.party,
        turn: turn ?? this.turn,
        selectedBeingId: selectedBeingId ?? this.selectedBeingId,
        selectedEnemyId:
            clearSelectedEnemy ? null : (selectedEnemyId ?? this.selectedEnemyId),
        skillState: skillState ?? this.skillState,
        message: message ?? this.message,
      );
}

class SuroyReplayCourtRuntime {
  const SuroyReplayCourtRuntime({
    this.replay = const SuroyReplayRuntime(),
    this.combat = const SuroyPlayerBeingCombatRuntime(),
    this.enemyTurns = const SuroyPveEnemyTurnEngine(),
    this.gabaTactics = const SuroyReplayGabaTacticalRuntime(),
    this.partyRuntime = const SuroyPlayerPartyRuntime(),
    this.rules = const SuroyPveCombatRules(),
  });

  final SuroyReplayRuntime replay;
  final SuroyPlayerBeingCombatRuntime combat;
  final SuroyPveEnemyTurnEngine enemyTurns;
  final SuroyReplayGabaTacticalRuntime gabaTactics;
  final SuroyPlayerPartyRuntime partyRuntime;
  final SuroyPveCombatRules rules;

  static const List<int> _allHexes = <int>[
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9,
    10, 11, 12, 13, 14, 15, 16, 17, 18, 19,
    20, 21, 22, 23, 24, 25, 26, 27, 28, 29,
  ];

  Map<int, Set<int>> get _adjacency => <int, Set<int>>{
        for (final origin in _allHexes)
          origin: <int>{
            for (final destination in _allHexes)
              if (rules.hexDistance3x10(origin, destination) == 1)
                destination,
          },
      };

  Set<int> _alliedOccupiedHexes(
    SuroyReplayCourtState state,
    String excludeId,
  ) =>
      <int>{
        for (final being in state.party.activeBeings)
          if (being.runtimeId != excludeId) ...being.occupiedHexes,
      };

  SuroyReplayCourtState begin({
    required SuroyReplaySession session,
    required SuroyPlayerPartyState party,
  }) {
    final first = party.firstActive?.runtimeId;
    return SuroyReplayCourtState(
      session: session,
      party: party,
      turn: SuroyPveTurnState.begin(
        party.activeBeings.map((being) => being.runtimeId),
      ),
      selectedBeingId: first,
      message: first == null
          ? 'No active Suroy Being is available for Replay.'
          : 'Select a Being, move across exact hexes, and search for the key.',
    );
  }

  SuroyReplayCourtState selectBeing(
    SuroyReplayCourtState state,
    String runtimeId,
  ) {
    final being = state.party.beings[runtimeId];
    if (being == null || !being.isActive) return state;
    return state.copyWith(
      selectedBeingId: runtimeId,
      message: '${being.kind.name.toUpperCase()} selected.',
    );
  }

  SuroyReplayCourtState selectEnemy(
    SuroyReplayCourtState state,
    String runtimeId,
  ) {
    final enemy = state.session.pveState.enemies[runtimeId];
    if (enemy == null || !enemy.isActive) return state;
    return state.copyWith(
      selectedEnemyId: runtimeId,
      message: 'GABA ${enemy.being.name.toUpperCase()} targeted.',
    );
  }

  SuroyReplayCourtState moveSelected(
    SuroyReplayCourtState state,
    int destinationHex,
  ) {
    final id = state.selectedBeingId;
    if (id == null) {
      return state.copyWith(message: 'Select an active allied Being first.');
    }

    final being = state.party.beings[id];
    if (being == null || !being.isActive) {
      return state.copyWith(message: 'Select an active allied Being first.');
    }
    if (state.skillState.aswang.isBalatKayoActive(id)) {
      return state.copyWith(
        message: 'BALAT-KAYO prevents voluntary movement.',
      );
    }
    if (!state.turn.canMove(id)) {
      return state.copyWith(message: 'This Being already moved this round.');
    }
    if (destinationHex < 0 || destinationHex >= 30) {
      return state.copyWith(message: 'That Replay hex is outside the Court.');
    }

    final occupied = <int>{
      ..._alliedOccupiedHexes(state, id),
      for (final enemy in state.session.pveState.activeEnemies) enemy.hex,
    };
    if (occupied.contains(destinationHex)) {
      return state.copyWith(message: 'That hex is occupied.');
    }

    var legalMove =
        rules.hexDistance3x10(being.hex, destinationHex) == 1;
    var movementName = 'MOVE';

    if (!legalMove &&
        state.skillState.bakhoMobilityHexes.contains(being.hex) &&
        state.skillState.bakhoMobilityHexes.contains(destinationHex)) {
      legalMove = true;
      movementName = 'BAKHO';
    }

    if (!legalMove && being.kind == SuroyPlayerBeingKind.sirena) {
      final water = <int>{
        18,
        ...state.skillState.sirena.waterHexes,
      };
      final waterTravel = const SuroySirenaSkillRuntime().validateWaterTravel(
        originHex: being.hex,
        destinationHex: destinationHex,
        adjacency: _adjacency,
        waterHexes: water,
        blockedHexes: occupied,
      );
      if (waterTravel.allowed) {
        legalMove = true;
        movementName = 'WATER TRAVEL';
      }
    }

    if (!legalMove) {
      return state.copyWith(
        message:
            'Move one adjacent exact hex at a time unless a movement skill applies.',
      );
    }

    final nextParty = partyRuntime.move(
      state: state.party,
      runtimeId: id,
      destinationHex: destinationHex,
    );
    return state.copyWith(
      party: nextParty,
      turn: state.turn.consumeMove(id),
      message:
          '${being.kind.name.toUpperCase()} - $movementName to HEX ${destinationHex + 1}.',
    );
  }

  SuroyReplayCourtState attackSelected(SuroyReplayCourtState state) {
    final beingId = state.selectedBeingId;
    final enemyId = state.selectedEnemyId;
    final attacker =
        beingId == null ? null : state.party.beings[beingId];

    if (attacker == null || !attacker.isActive) {
      return state.copyWith(message: 'Select an active allied Being first.');
    }
    if (enemyId == null) {
      return state.copyWith(message: 'Select a GABA target first.');
    }
    if (state.skillState.aswang.isBalatKayoActive(attacker.runtimeId)) {
      return state.copyWith(
        message: 'BALAT-KAYO prevents voluntary attacks.',
      );
    }
    if (!state.turn.canAttack(attacker.runtimeId)) {
      return state.copyWith(message: 'This Being already attacked this round.');
    }

    final result = combat.attack(
      attacker: attacker,
      pveState: state.session.pveState,
      targetId: enemyId,
    );
    if (result.kind == SuroyPveCombatActionKind.invalidTarget) {
      return state.copyWith(message: result.message);
    }

    final nextSession = state.session.copyWith(pveState: result.pveState);
    final targetStillActive =
        nextSession.pveState.enemies[enemyId]?.isActive ?? false;

    return state.copyWith(
      session: nextSession,
      turn: state.turn.consumeAttack(attacker.runtimeId),
      clearSelectedEnemy: !targetStillActive,
      message:
          '${attacker.kind.name.toUpperCase()} - ${result.attackName}: ${result.message}',
    );
  }

  static const String replayMapId = 'siquijor';

  bool isTerrainHexTargetSkill(SuroyReplaySkillId skillId) => switch (skillId) {
        SuroyReplaySkillId.tikbalangIkotIkot ||
        SuroyReplaySkillId.kapreUsok ||
        SuroyReplaySkillId.duwendePunso ||
        SuroyReplaySkillId.sirenaFlashFlood => true,
        _ => false,
      };

  Set<int> legalSkillTargetHexes(
    SuroyReplayCourtState state,
    SuroyReplaySkillId skillId,
  ) {
    final beingId = state.selectedBeingId;
    final attacker = beingId == null ? null : state.party.beings[beingId];
    if (attacker == null ||
        !attacker.isActive ||
        !state.turn.canAttack(attacker.runtimeId) ||
        !isTerrainHexTargetSkill(skillId)) {
      return const <int>{};
    }

    final legal = <int>{};
    for (final hex in _allHexes) {
      final applied = switch (skillId) {
        SuroyReplaySkillId.tikbalangIkotIkot =>
          const SuroyTikbalangSkillRuntime().useIkotIkotAtHex(
            attacker: attacker,
            pveState: state.session.pveState,
            skillState: state.skillState.tikbalang,
            targetHex: hex,
            round: state.turn.round,
          ).applied,
        SuroyReplaySkillId.kapreUsok =>
          const SuroyKapreSkillRuntime().useUsok(
            attacker: attacker,
            skillState: state.skillState.kapre,
            targetHex: hex,
          ).applied,
        SuroyReplaySkillId.duwendePunso =>
          const SuroyDuwendeSkillRuntime().usePunso(
            attacker: attacker,
            pveState: state.session.pveState,
            statusState: state.skillState.status,
            skillState: state.skillState.duwende,
            targetHex: hex,
            round: state.turn.round,
            accessibleHexes: _allHexes,
          ).applied,
        SuroyReplaySkillId.sirenaFlashFlood =>
          const SuroySirenaSkillRuntime().useFlashFlood(
            attacker: attacker,
            skillState: state.skillState.sirena,
            targetHex: hex,
            accessibleHexes: _allHexes,
          ).applied,
        _ => false,
      };
      if (applied) legal.add(hex);
    }
    return Set<int>.unmodifiable(legal);
  }

  bool selectedKapreNakaugatActive(SuroyReplayCourtState state) {
    final beingId = state.selectedBeingId;
    final being = beingId == null ? null : state.party.beings[beingId];
    return being != null &&
        const SuroyKapreNakaugat().isActive(
          being: being,
          mapId: replayMapId,
        );
  }

  SuroyReplayCourtState forceMoveAlliedBeing(
    SuroyReplayCourtState state, {
    required String runtimeId,
    required int destinationHex,
    SuroyPlayerPhysicalBody body = SuroyPlayerPhysicalBody.primary,
    bool destinationLegal = true,
  }) {
    final result = const SuroyCrossBeingInteractionRuntime()
        .forceMovePlayerBody(
      partyState: state.party,
      runtimeId: runtimeId,
      body: body,
      destinationHex: destinationHex,
      mapId: replayMapId,
      destinationLegal: destinationLegal,
    );
    return state.copyWith(
      party: result.partyState,
      message: result.message,
    );
  }

  SuroyReplayCourtState useSkillAtHex(
    SuroyReplayCourtState state,
    SuroyReplaySkillId skillId,
    int targetHex,
  ) {
    final beingId = state.selectedBeingId;
    final attacker = beingId == null ? null : state.party.beings[beingId];
    if (attacker == null || !attacker.isActive) {
      return state.copyWith(message: 'Select an active allied Being first.');
    }
    if (!state.turn.canAttack(attacker.runtimeId)) {
      return state.copyWith(
        message: '${attacker.kind.name.toUpperCase()} already used ATTACK.',
      );
    }

    SuroyReplayCourtState consume({
      required SuroyReplayCourtState next,
      required String message,
    }) =>
        next.copyWith(
          turn: next.turn.consumeAttack(attacker.runtimeId),
          message: message,
        );

    switch (skillId) {
      case SuroyReplaySkillId.tikbalangIkotIkot:
        final result = const SuroyTikbalangSkillRuntime().useIkotIkotAtHex(
          attacker: attacker,
          pveState: state.session.pveState,
          skillState: state.skillState.tikbalang,
          targetHex: targetHex,
          round: state.turn.round,
        );
        if (!result.applied) {
          return state.copyWith(message: result.message);
        }
        return consume(
          next: state.copyWith(
            skillState: state.skillState.copyWith(
              tikbalang: result.skillState,
            ),
          ),
          message: 'TIKBALANG - IKOT-IKOT: ${result.message}',
        );

      case SuroyReplaySkillId.kapreUsok:
        final result = const SuroyKapreSkillRuntime().useUsok(
          attacker: attacker,
          skillState: state.skillState.kapre,
          targetHex: targetHex,
        );
        if (!result.applied) {
          return state.copyWith(message: result.message);
        }
        return consume(
          next: state.copyWith(
            skillState: state.skillState.copyWith(
              kapre: result.skillState,
            ),
          ),
          message: 'KAPRE - USOK: ${result.message}',
        );

      case SuroyReplaySkillId.duwendePunso:
        final result = const SuroyDuwendeSkillRuntime().usePunso(
          attacker: attacker,
          pveState: state.session.pveState,
          statusState: state.skillState.status,
          skillState: state.skillState.duwende,
          targetHex: targetHex,
          round: state.turn.round,
          accessibleHexes: _allHexes,
        );
        if (!result.applied) {
          return state.copyWith(message: result.message);
        }
        return consume(
          next: state.copyWith(
            skillState: state.skillState.copyWith(
              status: result.statusState,
              duwende: result.skillState,
            ),
          ),
          message: 'DUWENDE - PUNSO: ${result.message}',
        );

      case SuroyReplaySkillId.sirenaFlashFlood:
        final result = const SuroySirenaSkillRuntime().useFlashFlood(
          attacker: attacker,
          skillState: state.skillState.sirena,
          targetHex: targetHex,
          accessibleHexes: _allHexes,
        );
        if (!result.applied) {
          return state.copyWith(message: result.message);
        }
        final reveal = const SuroyCrossBeingInteractionRuntime()
            .resolveFlashFloodReveal(
          partyState: state.party,
          aswangState: state.skillState.aswang,
          floodHexes: result.affectedHexes,
        );
        return consume(
          next: state.copyWith(
            skillState: state.skillState.copyWith(
              sirena: result.skillState,
              aswang: reveal.aswangState,
            ),
          ),
          message: 'SIRENA - FLASH FLOOD: ${result.message}',
        );

      default:
        return useSkill(state, skillId);
    }
  }

  SuroyReplayCourtState useSkill(
    SuroyReplayCourtState state,
    SuroyReplaySkillId skillId,
  ) {
    final beingId = state.selectedBeingId;
    final attacker =
        beingId == null ? null : state.party.beings[beingId];
    if (attacker == null || !attacker.isActive) {
      return state.copyWith(message: 'Select an active allied Being first.');
    }
    if (!state.turn.canAttack(attacker.runtimeId)) {
      return state.copyWith(
        message: '${attacker.kind.name.toUpperCase()} already used ATTACK.',
      );
    }

    final targetId = state.selectedEnemyId;
    final target =
        targetId == null ? null : state.session.pveState.enemies[targetId];

    SuroyReplayCourtState consume({
      required SuroyReplayCourtState next,
      required String message,
      bool clearTarget = false,
    }) =>
        next.copyWith(
          turn: next.turn.consumeAttack(attacker.runtimeId),
          clearSelectedEnemy: clearTarget,
          message: message,
        );

    switch (skillId) {
      case SuroyReplaySkillId.aswangKalmot:
        return attackSelected(state);
      case SuroyReplaySkillId.aswangTikTik:
        if (targetId == null) {
          return state.copyWith(message: 'Select a GABA target first.');
        }
        if (state.skillState.aswang.isBalatKayoActive(attacker.runtimeId)) {
          return state.copyWith(
            message: 'BALAT-KAYO prevents voluntary attacks.',
          );
        }
        final result = const SuroyAswangSkillRuntime().useTikTik(
          attacker: attacker,
          partyState: state.party,
          pveState: state.session.pveState,
          targetId: targetId,
          amoyDugoAffinityActive: const <int>{3, 5, 13, 21, 23}
              .contains(attacker.hex),
        );
        if (!result.applied) {
          return state.copyWith(message: result.message);
        }
        final nextSession =
            state.session.copyWith(pveState: result.pveState);
        return consume(
          next: state.copyWith(
            session: nextSession,
            party: result.partyState,
          ),
          clearTarget:
              !(nextSession.pveState.enemies[targetId]?.isActive ?? false),
          message: 'ASWANG - TIK-TIK: ${result.message}',
        );
      case SuroyReplaySkillId.aswangBalatKayo:
        final result = const SuroyAswangSkillRuntime().useBalatKayo(
          aswang: attacker,
          skillState: state.skillState.aswang,
          round: state.turn.round,
        );
        if (!result.applied) {
          return state.copyWith(message: result.message);
        }
        return consume(
          next: state.copyWith(
            skillState: state.skillState.copyWith(
              aswang: result.skillState,
            ),
          ),
          message: 'ASWANG - BALAT-KAYO: ${result.message}',
        );

      case SuroyReplaySkillId.tikbalangSipa:
        if (targetId == null) {
          return state.copyWith(message: 'Select a GABA target first.');
        }
        final sipaTarget = state.session.pveState.enemies[targetId];
        final result = const SuroyTikbalangSkillRuntime().useSipa(
          attacker: attacker,
          pveState: state.session.pveState,
          skillState: state.skillState.tikbalang,
          targetId: targetId,
          accessibleHexes: _allHexes,
          alliedOccupiedHexes: _alliedOccupiedHexes(
            state,
            attacker.runtimeId,
          ),
          forestAffinityActive:
              const <int>{5, 13, 21, 23}.contains(attacker.hex),
          targetForcedMovementImmune:
              sipaTarget?.being == SuroyGabaBeingKind.kapre &&
                  const <int>{5, 13, 21, 23}.contains(sipaTarget?.hex),
          round: state.turn.round,
        );
        if (!result.applied) {
          return state.copyWith(message: result.message);
        }
        final nextSession =
            state.session.copyWith(pveState: result.pveState);
        return consume(
          next: state.copyWith(
            session: nextSession,
            skillState: state.skillState.copyWith(
              tikbalang: result.skillState,
            ),
          ),
          clearTarget:
              !(nextSession.pveState.enemies[targetId]?.isActive ?? false),
          message: 'TIKBALANG - SIPA: ${result.message}',
        );
      case SuroyReplaySkillId.tikbalangIkotIkot:
        return state.copyWith(
          message: 'IKOT-IKOT requires a highlighted exact-hex target.',
        );
      case SuroyReplaySkillId.tikbalangHagisSanga:
        if (targetId == null) {
          return state.copyWith(message: 'Select a GABA target first.');
        }
        final result = const SuroyTikbalangSkillRuntime().useHagisSanga(
          attacker: attacker,
          pveState: state.session.pveState,
          skillState: state.skillState.tikbalang,
          targetId: targetId,
        );
        if (!result.applied) {
          return state.copyWith(message: result.message);
        }
        final nextSession =
            state.session.copyWith(pveState: result.pveState);
        return consume(
          next: state.copyWith(
            session: nextSession,
            skillState: state.skillState.copyWith(
              tikbalang: result.skillState,
            ),
          ),
          clearTarget:
              !(nextSession.pveState.enemies[targetId]?.isActive ?? false),
          message: 'TIKBALANG - HAGIS-SANGA: ${result.message}',
        );

      case SuroyReplaySkillId.kapreHampas:
        if (targetId == null) {
          return state.copyWith(message: 'Select a GABA target first.');
        }
        final result = const SuroyKapreSkillRuntime().useHampas(
          attacker: attacker,
          pveState: state.session.pveState,
          targetId: targetId,
        );
        if (!result.applied) {
          return state.copyWith(message: result.message);
        }
        final nextSession =
            state.session.copyWith(pveState: result.pveState);
        return consume(
          next: state.copyWith(session: nextSession),
          clearTarget:
              !(nextSession.pveState.enemies[targetId]?.isActive ?? false),
          message: 'KAPRE - HAMPAS: ${result.message}',
        );
      case SuroyReplaySkillId.kapreUsok:
        if (target == null || !target.isActive) {
          return state.copyWith(message: 'Choose a legal Usok target hex.');
        }
        return useSkillAtHex(state, skillId, target.hex);

      case SuroyReplaySkillId.manananggalDagit:
        if (targetId == null) {
          return state.copyWith(message: 'Select a GABA target first.');
        }
        final result = const SuroyManananggalSkillRuntime().useDagit(
          attacker: attacker,
          pveState: state.session.pveState,
          targetId: targetId,
        );
        if (!result.applied) {
          return state.copyWith(message: result.message);
        }
        final nextSession =
            state.session.copyWith(pveState: result.pveState);
        return consume(
          next: state.copyWith(session: nextSession),
          clearTarget:
              !(nextSession.pveState.enemies[targetId]?.isActive ?? false),
          message: 'MANANANGGAL - DAGIT: ${result.message}',
        );
      case SuroyReplaySkillId.manananggalHagupit:
        if (targetId == null) {
          return state.copyWith(message: 'Select a GABA target first.');
        }
        final result = const SuroyManananggalSkillRuntime().useHagupit(
          attacker: attacker,
          pveState: state.session.pveState,
          targetId: targetId,
        );
        if (!result.applied) {
          return state.copyWith(message: result.message);
        }
        final nextSession =
            state.session.copyWith(pveState: result.pveState);
        return consume(
          next: state.copyWith(session: nextSession),
          clearTarget:
              !(nextSession.pveState.enemies[targetId]?.isActive ?? false),
          message: 'MANANANGGAL - HAGUPIT: ${result.message}',
        );
      case SuroyReplaySkillId.manananggalPagaspas:
        final result =
            const SuroyManananggalSkillRuntime().usePagaspas(
          attacker: attacker,
          pveState: state.session.pveState,
          skillState: state.skillState.manananggal,
          round: state.turn.round,
          accessibleHexes: _allHexes,
          alliedOccupiedHexes: _alliedOccupiedHexes(
            state,
            attacker.runtimeId,
          ),
        );
        if (!result.applied) {
          return state.copyWith(message: result.message);
        }
        final terrain =
            const SuroyCrossBeingInteractionRuntime()
                .resolvePagaspasTerrain(
          kapreState: state.skillState.kapre,
          sirenaState: state.skillState.sirena,
          dispersion: result.dispersion,
        );
        return consume(
          next: state.copyWith(
            session: state.session.copyWith(
              pveState: result.pveState,
            ),
            skillState: state.skillState.copyWith(
              manananggal: result.skillState,
              kapre: terrain.kapreState,
              sirena: terrain.sirenaState,
            ),
          ),
          message: 'MANANANGGAL - PAGASPAS: ${result.message}',
        );

      case SuroyReplaySkillId.duwendePitikBato:
        if (targetId == null) {
          return state.copyWith(message: 'Select a GABA target first.');
        }
        final result = const SuroyDuwendeSkillRuntime().usePitikBato(
          attacker: attacker,
          pveState: state.session.pveState,
          targetId: targetId,
          villageOrForestAffinityActive:
              const <int>{3, 5, 13, 21, 23}.contains(attacker.hex),
        );
        if (!result.applied) {
          return state.copyWith(message: result.message);
        }
        final nextSession =
            state.session.copyWith(pveState: result.pveState);
        return consume(
          next: state.copyWith(session: nextSession),
          clearTarget:
              !(nextSession.pveState.enemies[targetId]?.isActive ?? false),
          message: 'DUWENDE - PITIK-BATO: ${result.message}',
        );
      case SuroyReplaySkillId.duwendePunso:
        if (target == null || !target.isActive) {
          return state.copyWith(message: 'Choose a legal Punso target hex.');
        }
        return useSkillAtHex(state, skillId, target.hex);
      case SuroyReplaySkillId.duwendeTabiTabiPo:
        final result = const SuroyDuwendeSkillRuntime().useTabiTabiPo(
          attacker: attacker,
          partyState: state.party,
          skillState: state.skillState.duwende,
          round: state.turn.round,
          adjacency: _adjacency,
        );
        if (!result.applied) {
          return state.copyWith(message: result.message);
        }
        return consume(
          next: state.copyWith(
            skillState: state.skillState.copyWith(
              duwende: result.skillState,
            ),
          ),
          message: 'DUWENDE - TABI-TABI PO: ${result.message}',
        );

      case SuroyReplaySkillId.sirenaBuntotHampas:
        if (targetId == null) {
          return state.copyWith(message: 'Select a GABA target first.');
        }
        final result = const SuroySirenaSkillRuntime().useBuntotHampas(
          attacker: attacker,
          pveState: state.session.pveState,
          targetId: targetId,
        );
        if (!result.applied) {
          return state.copyWith(message: result.message);
        }
        final nextSession =
            state.session.copyWith(pveState: result.pveState);
        return consume(
          next: state.copyWith(session: nextSession),
          clearTarget:
              !(nextSession.pveState.enemies[targetId]?.isActive ?? false),
          message: 'SIRENA - BUNTOT-HAMPAS: ${result.message}',
        );
      case SuroyReplaySkillId.sirenaFlashFlood:
        if (target == null || !target.isActive) {
          return state.copyWith(message: 'Choose a legal Flash Flood target hex.');
        }
        return useSkillAtHex(state, skillId, target.hex);
      case SuroyReplaySkillId.sirenaLuringSong:
        if (targetId == null) {
          return state.copyWith(message: 'Select a GABA target first.');
        }
        final result = const SuroySirenaSkillRuntime().useLuringSong(
          attacker: attacker,
          pveState: state.session.pveState,
          skillState: state.skillState.sirena,
          targetId: targetId,
          round: state.turn.round,
          accessibleHexes: _allHexes,
          alliedOccupiedHexes: _alliedOccupiedHexes(
            state,
            attacker.runtimeId,
          ),
        );
        if (!result.applied) {
          return state.copyWith(message: result.message);
        }
        return consume(
          next: state.copyWith(
            session: state.session.copyWith(
              pveState: result.pveState,
            ),
            skillState: state.skillState.copyWith(
              sirena: result.skillState,
            ),
          ),
          message: 'SIRENA - LURING SONG: ${result.message}',
        );

      case SuroyReplaySkillId.tiyanakKagat:
        if (targetId == null) {
          return state.copyWith(message: 'Select a GABA target first.');
        }
        final result = const SuroyPveCombatRuntime().playerAttack(
          state: state.session.pveState,
          playerHex: attacker.hex,
          targetId: targetId,
          damage: SuroyTiyanakSkillContract.kagatDamage,
          range: SuroyTiyanakSkillContract.kagatRange,
        );
        if (result.kind == SuroyPveCombatActionKind.invalidTarget) {
          return state.copyWith(message: result.message);
        }
        final nextSession =
            state.session.copyWith(pveState: result.state);
        return consume(
          next: state.copyWith(session: nextSession),
          clearTarget:
              !(nextSession.pveState.enemies[targetId]?.isActive ?? false),
          message: 'TIYANAK - KAGAT: ${result.message}',
        );
      case SuroyReplaySkillId.tiyanakTaeThrow:
        if (targetId == null) {
          return state.copyWith(message: 'Select a GABA target first.');
        }
        final result = const SuroyTiyanakSkillRuntime().useTaeThrow(
          attacker: attacker,
          pveState: state.session.pveState,
          statusState: state.skillState.status,
          targetId: targetId,
        );
        if (!result.applied) {
          return state.copyWith(message: result.message);
        }
        return consume(
          next: state.copyWith(
            skillState: state.skillState.copyWith(
              status: result.statusState,
            ),
          ),
          message: 'TIYANAK - TAE THROW: ${result.message}',
        );
      case SuroyReplaySkillId.tiyanakBakho:
        final zone = const SuroyTiyanakSkillRuntime().bakhoZone(
          tiyanak: attacker,
          adjacency: _adjacency,
        );
        if (zone.isEmpty) {
          return state.copyWith(message: 'Bakho could not form a zone.');
        }
        return consume(
          next: state.copyWith(
            skillState: state.skillState.copyWith(
              bakhoMobilityHexes: Set<int>.unmodifiable(zone),
            ),
          ),
          message:
              'TIYANAK - BAKHO: mobility zone active until the next GABA turn.',
        );
    }
  }

  SuroyReplayCourtState searchSelectedHex(SuroyReplayCourtState state) {
    final beingId = state.selectedBeingId;
    final being = beingId == null ? null : state.party.beings[beingId];
    if (being == null || !being.isActive) {
      return state.copyWith(message: 'Select an active allied Being first.');
    }

    final result = replay.searchAtHex(
      session: state.session,
      hex: being.hex,
      carrierBeingId: being.runtimeId,
    );
    return state.copyWith(
      session: result.session,
      message: result.message,
    );
  }

  SuroyReplayCourtState extractSelectedCarrier(
    SuroyReplayCourtState state,
  ) {
    final beingId = state.selectedBeingId;
    final being = beingId == null ? null : state.party.beings[beingId];
    if (being == null || !being.isActive) {
      return state.copyWith(message: 'Select an active allied Being first.');
    }

    final result = replay.reachExtraction(
      session: state.session,
      hex: being.hex,
      carrierBeingId: being.runtimeId,
    );
    return state.copyWith(
      session: result.session,
      message: result.message,
    );
  }

  SuroyReplayCourtState runGabaTurn(SuroyReplayCourtState state) {
    if (state.party.activeBeings.isEmpty) {
      return state.copyWith(message: 'No active allied Being remains.');
    }

    final targets = <SuroyPveEnemyTarget>[
      for (final being in state.party.activeBeings)
        if (!state.skillState.aswang.isBalatKayoActive(being.runtimeId)) ...[
          SuroyPveEnemyTarget(
            runtimeId: '${being.runtimeId}::upper',
            damageRecipientId: being.runtimeId,
            hex: being.hex,
            hp: being.hp,
            rangedAttackPriority:
                being.kind == SuroyPlayerBeingKind.kapre,
          ),
          if (being.hasSplitBody)
            SuroyPveEnemyTarget(
              runtimeId: '${being.runtimeId}::lower',
              damageRecipientId: being.runtimeId,
              hex: being.secondaryHex!,
              hp: being.hp,
              damageMultiplierPercent: 150,
            ),
        ],
    ];

    final modifiers = SuroyEncounterDifficultyCatalog.forDifficulty(
      state.session.difficulty,
    );
    final tacticalDirectives = gabaTactics.build(
      enemies: state.session.pveState.activeEnemies,
      targets: targets,
      carrierBeingId: state.session.carrierBeingId,
      activeWaterHexes: state.skillState.sirena.waterHexes,
    );
    final result = enemyTurns.resolveAgainstTargets(
      state: state.session.pveState,
      targets: targets,
      accessibleHexes: _allHexes,
      statusState: state.skillState.status,
      randomizedMoveEnemyIds:
          state.skillState.tikbalang.activePaikotEnemyIds,
      usokState: state.skillState.kapre,
      damagePercent: modifiers.gabaDamagePercent,
      tactics: tacticalDirectives,
    );

    var nextParty = state.party;
    var nextDuwende = state.skillState.duwende;
    var blockedDamage = 0;

    for (final action in result.actions) {
      final targetId = action.targetBeingId;
      if (targetId == null || action.damage <= 0) continue;
      final absorption = nextDuwende.absorbDamage(
        runtimeId: targetId,
        damage: action.damage,
      );
      nextDuwende = absorption.state;
      blockedDamage += absorption.blockedDamage;
      if (absorption.damageAfterShield <= 0) continue;
      nextParty = partyRuntime.applyDamage(
        state: nextParty,
        runtimeId: targetId,
        damage: absorption.damageAfterShield,
      );
    }

    final nakaugatResult = const SuroyKapreNakaugat().applyNewRound(
      partyState: nextParty,
      mapId: replayMapId,
    );
    nextParty = nakaugatResult.partyState;

    var nextSession = state.session.copyWith(pveState: result.state);
    final carrier = nextSession.carrierBeingId;
    if (carrier != null &&
        !(nextParty.beings[carrier]?.isActive ?? false)) {
      nextSession = replay.defeatCarrier(
        session: nextSession,
        beingId: carrier,
      ).session;
    }

    final nextTurn = state.turn.beginNextRound(
      nextParty.activeBeings.map((being) => being.runtimeId),
    );
    final nextSkills = state.skillState.copyWith(
      status: result.statusState,
      aswang: state.skillState.aswang.beginPlayerRound(nextTurn.round),
      tikbalang: state.skillState.tikbalang
          .consumePaikotForMoves(result.movedEnemyIds)
          .beginPlayerRound(nextTurn.round),
      kapre: state.skillState.kapre.afterRoundTransition(),
      duwende: nextDuwende.afterRoundTransition(),
      sirena: state.skillState.sirena.afterRoundTransition(),
      bakhoMobilityHexes: const <int>{},
    );

    final selected = state.selectedBeingId;
    final selectedStillActive =
        selected != null && (nextParty.beings[selected]?.isActive ?? false);
    final replacement = selectedStillActive
        ? selected
        : nextParty.firstActive?.runtimeId;

    final shieldText =
        blockedDamage > 0 ? ' TABI-TABI PO blocked $blockedDamage.' : '';
    final usokText = result.usokSuppressedEnemyIds.isNotEmpty
        ? ' USOK suppressed ${result.usokSuppressedEnemyIds.length}.'
        : '';
    final nakaugatText = nakaugatResult.totalHealing > 0
        ? ' NAKAUGAT restored ${nakaugatResult.totalHealing} HP.'
        : '';

    return state.copyWith(
      session: nextSession,
      party: nextParty,
      turn: nextTurn,
      skillState: nextSkills,
      selectedBeingId: replacement,
      message:
          'GABA TURN resolved.$shieldText$usokText$nakaugatText ROUND ${nextTurn.round} begins.',
    );
  }

}
