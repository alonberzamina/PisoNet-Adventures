import '../../story_panels/domain/story_panel_sequence.dart';
import 'suroy_bakunawa_final_battle.dart';
import '../court/domain/suroy_court_3x10_foundation.dart';

class SuroyBakunawaRuntimeUnit {
  const SuroyBakunawaRuntimeUnit({
    required this.id,
    required this.beingId,
    required this.hex,
    required this.wave,
    required this.aspect,
  });

  final String id;
  final String beingId;
  final int hex;
  final int wave;
  final SuroyGabaAspect aspect;
}

class SuroyBakunawaRuntimeState {
  const SuroyBakunawaRuntimeState({
    required this.battle,
    required this.kaptanHex,
    required this.anchorHexes,
    required this.clearedAnchorHexes,
    required this.units,
    required this.objective,
    this.panelEvent,
    this.defeatedUnitIds = const <String>{},
    this.lastKidlatRound = 0,
    this.pendingBakunawaTurn = false,
    this.bakunawaAttackPulse = 0,
    this.lastKaptanMoveRound = 0,
    this.kidlatStrikeCount = 0,
    this.holyRainStrikeCount = 0,
  });

  final SuroyBakunawaBattleState battle;
  final int kaptanHex;
  final Set<int> anchorHexes;
  final Set<int> clearedAnchorHexes;
  final List<SuroyBakunawaRuntimeUnit> units;
  /// Units stay in the authored wave history after an attack defeats them.
  final Set<String> defeatedUnitIds;
  final int lastKidlatRound;
  final bool pendingBakunawaTurn;
  final int bakunawaAttackPulse;
  final int lastKaptanMoveRound;
  final int kidlatStrikeCount;
  final int holyRainStrikeCount;
  List<SuroyBakunawaRuntimeUnit> get activeUnits => units
      .where((unit) => !defeatedUnitIds.contains(unit.id)).toList();
  final String objective;
  final StoryPanelSemanticEvent? panelEvent;

  bool get holyRainReady =>
      !pendingBakunawaTurn &&
      (battle.phase == SuroyBakunawaBattlePhase.holyRainOneReady ||
      (battle.phase == SuroyBakunawaBattlePhase.exposed &&
          battle.holyRainCasts == 1) ||
      battle.phase == SuroyBakunawaBattlePhase.holyRainTwoReady ||
      (battle.phase == SuroyBakunawaBattlePhase.finalInvocation &&
          battle.holyRainCasts == 2));

  bool get bakunawaFullyManifested =>
      battle.phase == SuroyBakunawaBattlePhase.finalInvocation &&
      battle.holyRainCasts == 2;

  bool get canKidlatBakunawa => !battle.finished && !pendingBakunawaTurn &&
      (battle.phase == SuroyBakunawaBattlePhase.holyRainOneReady ||
          battle.phase == SuroyBakunawaBattlePhase.exposed ||
          battle.phase == SuroyBakunawaBattlePhase.finalInvocation);

  bool get onFinalInvocationHex =>
      kaptanHex == 19 &&
      (battle.phase == SuroyBakunawaBattlePhase.finalInvocation ||
          battle.phase == SuroyBakunawaBattlePhase.holyRainTwoReady);

