import '../pve/domain/suroy_sirena_boss_encounter_state.dart';
import '../domain/suroy_manananggal_lower_spawn_locations.dart';
import '../../../core/enums/affinity_type.dart';
import '../pixel_parity/domain/court17_biringan_hex_matrix.dart';
import '../pve/domain/suroy_duwende_skill_state.dart';
import '../objectives/domain/suroy_book1_endgame_siege_contract.dart';
import '../objectives/domain/suroy_objective_engine.dart';
import '../objectives/domain/suroy_objective_pressure.dart';
import '../objectives/domain/suroy_objective_pressure_engine.dart';
import '../pve/domain/suroy_aswang_skill_state.dart';
import '../pve/domain/suroy_book1_boss_combatant.dart';
import '../pve/domain/suroy_book1_boss_skill_state.dart';
import '../pve/domain/suroy_kapre_skill_state.dart';
import '../pve/domain/suroy_manananggal_skill_state.dart';
import '../pve/domain/suroy_pve_enemy.dart';
import '../pve/domain/suroy_pve_runtime.dart';
import '../pve/domain/suroy_pve_status_state.dart';
import '../pve/domain/suroy_pve_turn_state.dart';
import '../pve/domain/suroy_sirena_skill_state.dart';
import '../pve/domain/suroy_tikbalang_skill_state.dart';
import 'suroy_book1_endgame_encounter_snapshot.dart';

/// Typed reconstruction result for one canonical Book 1 endgame snapshot.
///
/// This object owns no gameplay behavior. Party state remains authoritative in
/// the existing player-party repository and is intentionally absent here.
class SuroyBook1EndgameDecodedRuntimeState {
  const SuroyBook1EndgameDecodedRuntimeState({
    required this.canonicalPhaseId,
    required this.mapId,
    required this.traySignature,
    required this.objective,
    required this.pressure,
    required this.pveRuntime,
    required this.combatTurn,
    required this.pveStatus,
    required this.book1BossSkill,
    required this.aswangSkill,
    required this.tikbalangSkill,
    required this.kapreSkill,
    required this.playerManananggalSkill,
    required this.sirenaSkill,
    this.duwendeSkill,
    required this.endgameActionsRemaining,
    required this.consumedOneShotIds,
  });

  final String canonicalPhaseId;
  final String mapId;
  final String traySignature;
  final SuroyObjectiveState? objective;
  final SuroyObjectivePressureState? pressure;
  final SuroyPveRuntimeState? pveRuntime;
  final SuroyPveTurnState? combatTurn;
  final SuroyPveStatusState? pveStatus;
  final SuroyBook1BossSkillState? book1BossSkill;
  final SuroyAswangSkillState? aswangSkill;
  final SuroyTikbalangSkillState? tikbalangSkill;
  final SuroyKapreSkillState? kapreSkill;
  final SuroyManananggalSkillState? playerManananggalSkill;
  final SuroySirenaSkillState? sirenaSkill;
  final SuroyDuwendeSkillState? duwendeSkill;
  final int? endgameActionsRemaining;
  final Set<String> consumedOneShotIds;
}

/// Pure JSON adapters around the existing Suroy runtime-owner classes.
///
/// The codec never advances objectives, emits waves, runs turns, consumes
/// actions, changes fog, or triggers story events.
class SuroyBook1EndgameRuntimeStateCodec {
  const SuroyBook1EndgameRuntimeStateCodec._();

