import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/suroy_bakunawa_final_battle.dart';
import '../domain/suroy_bakunawa_final_battle_runtime.dart';
import '../domain/suroy_book1_endgame_phase.dart';
import '../domain/suroy_campaign_state.dart';
import '../pve/data/suroy_player_party_repository.dart';
import '../tray/data/suroy_tray_repository.dart';
import '../tray/domain/suroy_tray_snapshot.dart';
import 'suroy_book1_endgame_runtime_state_repository.dart';
import 'suroy_book1_tribute_commit_service.dart';
import 'suroy_persistence_repository.dart';

/// Durable opening of the established final-battle runtime on the live Court.
/// A single preferences value is the only new owner; a failed write leaves
/// Chapter 19's committed Tribute and its original receipt untouched.
class SuroyBook1KaptanClimaxHandoffService {
  const SuroyBook1KaptanClimaxHandoffService();

  static const storageKey = 'pisonet.suroy.ch19.kaptan_climax_handoff.v1';
  static const phase = SuroyBook1EndgamePhase.ch19KaptanTributeCinematic;

  Future<SuroyBakunawaRuntimeState?> load({
    required SuroyCampaignState campaign,
    required SuroyTraySnapshot tray,
  }) async {
    if (!await const SuroyBook1TributeCommitService().hasValidReceipt(
      campaign: campaign, tray: tray,
    )) {
      throw StateError('The committed Tribute receipt is unavailable.');
    }
    final persistedCampaign =
        (await const SuroyPersistenceRepository().loadCampaign()).value;
    if (persistedCampaign?.activeCheckpointId != campaign.activeCheckpointId ||
        (await const SuroyTrayRepository().load()).signature != tray.signature) {
      throw StateError('The Chapter 19 checkpoint changed.');
    }
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null) return null;
    final data = jsonDecode(raw);
    if (data is! Map<String, dynamic> ||
        data['version'] != 1 ||
        data['checkpoint'] != campaign.activeCheckpointId ||
        data['traySignature'] != tray.signature) {
      throw StateError('The final-battle handoff is incompatible.');
    }
    return _decode(data);
  }

  Future<SuroyBakunawaRuntimeState> begin({
    required SuroyCampaignState campaign,
    required SuroyTraySnapshot tray,
  }) async {
    final previous = await load(campaign: campaign, tray: tray);
    if (previous != null) return previous;
    final authoritative =
        (await const SuroyPersistenceRepository().loadCampaign()).value;
    final party = await const SuroyPlayerPartyRepository()
        .loadForMap('siquijor');
    final runtime = await const SuroyBook1EndgameRuntimeStateRepository()
        .loadForPhase(phase.name);
    if (authoritative == null ||
        authoritative.activeCheckpointId != campaign.activeCheckpointId ||
        !await const SuroyBook1TributeCommitService().hasValidReceipt(
          campaign: authoritative, tray: tray,
        ) ||
        (await const SuroyTrayRepository().load()).signature != tray.signature ||
        party == null || party.traySignature != tray.signature ||
        party.party.activeBeings.isNotEmpty ||
        runtime?.canonicalPhaseId != phase.name ||
        runtime?.mapId != 'siquijor' ||
        runtime?.traySignature != tray.signature) {
      throw StateError('The committed Chapter 19 Court has changed.');
    }
    const battleRuntime = SuroyBakunawaFinalBattleRuntime();
    final next = battleRuntime.begin(battleRuntime.create());
    if (next.battle.phase != SuroyBakunawaBattlePhase.holyRainOneReady ||
        next.battle.activeWave != 1 || next.units.isEmpty) {
      throw StateError('The established final battle could not start.');
    }
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(_encode(next, campaign, tray));
    if (!await prefs.setString(storageKey, payload)) {
      throw StateError('The final-battle opening could not be saved.');
    }
    return next;
  }

  Future<SuroyBakunawaRuntimeState> act({
    required SuroyCampaignState campaign,
    required SuroyTraySnapshot tray,
    required SuroyBakunawaActionKind action,
    int? targetHex,
  }) async {
    final current = await load(campaign: campaign, tray: tray);
    if (current == null || current.battle.finished) {
      throw StateError('The final battle is not active.');
    }
    const runtime = SuroyBakunawaFinalBattleRuntime();
    final next = switch (action) {
      SuroyBakunawaActionKind.clearGabaAnchor when targetHex != null =>
        runtime.clearAnchor(current, targetHex),
      SuroyBakunawaActionKind.reachInvocationHex when targetHex != null =>
        runtime.moveKaptan(current, targetHex),
      SuroyBakunawaActionKind.castHolyRain =>
        runtime.castHolyRain(current),
      SuroyBakunawaActionKind.surviveRound =>
        _surviveWithPressure(runtime, current),
      SuroyBakunawaActionKind.fullWaterBlast =>
        runtime.fullWaterBlast(current),
      _ => current,
    };
    if (identical(next, current) ||
        jsonEncode(_encode(next, campaign, tray)) ==
            jsonEncode(_encode(current, campaign, tray))) {
      return current;
    }
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(storageKey,
        jsonEncode(_encode(next, campaign, tray)))) {
      throw StateError('The final-battle action could not be saved.');
    }
    return next;
  }

  Future<SuroyBakunawaRuntimeState> retry({
    required SuroyCampaignState campaign,
    required SuroyTraySnapshot tray,
  }) async {
    final previous = await load(campaign: campaign, tray: tray);
    if (previous?.battle.phase != SuroyBakunawaBattlePhase.failure) {
      throw StateError('Only a lost final battle can be retried.');
    }
    const runtime = SuroyBakunawaFinalBattleRuntime();
    final next = runtime.begin(runtime.create());
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(storageKey,
        jsonEncode(_encode(next, campaign, tray)))) {
      throw StateError('The final-battle retry could not be saved.');
    }
    return next;
  }

  Future<SuroyBakunawaRuntimeState> kidlatSuntok({
    required SuroyCampaignState campaign,
    required SuroyTraySnapshot tray,
    required String unitId,
    required Set<int> visibleHexes,
  }) async {
    final current = await load(campaign: campaign, tray: tray);
    if (current == null || current.battle.finished) {
      throw StateError('The final battle is not active.');
    }
    final next = const SuroyBakunawaFinalBattleRuntime().kidlatSuntok(
      current, unitId: unitId, visibleHexes: visibleHexes,
    );
    if (identical(next, current)) return current;
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(storageKey,
        jsonEncode(_encode(next, campaign, tray)))) {
      throw StateError('Kidlat Suntok could not be saved.');
    }
    return next;
  }

  SuroyBakunawaRuntimeState _surviveWithPressure(
      SuroyBakunawaFinalBattleRuntime runtime,
      SuroyBakunawaRuntimeState current) {
    final survived = runtime.surviveRound(current);
    if (identical(survived, current)) return current;
    return runtime.applyPressure(survived);
  }

  Map<String, Object?> _encode(SuroyBakunawaRuntimeState state,
      SuroyCampaignState campaign, SuroyTraySnapshot tray) =>
      <String, Object?>{
        'version': 1,
        'checkpoint': campaign.activeCheckpointId,
        'traySignature': tray.signature,
        'phase': state.battle.phase.name,
        'round': state.battle.round,
        'kaptanHex': state.kaptanHex,
        'activeWave': state.battle.activeWave,
        'kaptanGuard': state.battle.kaptanGuard,
        'gabaAnchorsCleared': state.battle.gabaAnchorsCleared,
        'exposedRoundsSurvived': state.battle.exposedRoundsSurvived,
        'onFinalInvocationHex': state.battle.onFinalInvocationHex,
        'holyRainCasts': state.battle.holyRainCasts,
        'failureReason': state.battle.failureReason,
        'clearedAnchorHexes': state.clearedAnchorHexes.toList()..sort(),
        'objective': state.objective,
        'units': <Map<String, Object>>[
          for (final unit in state.units)
            <String, Object>{
              'id': unit.id, 'beingId': unit.beingId, 'hex': unit.hex,
              'wave': unit.wave, 'aspect': unit.aspect.name,
            },
        ],
        'defeatedUnitIds': state.defeatedUnitIds.toList()..sort(),
        'lastKidlatRound': state.lastKidlatRound,
        'pendingBakunawaTurn': state.pendingBakunawaTurn,
        'bakunawaAttackPulse': state.bakunawaAttackPulse,
        'lastKaptanMoveRound': state.lastKaptanMoveRound,
        'kidlatStrikeCount': state.kidlatStrikeCount,
        'holyRainStrikeCount': state.holyRainStrikeCount,
      };

  SuroyBakunawaRuntimeState _decode(Map<String, dynamic> data) {
    final phaseName = data['phase'];
    final phase = SuroyBakunawaBattlePhase.values
        .where((value) => value.name == phaseName).toList();
    final cleared = data['clearedAnchorHexes'];
    final rawUnits = data['units'];
    final rawDefeated = data['defeatedUnitIds'] ?? const <String>[];
    final lastKidlat = data['lastKidlatRound'] ?? 0;
    final pendingBoss = data['pendingBakunawaTurn'] ?? false;
    final bossPulse = data['bakunawaAttackPulse'] ?? 0;
    final lastMove = data['lastKaptanMoveRound'] ?? 0;
    final kidlatStrikes = data['kidlatStrikeCount'] ?? 0;
    final round = data['round'];
    final hex = data['kaptanHex'];
    final wave = data['activeWave'];
    final guard = data['kaptanGuard'];
    final count = data['gabaAnchorsCleared'];
    final survived = data['exposedRoundsSurvived'];
    final rain = data['holyRainCasts'];
    final rainStrikes = data['holyRainStrikeCount'] ?? rain;
    final invocation = data['onFinalInvocationHex'];
    final objective = data['objective'];
    final failure = data['failureReason'];
    if (phase.length != 1 || phase.single == SuroyBakunawaBattlePhase.dormant ||
        round is! int || round < 1 || hex is! int || hex < 0 || hex >= 30 ||
        wave is! int || wave < 0 || wave > 3 ||
        guard is! int || guard < 0 || guard > 3 ||
        count is! int || count < 0 || count > 2 ||
        survived is! int || survived < 0 || survived > 2 ||
        rain is! int || rain < 0 || rain > 2 || invocation is! bool ||
        objective is! String || objective.isEmpty ||
        (failure != null && failure is! String) ||
        cleared is! List || rawUnits is! List ||
        rawDefeated is! List ||
        rawDefeated.any((id) => id is! String) ||
        lastKidlat is! int || lastKidlat < 0 || lastKidlat > round ||
        pendingBoss is! bool || bossPulse is! int ||
        bossPulse < 0 ||
        lastMove is! int || lastMove < 0 || lastMove > round ||
        kidlatStrikes is! int || kidlatStrikes < 0 ||
        rainStrikes is! int || rainStrikes < 0 ||
        bossPulse > rainStrikes ||
        (pendingBoss && (rain < 1 || bossPulse != rainStrikes - 1)) ||
        cleared.any((value) => value is! int ||
            !SuroyBakunawaFinalBattleRuntime.anchorHexes.contains(value)) ||
        cleared.toSet().length != cleared.length || cleared.length != count) {
      throw StateError('The saved final-battle runtime is invalid.');
    }
    final units = <SuroyBakunawaRuntimeUnit>[];
    for (final raw in rawUnits) {
      if (raw is! Map || raw['id'] is! String ||
          raw['beingId'] is! String || raw['hex'] is! int ||
          (raw['hex'] as int) < 0 || (raw['hex'] as int) >= 30 ||
          raw['wave'] is! int || (raw['wave'] as int) < 1 ||
          (raw['wave'] as int) > 3) {
        throw StateError('The saved GABA wave is invalid.');
      }
      final aspect = SuroyGabaAspect.values
          .where((value) => value.name == raw['aspect']).toList();
      if (aspect.length != 1) {
        throw StateError('The saved GABA aspect is invalid.');
      }
      units.add(SuroyBakunawaRuntimeUnit(
        id: raw['id'] as String,
        beingId: raw['beingId'] as String,
        hex: raw['hex'] as int,
        wave: raw['wave'] as int,
        aspect: aspect.single,
      ));
    }
    if (units.map((unit) => unit.id).toSet().length != units.length ||
        rawDefeated.toSet().length != rawDefeated.length ||
        !units.map((unit) => unit.id).toSet().containsAll(rawDefeated) ||
        (phase.single == SuroyBakunawaBattlePhase.holyRainOneReady &&
            (wave < 1 || units.isEmpty)) ||
        (phase.single == SuroyBakunawaBattlePhase.victory && rain != 2) ||
        (phase.single == SuroyBakunawaBattlePhase.failure && guard != 0 &&
            failure == null)) {
      throw StateError('The saved final-battle state is inconsistent.');
    }
    // An R1 save can contain temporary wave Beings near Kaptan. Restore the
    // original Alitaptap army instead, keeping the battle's round and guard.
    const legacyHexes = <String, int>{
      'wave1_duwende_0': 2, 'wave1_duwende_1': 5,
      'wave2_aswang_0': 2, 'wave2_tiyanak_0': 5,
      'wave3_tikbalang_0': 2,
    };
    final legacyWave = units.isNotEmpty && units.every((unit) =>
        legacyHexes[unit.id] == unit.hex);
    final courtUnits = legacyWave
        ? SuroyBakunawaFinalBattleRuntime.revealedArmy : units;
    final courtDefeated = legacyWave
        ? const <String>{} : Set<String>.unmodifiable(rawDefeated.cast<String>());
    return SuroyBakunawaRuntimeState(
      battle: SuroyBakunawaBattleState(
        phase: phase.single, round: round, kaptanGuard: guard,
        gabaAnchorsCleared: count, exposedRoundsSurvived: survived,
        onFinalInvocationHex: invocation, holyRainCasts: rain,
        activeWave: wave, failureReason: failure as String?,
      ),
      kaptanHex: hex,
      anchorHexes: SuroyBakunawaFinalBattleRuntime.anchorHexes,
      clearedAnchorHexes: Set<int>.unmodifiable(cleared.cast<int>()),
      units: List<SuroyBakunawaRuntimeUnit>.unmodifiable(courtUnits),
      defeatedUnitIds: courtDefeated,
      lastKidlatRound: lastKidlat,
      pendingBakunawaTurn: pendingBoss,
      bakunawaAttackPulse: bossPulse,
      lastKaptanMoveRound: lastMove,
      kidlatStrikeCount: kidlatStrikes,
      holyRainStrikeCount: rainStrikes,
      objective: objective,
    );
  }
}
