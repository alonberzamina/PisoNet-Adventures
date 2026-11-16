import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/suroy_book1_endgame_phase.dart';
import '../domain/suroy_balete_coin_discovery_progress.dart';
import '../domain/suroy_book1_balete_coin_discovery.dart';
import '../domain/suroy_campaign_state.dart';
import '../domain/suroy_kaptan_coin_tutorial_progress.dart';
import '../domain/suroy_revealed_court_refusal_progress.dart';
import '../pve/data/suroy_player_party_repository.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import '../tray/data/suroy_tray_repository.dart';
import '../tray/domain/suroy_tray_snapshot.dart';
import 'suroy_book1_endgame_encounter_repository.dart';
import 'suroy_book1_endgame_runtime_state_codec.dart';
import 'suroy_book1_endgame_runtime_state_repository.dart';
import 'suroy_persistence_repository.dart';

/// An undo journal covers the four independently stored owners. Startup runs
/// recovery before reading any owner, including after process interruption.
class SuroyKaptanCoinTutorialService {
  const SuroyKaptanCoinTutorialService();

  static const journalKey = 'pisonet.suroy.ch18.kaptan_coin_grant.journal.v1';
  static const phase = SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal;

  Future<void> recover() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(journalKey);
    if (raw == null) return;
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic> || decoded['version'] != 1 ||
        decoded['before'] is! Map<String, dynamic>) {
      throw StateError('The Kaptan Coin grant journal cannot be recovered.');
    }
    final before = decoded['before'] as Map<String, dynamic>;
    final keys = _keys;
    if (before.length != keys.length ||
        keys.any((key) => !before.containsKey(key) ||
            (before[key] != null && before[key] is! String))) {
      throw StateError('The Kaptan Coin grant journal is incomplete.');
    }
    for (final key in keys) {
      final previous = before[key] as String?;
      final ok = previous == null
          ? await prefs.remove(key)
          : await prefs.setString(key, previous);
      if (!ok && prefs.getString(key) != previous) {
        throw StateError('Could not restore the previous $key.');
      }
    }
    if (!await prefs.remove(journalKey)) {
      throw StateError('Could not clear the Kaptan Coin grant journal.');
    }
  }

  List<String> get _keys => <String>[
        SuroyPersistenceKeys.campaign,
        SuroyTrayRepository.storageKey,
        const SuroyPlayerPartyRepository().storageKeyForMap('siquijor'),
        SuroyBook1EndgameEncounterRepository.storageKeyForPhase(phase.name),
      ];

  Future<SuroyTraySnapshot> grant({
    required SuroyCampaignState campaign,
    required SuroyTraySnapshot tray,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState runtime,
  }) async {
    final progress = SuroyKaptanCoinTutorialProgress.read(campaign);
    if (progress != null) {
      if (tray.quantityFor(SuroyKaptanCoinTutorialProgress.coinKey) != 1 ||
          runtime.traySignature != tray.signature) {
        throw StateError('The saved Coin grant is inconsistent.');
      }
      return tray;
    }
    if (const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) !=
            phase || campaign.activeCheckpointId == null ||
        runtime.canonicalPhaseId != phase.name || runtime.mapId != 'siquijor' ||
        runtime.traySignature != tray.signature ||
        !runtime.consumedOneShotIds.contains(
          SuroyBook1BaleteCoinDiscoveryFactory.oneShotId,
        ) ||
        tray.quantityFor(SuroyKaptanCoinTutorialProgress.coinKey) != 0) {
      throw StateError('The revealed Court is not ready for the Coin grant.');
    }
    final next = tray.withQuantity(SuroyKaptanCoinTutorialProgress.coinKey, 1);
    if (!next.isWithinCapacity) throw StateError('The battle tray is invalid.');
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(journalKey)) {
      throw StateError('Recover the previous Coin grant first.');
    }
    final before = <String, String?>{
      for (final key in _keys) key: prefs.getString(key),
    };
    if (before.values.any((raw) => raw == null)) {
      throw StateError('The reached Court owners must be saved before granting.');
    }
    final authoritative =
        (await const SuroyPersistenceRepository().loadCampaign()).value;
    if (authoritative == null ||
        authoritative.activeCheckpointId != campaign.activeCheckpointId ||
        !(SuroyBaleteCoinDiscoveryProgress.read(authoritative).complete ||
            SuroyRevealedCourtRefusalProgress.read(authoritative).complete ||
            SuroyRevealedCourtRefusalProgress.hasLegacyCompletion(authoritative)) ||
        SuroyKaptanCoinTutorialProgress.read(authoritative) != null) {
      throw StateError('The reached campaign is no longer authoritative.');
    }
    if (!await prefs.setString(journalKey,
        jsonEncode(<String, Object>{'version': 1, 'before': before}))) {
      throw StateError('Could not prepare the Coin grant.');
    }
    try {
      if (!await const SuroyPlayerPartyRepository().saveForMap(
        mapId: 'siquijor', traySignature: next.signature, party: party,
      )) throw StateError('Could not save the party.');
      if (!await const SuroyBook1EndgameRuntimeStateRepository().saveRuntime(
        canonicalPhaseId: runtime.canonicalPhaseId,
        mapId: runtime.mapId,
        traySignature: next.signature,
        objective: runtime.objective,
        pressure: runtime.pressure,
        pveRuntime: runtime.pveRuntime,
        combatTurn: runtime.combatTurn,
        pveStatus: runtime.pveStatus,
        book1BossSkill: runtime.book1BossSkill,
        aswangSkill: runtime.aswangSkill,
        tikbalangSkill: runtime.tikbalangSkill,
        kapreSkill: runtime.kapreSkill,
        playerManananggalSkill: runtime.playerManananggalSkill,
        sirenaSkill: runtime.sirenaSkill,
        duwendeSkill: runtime.duwendeSkill,
        endgameActionsRemaining: runtime.endgameActionsRemaining,
        consumedOneShotIds: runtime.consumedOneShotIds,
      )) throw StateError('Could not save the Court runtime.');
      final saved = await const SuroyTrayRepository().saveAtCheckpoint(
        snapshot: next, campaign: campaign,
      );
      if (!saved.saved) throw StateError('Could not save the battle tray.');
      await const SuroyPersistenceRepository().saveCampaign(
        const SuroyKaptanCoinTutorialProgress(0).stamp(campaign),
      );
      if (!await prefs.remove(journalKey)) {
        throw StateError('Could not finalize the Coin grant.');
      }
      return next;
    } on Object {
      await recover();
      rethrow;
    }
  }

  Future<SuroyCampaignState> advance({
    required SuroyCampaignState campaign,
    required SuroyTraySnapshot tray,
  }) async {
    final progress = SuroyKaptanCoinTutorialProgress.read(campaign);
    if (progress == null || progress.armed ||
        tray.quantityFor(SuroyKaptanCoinTutorialProgress.coinKey) != 1 ||
        const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) != phase) {
      throw StateError('The guided Coin choice is unavailable.');
    }
    final authoritative =
        (await const SuroyPersistenceRepository().loadCampaign()).value;
    if (authoritative == null ||
        SuroyKaptanCoinTutorialProgress.read(authoritative)?.step != progress.step) {
      throw StateError('The guided Coin choice has already changed.');
    }
    final next = progress.advance().stamp(campaign);
    await const SuroyPersistenceRepository().saveCampaign(next);
    return next;
  }
}