  static SuroyBook1EndgameEncounterSnapshot capture({
    required String canonicalPhaseId,
    required String mapId,
    required String traySignature,
    SuroyObjectiveState? objective,
    SuroyObjectivePressureState? pressure,
    SuroyPveRuntimeState? pveRuntime,
    SuroyPveTurnState? combatTurn,
    SuroyPveStatusState? pveStatus,
    SuroyBook1BossSkillState? book1BossSkill,
    SuroyAswangSkillState? aswangSkill,
    SuroyTikbalangSkillState? tikbalangSkill,
    SuroyKapreSkillState? kapreSkill,
    SuroyManananggalSkillState? playerManananggalSkill,
    SuroySirenaSkillState? sirenaSkill,
    SuroyDuwendeSkillState? duwendeSkill,
    int? endgameActionsRemaining,
    Set<String> consumedOneShotIds = const <String>{},
  }) {
    return SuroyBook1EndgameEncounterSnapshot(
      canonicalPhaseId: canonicalPhaseId,
      mapId: mapId,
      traySignature: traySignature,
      objective: objective == null ? null : objectiveToJson(objective),
      pressure: pressure == null ? null : pressureToJson(pressure),
      pveRuntime: pveRuntime == null ? null : pveRuntimeToJson(pveRuntime),
      combatTurn: combatTurn == null ? null : combatTurnToJson(combatTurn),
      pveStatus: pveStatus == null ? null : pveStatusToJson(pveStatus),
      book1BossSkill:
          book1BossSkill == null ? null : book1BossSkillToJson(book1BossSkill),
      aswangSkill: aswangSkill == null ? null : aswangSkillToJson(aswangSkill),
      tikbalangSkill:
          tikbalangSkill == null ? null : tikbalangSkillToJson(tikbalangSkill),
      kapreSkill: kapreSkill == null ? null : kapreSkillToJson(kapreSkill),
      playerManananggalSkill: playerManananggalSkill == null
          ? null
          : manananggalSkillToJson(playerManananggalSkill),
      sirenaSkill: sirenaSkill == null ? null : sirenaSkillToJson(sirenaSkill),
      duwendeSkill: duwendeSkill == null ? null : duwendeSkillToJson(duwendeSkill),
      endgameActionsRemaining: endgameActionsRemaining,
      consumedOneShotIds: consumedOneShotIds,
    );
  }

  static SuroyBook1EndgameDecodedRuntimeState? restore(
    SuroyBook1EndgameEncounterSnapshot snapshot,
  ) {
    try {
      return SuroyBook1EndgameDecodedRuntimeState(
        canonicalPhaseId: snapshot.canonicalPhaseId,
        mapId: snapshot.mapId,
        traySignature: snapshot.traySignature,
        objective: snapshot.objective == null
            ? null
            : objectiveFromJson(snapshot.objective),
        pressure: snapshot.pressure == null
            ? null
            : pressureFromJson(snapshot.pressure),
        pveRuntime: snapshot.pveRuntime == null
            ? null
            : pveRuntimeFromJson(snapshot.pveRuntime),
        combatTurn: snapshot.combatTurn == null
            ? null
            : combatTurnFromJson(snapshot.combatTurn),
        pveStatus: snapshot.pveStatus == null
            ? null
            : pveStatusFromJson(snapshot.pveStatus),
        book1BossSkill: snapshot.book1BossSkill == null
            ? null
            : book1BossSkillFromJson(snapshot.book1BossSkill),
        aswangSkill: snapshot.aswangSkill == null
            ? null
            : aswangSkillFromJson(snapshot.aswangSkill),
        tikbalangSkill: snapshot.tikbalangSkill == null
            ? null
            : tikbalangSkillFromJson(snapshot.tikbalangSkill),
        kapreSkill: snapshot.kapreSkill == null
            ? null
            : kapreSkillFromJson(snapshot.kapreSkill),
        playerManananggalSkill: snapshot.playerManananggalSkill == null
            ? null
            : manananggalSkillFromJson(snapshot.playerManananggalSkill),
        sirenaSkill: snapshot.sirenaSkill == null
            ? null
            : sirenaSkillFromJson(snapshot.sirenaSkill),
        duwendeSkill: snapshot.duwendeSkill == null
            ? null
            : duwendeSkillFromJson(snapshot.duwendeSkill),
        endgameActionsRemaining: snapshot.endgameActionsRemaining,
        consumedOneShotIds:
            Set<String>.unmodifiable(snapshot.consumedOneShotIds),
      );
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    }
  }

  // Optional v1 extension: historical snapshots retain their original shape.
  static Map<String, Object?> duwendeSkillToJson(SuroyDuwendeSkillState state) =>
      <String, Object?>{
        'punsoLastUsedRoundByBeingId': _sortedStringIntMap(state.punsoLastUsedRoundByBeingId),
        'tabiTabiLastUsedRoundByBeingId': _sortedStringIntMap(state.tabiTabiLastUsedRoundByBeingId),
        'tabiTabiShieldByBeingId': _sortedStringIntMap(state.tabiTabiShieldByBeingId),
      };