  SuroyBakunawaRuntimeState copyWith({
    SuroyBakunawaBattleState? battle,
    int? kaptanHex,
    Set<int>? anchorHexes,
    Set<int>? clearedAnchorHexes,
    List<SuroyBakunawaRuntimeUnit>? units,
    Set<String>? defeatedUnitIds,
    int? lastKidlatRound,
    bool? pendingBakunawaTurn,
    int? bakunawaAttackPulse,
    int? lastKaptanMoveRound,
    int? kidlatStrikeCount,
    int? holyRainStrikeCount,
    String? objective,
    StoryPanelSemanticEvent? panelEvent,
    bool clearPanelEvent = false,
  }) =>
      SuroyBakunawaRuntimeState(
        battle: battle ?? this.battle,
        kaptanHex: kaptanHex ?? this.kaptanHex,
        anchorHexes: anchorHexes ?? this.anchorHexes,
        clearedAnchorHexes:
            clearedAnchorHexes ?? this.clearedAnchorHexes,
        units: units ?? this.units,
        defeatedUnitIds: defeatedUnitIds ?? this.defeatedUnitIds,
        lastKidlatRound: lastKidlatRound ?? this.lastKidlatRound,
        pendingBakunawaTurn: pendingBakunawaTurn ?? this.pendingBakunawaTurn,
        bakunawaAttackPulse: bakunawaAttackPulse ?? this.bakunawaAttackPulse,
        lastKaptanMoveRound: lastKaptanMoveRound ?? this.lastKaptanMoveRound,
        kidlatStrikeCount: kidlatStrikeCount ?? this.kidlatStrikeCount,
        holyRainStrikeCount:
            holyRainStrikeCount ?? this.holyRainStrikeCount,
        objective: objective ?? this.objective,
        panelEvent:
            clearPanelEvent ? null : (panelEvent ?? this.panelEvent),
      );
}

class SuroyBakunawaFinalBattleRuntime {
  const SuroyBakunawaFinalBattleRuntime({
    this.service = const SuroyBakunawaBattleService(),
  });

  final SuroyBakunawaBattleService service;

  static const Set<int> anchorHexes = <int>{8, 14};
  // The seven GABA Beings revealed behind Bakunawa are the battle's Court
  // army. Keep their identities and positions when the battle starts.
  static const List<SuroyBakunawaRuntimeUnit> revealedArmy =
      <SuroyBakunawaRuntimeUnit>[
    SuroyBakunawaRuntimeUnit(id: 'k1068:gaba:1', beingId: 'aswang',
        hex: 18, wave: 1, aspect: SuroyGabaAspect.veiled),
    SuroyBakunawaRuntimeUnit(id: 'k1068:gaba:2', beingId: 'tiyanak',
        hex: 20, wave: 1, aspect: SuroyGabaAspect.corrupting),
    SuroyBakunawaRuntimeUnit(id: 'k1068:gaba:3', beingId: 'tikbalang',
        hex: 22, wave: 1, aspect: SuroyGabaAspect.relentless),
    SuroyBakunawaRuntimeUnit(id: 'k1068:gaba:4', beingId: 'duwende',
        hex: 24, wave: 1, aspect: SuroyGabaAspect.frenzied),
    SuroyBakunawaRuntimeUnit(id: 'k1068:gaba:5', beingId: 'kapre',
        hex: 25, wave: 1, aspect: SuroyGabaAspect.relentless),
    SuroyBakunawaRuntimeUnit(id: 'k1068:gaba:6', beingId: 'aswang',
        hex: 27, wave: 1, aspect: SuroyGabaAspect.veiled),
    SuroyBakunawaRuntimeUnit(id: 'k1068:gaba:7', beingId: 'tiyanak',
        hex: 29, wave: 1, aspect: SuroyGabaAspect.corrupting),
  ];

  // Authored Court waves follow completed combat turns, at rear hexes outside
  // Kaptan's movement area. Existing revealed beings are never relocated.
  static const List<SuroyBakunawaRuntimeUnit> secondWave =
      <SuroyBakunawaRuntimeUnit>[
    SuroyBakunawaRuntimeUnit(id: 'ch19:gaba:wave2:aswang',
        beingId: 'aswang', hex: 25, wave: 2, aspect: SuroyGabaAspect.veiled),
    SuroyBakunawaRuntimeUnit(id: 'ch19:gaba:wave2:tiyanak',
        beingId: 'tiyanak', hex: 27, wave: 2,
        aspect: SuroyGabaAspect.corrupting),
  ];
  static const List<SuroyBakunawaRuntimeUnit> thirdWave =
      <SuroyBakunawaRuntimeUnit>[
    SuroyBakunawaRuntimeUnit(id: 'ch19:gaba:wave3:tikbalang',
        beingId: 'tikbalang', hex: 29, wave: 3,
        aspect: SuroyGabaAspect.relentless),
  ];