  static SuroyDuwendeSkillState duwendeSkillFromJson(Object? json) {
    final map = _map(json, 'duwendeSkill');
    return SuroyDuwendeSkillState(
      punsoLastUsedRoundByBeingId: _stringIntMap(map['punsoLastUsedRoundByBeingId'], 'duwendeSkill.punso'),
      tabiTabiLastUsedRoundByBeingId: _stringIntMap(map['tabiTabiLastUsedRoundByBeingId'], 'duwendeSkill.tabi'),
      tabiTabiShieldByBeingId: _stringIntMap(map['tabiTabiShieldByBeingId'], 'duwendeSkill.shield'),
    );
  }

  static Map<String, Object?> objectiveToJson(SuroyObjectiveState state) {
    return <String, Object?>{
      'definitionId': state.definitionId,
      'status': state.status.name,
      'round': state.round,
      'heldRounds': state.heldRounds,
      'foundItems': _sortedStrings(state.foundItems),
      'itemHexes': _sortedStringIntMap(state.itemHexes),
      'eliminations': state.eliminations,
      'ritualsDisrupted': state.ritualsDisrupted,
      'survivalRounds': state.survivalRounds,
      'reachedExtraction': state.reachedExtraction,
      'reachedEscape': state.reachedEscape,
      'defenseIntact': state.defenseIntact,
    };
  }

  static SuroyObjectiveState objectiveFromJson(Object? json) {
    final map = _map(json, 'objective');
    return SuroyObjectiveState(
      definitionId: _string(map['definitionId'], 'objective.definitionId'),
      status: _enumValue(
        map['status'],
        SuroyObjectiveStatus.values,
        'objective.status',
      ),
      round: _int(map['round'], 'objective.round'),
      heldRounds: _int(map['heldRounds'], 'objective.heldRounds'),
      foundItems: _stringSet(map['foundItems'], 'objective.foundItems'),
      itemHexes: _stringIntMap(map['itemHexes'], 'objective.itemHexes'),
      eliminations: _int(map['eliminations'], 'objective.eliminations'),
      ritualsDisrupted:
          _int(map['ritualsDisrupted'], 'objective.ritualsDisrupted'),
      survivalRounds:
          _int(map['survivalRounds'], 'objective.survivalRounds'),
      reachedExtraction:
          _bool(map['reachedExtraction'], 'objective.reachedExtraction'),
      reachedEscape: _bool(map['reachedEscape'], 'objective.reachedEscape'),
      defenseIntact: _bool(map['defenseIntact'], 'objective.defenseIntact'),
    );
  }

  static Map<String, Object?> pressureToJson(
    SuroyObjectivePressureState state,
  ) {
    return <String, Object?>{
      'emittedWaveIds': _sortedStrings(state.emittedWaveIds),
    };
  }

  static SuroyObjectivePressureState pressureFromJson(Object? json) {
    final map = _map(json, 'pressure');
    return SuroyObjectivePressureState(
      emittedWaveIds:
          _stringSet(map['emittedWaveIds'], 'pressure.emittedWaveIds'),
    );
  }

  static Map<String, Object?> pveRuntimeToJson(SuroyPveRuntimeState state) {
    return <String, Object?>{
      'enemies': _sortedObjectMap(
        state.enemies,
        (enemy) => <String, Object?>{
          'runtimeId': enemy.runtimeId,
          'waveId': enemy.waveId,
          'being': enemy.being.name,
          'modifiers': _sortedEnumNames(enemy.modifiers),
          'hex': enemy.hex,
          'maxHp': enemy.maxHp,
          'hp': enemy.hp,
          'status': enemy.status.name,
        },
      ),
      'book1Bosses': _sortedObjectMap(
        state.book1Bosses,
        (boss) => <String, Object?>{
          'runtimeId': boss.runtimeId,
          'boss': boss.boss.name,
          'hex': boss.hex,
          'maxHp': boss.maxHp,
          'hp': boss.hp,
          'status': boss.status.name,
          if (boss.bodyPart != SuroyBook1BossBodyPart.whole) 'bodyPart': boss.bodyPart.name,
          if (boss.respawnRound != null) 'respawnRound': boss.respawnRound,
        },
      ),
      'waves': _sortedObjectMap(
        state.waves,
        (wave) => <String, Object?>{
          'waveId': wave.waveId,
          'sequence': wave.sequence,
          'enemyIds': _sortedStrings(wave.enemyIds),
        },
      ),
      'completedWaveIds': _sortedStrings(state.completedWaveIds),
      'nextRuntimeOrdinal': state.nextRuntimeOrdinal,
    };
  }

  static SuroyPveRuntimeState pveRuntimeFromJson(Object? json) {
    final map = _map(json, 'pveRuntime');
    final enemies = <String, SuroyPveEnemy>{};
    for (final entry in _map(map['enemies'], 'pveRuntime.enemies').entries) {
      final item = _map(entry.value, 'pveRuntime.enemies.${entry.key}');
      final enemy = SuroyPveEnemy(
        runtimeId: _string(item['runtimeId'], 'enemy.runtimeId'),
        waveId: _string(item['waveId'], 'enemy.waveId'),
        being: _enumValue(
          item['being'],
          SuroyGabaBeingKind.values,
          'enemy.being',
        ),
        modifiers: _enumSet(
          item['modifiers'],
          SuroyGabaModifier.values,
          'enemy.modifiers',
        ),
        hex: _int(item['hex'], 'enemy.hex'),
        maxHp: _int(item['maxHp'], 'enemy.maxHp'),
        hp: _int(item['hp'], 'enemy.hp'),
        status: _enumValue(
          item['status'],
          SuroyPveUnitStatus.values,
          'enemy.status',
        ),
      );
      if (enemy.runtimeId != entry.key) {
        throw FormatException('Enemy map key does not match ${enemy.runtimeId}.');
      }
      enemies[entry.key] = enemy;
    }

    final bosses = <String, SuroyBook1BossCombatant>{};
    for (final entry
        in _map(map['book1Bosses'], 'pveRuntime.book1Bosses').entries) {
      final item = _map(entry.value, 'pveRuntime.book1Bosses.${entry.key}');
      final boss = SuroyBook1BossCombatant(
        runtimeId: _string(item['runtimeId'], 'book1Boss.runtimeId'),
        boss: _enumValue(
          item['boss'],
          SuroyBook1EndgameBoss.values,
          'book1Boss.boss',
        ),
        hex: _int(item['hex'], 'book1Boss.hex'),
        maxHp: _int(item['maxHp'], 'book1Boss.maxHp'),
        hp: _int(item['hp'], 'book1Boss.hp'),
        bodyPart: item.containsKey('bodyPart') ? _enumValue(item['bodyPart'],
          SuroyBook1BossBodyPart.values, 'book1Boss.bodyPart') : SuroyBook1BossBodyPart.whole,
        respawnRound: item['respawnRound'] == null ? null : _int(item['respawnRound'], 'book1Boss.respawnRound'),
        status: _enumValue(
          item['status'],
          SuroyBook1BossCombatantStatus.values,
          'book1Boss.status',
        ),
      );
      if (boss.runtimeId != entry.key) {
        throw FormatException('Boss map key does not match ${boss.runtimeId}.');
      }
      if (boss.bodyPart != SuroyBook1BossBodyPart.whole &&
          (boss.boss != SuroyBook1EndgameBoss.manananggal || boss.hp < 0 ||
           boss.maxHp <= 0 || boss.hp > boss.maxHp || boss.hex < 0 || boss.hex >= 30 ||
           ((boss.hp == 0) != (boss.status == SuroyBook1BossCombatantStatus.defeated)) ||
           boss.runtimeId != (boss.isLowerBody ? 'book1_boss_manananggal:lower' : 'book1_boss_manananggal'))) {
        throw const FormatException('Invalid split boss identity or health.');
      }
      if (boss.respawnRound != null && (!boss.isUpperBody || !boss.isDefeated || boss.respawnRound! < 1)) {
        throw const FormatException('Invalid upper body return round.');
      }
      bosses[entry.key] = boss;
    }

    final waves = <String, SuroyPveWaveState>{};
    for (final entry in _map(map['waves'], 'pveRuntime.waves').entries) {
      final item = _map(entry.value, 'pveRuntime.waves.${entry.key}');
      final wave = SuroyPveWaveState(
        waveId: _string(item['waveId'], 'wave.waveId'),
        sequence: _int(item['sequence'], 'wave.sequence'),
        enemyIds: _stringSet(item['enemyIds'], 'wave.enemyIds'),
      );
      if (wave.waveId != entry.key) {
        throw FormatException('Wave map key does not match ${wave.waveId}.');
      }
      waves[entry.key] = wave;
    }

    final split = bosses.values.where((b) => b.bodyPart != SuroyBook1BossBodyPart.whole);
    if (split.isNotEmpty) {
      final upper = bosses['book1_boss_manananggal'];
      final lower = bosses['book1_boss_manananggal:lower'];
      if (upper == null || lower == null || !upper.isUpperBody || !lower.isLowerBody ||
          upper.maxHp != lower.maxHp * 2 ||
          !(SuroyManananggalLowerSpawnLocations.internalHexes.contains(lower.hex) ||
            Court17BiringanHexMatrix.affinitiesAtGlobalHex(lower.hex).contains(AffinityType.village) ||
            // K40 stored positions stay authoritative; never relocate on open.
            Court17BiringanHexMatrix.atGlobalHex(lower.hex).primaryAffinity == AffinityType.village) ||
          (upper.isActive && lower.isActive && upper.hex == lower.hex) ||
          (lower.isDefeated && (!upper.isDefeated || upper.respawnRound != null)) ||
          (lower.isActive && upper.isDefeated && upper.respawnRound == null)) {
        throw const FormatException('Incomplete split boss snapshot.');
      }
    }
    return SuroyPveRuntimeState(
      enemies: Map<String, SuroyPveEnemy>.unmodifiable(enemies),
      book1Bosses:
          Map<String, SuroyBook1BossCombatant>.unmodifiable(bosses),
      waves: Map<String, SuroyPveWaveState>.unmodifiable(waves),
      completedWaveIds: _stringSet(
        map['completedWaveIds'],
        'pveRuntime.completedWaveIds',
      ),
      nextRuntimeOrdinal:
          _int(map['nextRuntimeOrdinal'], 'pveRuntime.nextRuntimeOrdinal'),
    );
  }