  // Reinforcements use the existing persisted roster as their sequence owner.
  // Empty-space checks use Kaptan's current location, including rear moves.
  List<SuroyBakunawaRuntimeUnit> _reinforcements(
      SuroyBakunawaRuntimeState state, int wave) {
    final occupied = <int>{26, state.kaptanHex,
      ...SuroyCourt3x10Foundation.adjacentHexes(state.kaptanHex),
      for (final unit in state.activeUnits) unit.hex};
    final template = wave.isEven ? secondWave : thirdWave;
    final available = <int>[for (final hex in <int>{
      for (final unit in template) unit.hex, 25, 27, 29, 24, 22, 20, 18})
      if (!occupied.contains(hex)) hex];
    return <SuroyBakunawaRuntimeUnit>[
      for (var i = 0; i < template.length && i < available.length; i++)
        SuroyBakunawaRuntimeUnit(
          id: wave <= 3 ? template[i].id : 'ch19:gaba:wave$wave:$i',
          beingId: template[i].beingId, hex: available[i], wave: wave,
          aspect: template[i].aspect),
    ];
  }

  SuroyBakunawaRuntimeState create() {
    final battle = SuroyBakunawaBattleState.initial(service.rules);
    return SuroyBakunawaRuntimeState(
      battle: battle,
      // Court index 1 is the hex numbered 22 in the Siquijor presentation.
      kaptanHex: 1,
      anchorHexes: anchorHexes,
      clearedAnchorHexes: const <int>{},
      units: const <SuroyBakunawaRuntimeUnit>[],
      objective: 'Awaken the final battle.',
    );
  }

  SuroyBakunawaRuntimeState begin(SuroyBakunawaRuntimeState state) {
    final outcome = service.apply(
      state: state.battle,
      action: SuroyBakunawaActionKind.beginBattle,
    );
    return state.copyWith(
      battle: outcome.state,
      units: revealedArmy,
      objective: 'GABA Bakunawa waits behind its shroud.',
      panelEvent: outcome.panelEvent,
    );
  }

  SuroyBakunawaRuntimeState moveKaptan(
    SuroyBakunawaRuntimeState state,
    int targetHex,
  ) {
    if (state.battle.finished) return state;
    if (state.pendingBakunawaTurn || targetHex == 26 ||
        state.activeUnits.any((unit) => unit.hex == targetHex)) return state;
    if (!SuroyCourt3x10Foundation.isValidHex(targetHex) ||
        targetHex == state.kaptanHex) return state;
    var next = state.copyWith(
      kaptanHex: targetHex,
      lastKaptanMoveRound: state.battle.round,
      clearPanelEvent: true,
    );

    if (next.battle.phase == SuroyBakunawaBattlePhase.finalInvocation &&
        next.battle.holyRainCasts < 2 &&
        targetHex == service.rules.finalInvocationHex) {
      final outcome = service.apply(
        state: next.battle,
        action: SuroyBakunawaActionKind.reachInvocationHex,
        hex: targetHex,
      );
      next = next.copyWith(
        battle: outcome.state,
        objective: 'Call the final Holy Rain.',
        panelEvent: outcome.panelEvent,
      );
    }

    return next;
  }