  static Map<String, Object?> combatTurnToJson(SuroyPveTurnState state) {
    return <String, Object?>{
      'round': state.round,
      'phase': state.phase.name,
      'usageByBeingId': _sortedObjectMap(
        state.usageByBeingId,
        (usage) => <String, Object?>{
          'moveUsed': usage.moveUsed,
          'attackUsed': usage.attackUsed,
        },
      ),
    };
  }

  static SuroyPveTurnState combatTurnFromJson(Object? json) {
    final map = _map(json, 'combatTurn');
    final usage = <String, SuroyPlayerActionUsage>{};
    for (final entry
        in _map(map['usageByBeingId'], 'combatTurn.usageByBeingId').entries) {
      final item = _map(entry.value, 'combatTurn.usageByBeingId.${entry.key}');
      usage[entry.key] = SuroyPlayerActionUsage(
        moveUsed: _bool(item['moveUsed'], 'usage.moveUsed'),
        attackUsed: _bool(item['attackUsed'], 'usage.attackUsed'),
      );
    }
    return SuroyPveTurnState(
      round: _int(map['round'], 'combatTurn.round'),
      phase: _enumValue(
        map['phase'],
        SuroyPveTurnPhase.values,
        'combatTurn.phase',
      ),
      usageByBeingId:
          Map<String, SuroyPlayerActionUsage>.unmodifiable(usage),
    );
  }

  static Map<String, Object?> pveStatusToJson(SuroyPveStatusState state) {
    return <String, Object?>{
      'byEnemyId': _sortedObjectMap(
        state.byEnemyId,
        (effect) => <String, Object?>{
          'attackDisabledTurns': effect.attackDisabledTurns,
          'movementDisabledTurns': effect.movementDisabledTurns,
        },
      ),
    };
  }