  SuroyBakunawaRuntimeState clearAnchor(
    SuroyBakunawaRuntimeState state,
    int anchorHex,
  ) {
    if (!state.anchorHexes.contains(anchorHex) ||
        state.clearedAnchorHexes.contains(anchorHex)) {
      return state;
    }
    if (!_adjacent(state.kaptanHex, anchorHex) &&
        state.kaptanHex != anchorHex) {
      return state;
    }

    final outcome = service.apply(
      state: state.battle,
      action: SuroyBakunawaActionKind.clearGabaAnchor,
    );

    final cleared = <int>{
      ...state.clearedAnchorHexes,
      anchorHex,
    };

    return state.copyWith(
      battle: outcome.state,
      clearedAnchorHexes: cleared,
      objective: outcome.state.phase ==
              SuroyBakunawaBattlePhase.holyRainOneReady
          ? 'Call Holy Rain to break the GABA shroud.'
          : 'Break the remaining GABA anchor.',
      panelEvent: outcome.panelEvent,
    );
  }

  SuroyBakunawaRuntimeState castHolyRain(
    SuroyBakunawaRuntimeState state,
  ) {
    if (state.battle.finished || state.pendingBakunawaTurn) return state;
    // The boss reveal caps at two consecutive rains. Holy Rain remains an
    // available Court AOE afterward, including against later GABA waves.
    if (state.bakunawaFullyManifested) {
      final latestWave = state.units.fold<int>(1,
          (latest, unit) => unit.wave > latest ? unit.wave : latest);
      final arrivals = state.activeUnits.isEmpty
          ? _reinforcements(state, latestWave < 3 ? 3 : latestWave + 1)
          : const <SuroyBakunawaRuntimeUnit>[];
      return state.copyWith(
        holyRainStrikeCount: state.holyRainStrikeCount + 1,
        battle: arrivals.isEmpty ? state.battle : state.battle.copyWith(
            activeWave: arrivals.first.wave),
        units: <SuroyBakunawaRuntimeUnit>[...state.units, ...arrivals],
        defeatedUnitIds: <String>{...state.defeatedUnitIds,
            for (final unit in state.activeUnits) unit.id},
        objective: arrivals.isNotEmpty
            ? 'Another GABA wave manifests behind Bakunawa.'
            : state.activeUnits.isEmpty
                ? 'Holy Rain strikes. Bakunawa remains exposed.'
                : 'The GABA wave falls. Bakunawa remains exposed.',
        clearPanelEvent: true,
      );
    }
    final outcome = service.apply(
      state: state.battle,
      action: SuroyBakunawaActionKind.castHolyRain,
    );

    var objective = state.objective;
    if (outcome.state.phase == SuroyBakunawaBattlePhase.exposed) {
      objective = 'The shroud weakens around Bakunawa.';
    } else if (outcome.state.holyRainCasts == 2) {
      objective = 'Bakunawa is fully manifested.';
    }

    return state.copyWith(
      battle: outcome.state,
      holyRainStrikeCount: state.holyRainStrikeCount +
          (outcome.state.holyRainCasts > state.battle.holyRainCasts ? 1 : 0),
      pendingBakunawaTurn:
          outcome.state.holyRainCasts > state.battle.holyRainCasts,
      // The first rain defeats the seven revealed GABA beings in place.
      // Keep their original roster for the battle record and Court death poses.
      defeatedUnitIds: outcome.state.holyRainCasts > state.battle.holyRainCasts
          ? <String>{...state.defeatedUnitIds,
              for (final unit in state.activeUnits) unit.id}
          : state.defeatedUnitIds,
      objective: objective,
      panelEvent: outcome.panelEvent,
    );
  }