  static SuroyPveStatusState pveStatusFromJson(Object? json) {
    final map = _map(json, 'pveStatus');
    final statuses = <String, SuroyPveUnitStatusEffect>{};
    for (final entry in _map(map['byEnemyId'], 'pveStatus.byEnemyId').entries) {
      final item = _map(entry.value, 'pveStatus.byEnemyId.${entry.key}');
      statuses[entry.key] = SuroyPveUnitStatusEffect(
        attackDisabledTurns:
            _int(item['attackDisabledTurns'], 'status.attackDisabledTurns'),
        movementDisabledTurns:
            _int(item['movementDisabledTurns'], 'status.movementDisabledTurns'),
      );
    }
    return SuroyPveStatusState(
      byEnemyId:
          Map<String, SuroyPveUnitStatusEffect>.unmodifiable(statuses),
    );
  }

  static Map<String, Object?> book1BossSkillToJson(
    SuroyBook1BossSkillState state,
  ) {
    if (state.sirenaEncounterByBoss.keys.any((id) => id.trim().isEmpty)) {
      throw const FormatException('Empty Sirena boss ID');
    }
    return <String, Object?>{
      if (state.sirenaEncounterByBoss.isNotEmpty)
        'sirenaEncounterByBoss': {
          for (final id in (state.sirenaEncounterByBoss.keys.toList()..sort()))
            id: state.sirenaEncounterByBoss[id]!.toJson(),
        },
      'tiyanakBakhoUsedBossIds': state.tiyanakBakhoUsedBossIds.toList()..sort(),
      'pagaspasLastUsedRoundByBoss':
          _sortedStringIntMap(state.pagaspasLastUsedRoundByBoss),
    };
  }

  static SuroyBook1BossSkillState book1BossSkillFromJson(Object? json) {
    final map = _map(json, 'book1BossSkill');
    final sirena = <String, SuroySirenaBossEncounterState>{};
    if (map.containsKey('sirenaEncounterByBoss')) {
      final entries = _map(map['sirenaEncounterByBoss'], 'sirenaEncounterByBoss');
      for (final entry in entries.entries) {
        if (entry.key.trim().isEmpty) throw const FormatException('Empty Sirena boss ID');
        sirena[entry.key] = SuroySirenaBossEncounterState.fromJson(entry.value);
      }
    }
    return SuroyBook1BossSkillState(
      sirenaEncounterByBoss: Map.unmodifiable(sirena),
      tiyanakBakhoUsedBossIds: map.containsKey('tiyanakBakhoUsedBossIds')
          ? _stringSet(map['tiyanakBakhoUsedBossIds'], 'book1BossSkill.tiyanakBakhoUsedBossIds')
          : const <String>{},
      pagaspasLastUsedRoundByBoss: _stringIntMap(
        map['pagaspasLastUsedRoundByBoss'],
        'book1BossSkill.pagaspasLastUsedRoundByBoss',
      ),
    );
  }

  static Map<String, Object?> aswangSkillToJson(SuroyAswangSkillState state) {
    return <String, Object?>{
      'balatKayoActivatedRoundByBeing':
          _sortedStringIntMap(state.balatKayoActivatedRoundByBeing),
      'balatKayoLastUsedRoundByBeing':
          _sortedStringIntMap(state.balatKayoLastUsedRoundByBeing),
    };
  }

  static SuroyAswangSkillState aswangSkillFromJson(Object? json) {
    final map = _map(json, 'aswangSkill');
    return SuroyAswangSkillState(
      balatKayoActivatedRoundByBeing: _stringIntMap(
        map['balatKayoActivatedRoundByBeing'],
        'aswangSkill.balatKayoActivatedRoundByBeing',
      ),
      balatKayoLastUsedRoundByBeing: _stringIntMap(
        map['balatKayoLastUsedRoundByBeing'],
        'aswangSkill.balatKayoLastUsedRoundByBeing',
      ),
    );
  }

  static Map<String, Object?> tikbalangSkillToJson(
    SuroyTikbalangSkillState state,
  ) {
    return <String, Object?>{
      'paikotIkotAppliedRoundByEnemy':
          _sortedStringIntMap(state.paikotIkotAppliedRoundByEnemy),
      'ikotIkotLastUsedRoundByBeing':
          _sortedStringIntMap(state.ikotIkotLastUsedRoundByBeing),
    };
  }

  static SuroyTikbalangSkillState tikbalangSkillFromJson(Object? json) {
    final map = _map(json, 'tikbalangSkill');
    return SuroyTikbalangSkillState(
      paikotIkotAppliedRoundByEnemy: _stringIntMap(
        map['paikotIkotAppliedRoundByEnemy'],
        'tikbalangSkill.paikotIkotAppliedRoundByEnemy',
      ),
      ikotIkotLastUsedRoundByBeing: _stringIntMap(
        map['ikotIkotLastUsedRoundByBeing'],
        'tikbalangSkill.ikotIkotLastUsedRoundByBeing',
      ),
    );
  }

  static Map<String, Object?> kapreSkillToJson(SuroyKapreSkillState state) {
    final cloud = state.usokCloud;
    return <String, Object?>{
      if (cloud != null)
        'usokCloud': <String, Object?>{
          'sourceRuntimeId': cloud.sourceRuntimeId,
          'centerHex': cloud.centerHex,
          'hexes': _sortedInts(cloud.hexes),
          'remainingRoundTransitions': cloud.remainingRoundTransitions,
        },
    };
  }

  static SuroyKapreSkillState kapreSkillFromJson(Object? json) {
    final map = _map(json, 'kapreSkill');
    final rawCloud = map['usokCloud'];
    if (rawCloud == null) return const SuroyKapreSkillState();
    final cloud = _map(rawCloud, 'kapreSkill.usokCloud');
    return SuroyKapreSkillState(
      usokCloud: SuroyUsokCloud(
        sourceRuntimeId:
            _string(cloud['sourceRuntimeId'], 'usokCloud.sourceRuntimeId'),
        centerHex: _int(cloud['centerHex'], 'usokCloud.centerHex'),
        hexes: _intSet(cloud['hexes'], 'usokCloud.hexes'),
        remainingRoundTransitions: _int(
          cloud['remainingRoundTransitions'],
          'usokCloud.remainingRoundTransitions',
        ),
      ),
    );
  }

  static Map<String, Object?> manananggalSkillToJson(
    SuroyManananggalSkillState state,
  ) {
    return <String, Object?>{
      'pagaspasLastUsedRoundByBeingId':
          _sortedStringIntMap(state.pagaspasLastUsedRoundByBeingId),
    };
  }

  static SuroyManananggalSkillState manananggalSkillFromJson(Object? json) {
    final map = _map(json, 'playerManananggalSkill');
    return SuroyManananggalSkillState(
      pagaspasLastUsedRoundByBeingId: _stringIntMap(
        map['pagaspasLastUsedRoundByBeingId'],
        'playerManananggalSkill.pagaspasLastUsedRoundByBeingId',
      ),
    );
  }

  static Map<String, Object?> sirenaSkillToJson(SuroySirenaSkillState state) {
    return <String, Object?>{
      'flashFloodBySirenaId': _sortedObjectMap(
        state.flashFloodBySirenaId,
        (field) => <String, Object?>{
          'sourceRuntimeId': field.sourceRuntimeId,
          'centerHex': field.centerHex,
          'hexes': _sortedInts(field.hexes),
          'remainingRoundTransitions': field.remainingRoundTransitions,
        },
      ),
      'luringSongLastUsedRoundByBeingId':
          _sortedStringIntMap(state.luringSongLastUsedRoundByBeingId),
    };
  }