  /// Bakunawa can be targeted in any order. An early strike interrupts the
  /// two consecutive rains required for a finishing Kidlat Suntok.
  SuroyBakunawaRuntimeState kidlatSuntok(
    SuroyBakunawaRuntimeState state, {
    required String unitId,
    required Set<int> visibleHexes,
  }) {
    if (state.pendingBakunawaTurn) return state;
    if (unitId == 'gaba_bakunawa' && state.canKidlatBakunawa &&
        visibleHexes.contains(26)) {
      if (!state.bakunawaFullyManifested) {
        return state.copyWith(
          battle: state.battle.copyWith(
            phase: SuroyBakunawaBattlePhase.holyRainOneReady,
            holyRainCasts: 0,
          ),
          kidlatStrikeCount: state.kidlatStrikeCount + 1,
          objective: 'Bakunawa resists. Discover the attack sequence.',
          clearPanelEvent: true,
        );
      }
      final outcome = service.apply(state: state.battle,
          action: SuroyBakunawaActionKind.kidlatSuntok);
      if (outcome.state.phase != SuroyBakunawaBattlePhase.victory) {
        return state;
      }
      return state.copyWith(battle: outcome.state, kaptanHex: 26,
          kidlatStrikeCount: state.kidlatStrikeCount + 1,
          objective: 'GABA Bakunawa is defeated.', panelEvent: outcome.panelEvent);
    }
    if (state.battle.finished ||
        state.lastKidlatRound >= state.battle.round) return state;
    final targets = state.activeUnits.where((unit) =>
        unit.id == unitId && visibleHexes.contains(unit.hex));
    if (targets.length != 1) return state;
    return state.copyWith(
      battle: state.battle.copyWith(
        phase: SuroyBakunawaBattlePhase.holyRainOneReady, holyRainCasts: 0),
      kidlatStrikeCount: state.kidlatStrikeCount + 1,
      defeatedUnitIds: <String>{...state.defeatedUnitIds, unitId},
      lastKidlatRound: state.battle.round,
      clearPanelEvent: true,
    );
  }

  /// The GABA boss acts after KAPTAN's turn. Persist the hostile action
  /// separately so Continue Story cannot skip a pending Water Blast.
  SuroyBakunawaRuntimeState fullWaterBlast(
      SuroyBakunawaRuntimeState state) {
    if (!state.pendingBakunawaTurn || state.battle.finished) return state;
    final outcome = service.apply(state: state.battle,
        action: SuroyBakunawaActionKind.fullWaterBlast);
    if (identical(outcome.state, state.battle)) return state;
    final arrivals = outcome.state.finished ||
        state.units.any((unit) => unit.wave == 2)
        ? const <SuroyBakunawaRuntimeUnit>[] : _reinforcements(state, 2);
    return state.copyWith(
        battle: arrivals.isEmpty ? outcome.state : outcome.state.copyWith(
            activeWave: 2),
        units: <SuroyBakunawaRuntimeUnit>[...state.units, ...arrivals],
        pendingBakunawaTurn: false,
        bakunawaAttackPulse: state.bakunawaAttackPulse + 1,
        objective: outcome.state.finished
            ? 'KAPTAN was overwhelmed.' : arrivals.isEmpty
                ? state.objective : 'Another GABA wave manifests.',
        panelEvent: outcome.panelEvent);
  }

  SuroyBakunawaRuntimeState surviveRound(
    SuroyBakunawaRuntimeState state,
  ) {
    if (state.pendingBakunawaTurn) return state;
    final outcome = service.apply(
      state: state.battle,
      action: SuroyBakunawaActionKind.surviveRound,
    );
    var objective = state.objective;
    if (outcome.state.phase ==
        SuroyBakunawaBattlePhase.finalInvocation) {
      objective = 'Reach the final invocation hex.';
    }

    return state.copyWith(
      battle: outcome.state,
      units: state.units,
      objective: objective,
      panelEvent: outcome.panelEvent,
    );
  }

  SuroyBakunawaRuntimeState applyPressure(
    SuroyBakunawaRuntimeState state,
  ) {
    final outcome = service.apply(
      state: state.battle,
      action: SuroyBakunawaActionKind.applyKaptanPressure,
    );
    return state.copyWith(
      battle: outcome.state,
      objective: outcome.state.phase == SuroyBakunawaBattlePhase.failure
          ? 'KAPTAN was overwhelmed.'
          : state.objective,
      panelEvent: outcome.panelEvent,
    );
  }

  bool _adjacent(int a, int b) {
    if (a == b) return true;
    return SuroyCourt3x10Foundation.adjacentHexes(a).contains(b);
  }
}