  static SuroySirenaSkillState sirenaSkillFromJson(Object? json) {
    final map = _map(json, 'sirenaSkill');
    final fields = <String, SuroyFlashFloodField>{};
    for (final entry in _map(
      map['flashFloodBySirenaId'],
      'sirenaSkill.flashFloodBySirenaId',
    ).entries) {
      final item = _map(entry.value, 'flashFloodBySirenaId.${entry.key}');
      final field = SuroyFlashFloodField(
        sourceRuntimeId:
            _string(item['sourceRuntimeId'], 'flashFlood.sourceRuntimeId'),
        centerHex: _int(item['centerHex'], 'flashFlood.centerHex'),
        hexes: _intSet(item['hexes'], 'flashFlood.hexes'),
        remainingRoundTransitions: _int(
          item['remainingRoundTransitions'],
          'flashFlood.remainingRoundTransitions',
        ),
      );
      if (field.sourceRuntimeId != entry.key) {
        throw FormatException(
          'Flash Flood map key does not match ${field.sourceRuntimeId}.',
        );
      }
      fields[entry.key] = field;
    }
    return SuroySirenaSkillState(
      flashFloodBySirenaId:
          Map<String, SuroyFlashFloodField>.unmodifiable(fields),
      luringSongLastUsedRoundByBeingId: _stringIntMap(
        map['luringSongLastUsedRoundByBeingId'],
        'sirenaSkill.luringSongLastUsedRoundByBeingId',
      ),
    );
  }

  static Map<String, Object?> _map(Object? value, String field) {
    if (value is! Map) throw FormatException('$field must be a map.');
    final result = <String, Object?>{};
    for (final entry in value.entries) {
      if (entry.key is! String) {
        throw FormatException('$field keys must be strings.');
      }
      result[entry.key as String] = entry.value;
    }
    return result;
  }

  static String _string(Object? value, String field) {
    if (value is! String || value.isEmpty) {
      throw FormatException('$field must be a non-empty string.');
    }
    return value;
  }

  static bool _bool(Object? value, String field) {
    if (value is! bool) throw FormatException('$field must be a bool.');
    return value;
  }

  static int _int(Object? value, String field) {
    if (value is! num || !value.isFinite || value != value.toInt()) {
      throw FormatException('$field must be an integer.');
    }
    return value.toInt();
  }

  static T _enumValue<T extends Enum>(
    Object? value,
    Iterable<T> values,
    String field,
  ) {
    if (value is String) {
      for (final candidate in values) {
        if (candidate.name == value) return candidate;
      }
    }
    throw FormatException('$field contains an unknown enum name.');
  }

  static Set<T> _enumSet<T extends Enum>(
    Object? value,
    Iterable<T> values,
    String field,
  ) {
    final list = _list(value, field);
    return Set<T>.unmodifiable(
      list.map((item) => _enumValue(item, values, field)),
    );
  }

  static List<Object?> _list(Object? value, String field) {
    if (value is! List) throw FormatException('$field must be a list.');
    return value.cast<Object?>();
  }

  static Set<String> _stringSet(Object? value, String field) {
    final result = <String>{};
    for (final item in _list(value, field)) {
      result.add(_string(item, field));
    }
    return Set<String>.unmodifiable(result);
  }

  static Set<int> _intSet(Object? value, String field) {
    return Set<int>.unmodifiable(
      _list(value, field).map((item) => _int(item, field)),
    );
  }

  static Map<String, int> _stringIntMap(Object? value, String field) {
    final source = _map(value, field);
    return Map<String, int>.unmodifiable(
      <String, int>{
        for (final entry in source.entries)
          entry.key: _int(entry.value, '$field.${entry.key}'),
      },
    );
  }

  static List<String> _sortedStrings(Iterable<String> values) {
    return values.toList()..sort();
  }

  static List<int> _sortedInts(Iterable<int> values) {
    return values.toList()..sort();
  }

  static List<String> _sortedEnumNames(Iterable<Enum> values) {
    return values.map((value) => value.name).toList()..sort();
  }

  static Map<String, Object?> _sortedStringIntMap(Map<String, int> source) {
    final keys = source.keys.toList()..sort();
    return <String, Object?>{for (final key in keys) key: source[key]};
  }

  static Map<String, Object?> _sortedObjectMap<T>(
    Map<String, T> source,
    Map<String, Object?> Function(T value) encode,
  ) {
    final keys = source.keys.toList()..sort();
    return <String, Object?>{
      for (final key in keys) key: encode(source[key] as T),
    };
  }
}
