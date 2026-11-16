import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/suroy_book1_endgame_phase.dart';
import '../domain/suroy_book1_tribute_commit.dart';
import '../domain/suroy_campaign_state.dart';
import '../domain/suroy_endgame_prototype.dart';
import '../domain/suroy_kaptan_coin_tutorial_progress.dart';
import '../pve/data/suroy_player_party_repository.dart';
import '../pve/data/suroy_player_party_snapshot.dart';
import '../pve/domain/suroy_player_being.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import '../tray/data/suroy_tray_repository.dart';
import '../tray/domain/suroy_tray_snapshot.dart';
import 'suroy_book1_endgame_encounter_repository.dart';
import 'suroy_book1_endgame_runtime_state_codec.dart';
import 'suroy_persistence_codec.dart';
import 'suroy_persistence_repository.dart';

/// One durable boundary for the live Kaptan Tribute. The undo journal is
/// recovered before Continue Story reads any of the five affected owners.
class SuroyBook1TributeCommitService {
  const SuroyBook1TributeCommitService();

  static const journalKey = 'pisonet.suroy.ch19.tribute_commit.journal.v1';
  static const receiptKey = 'pisonet.suroy.ch19.tribute_receipt.v1';
  static const sourcePhase =
      SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal;
  static const destinationPhase =
      SuroyBook1TributeCommitFactory.phase;

  List<String> get _keys => <String>[
        SuroyPersistenceKeys.campaign,
        SuroyTrayRepository.storageKey,
        const SuroyPlayerPartyRepository().storageKeyForMap('siquijor'),
        SuroyBook1EndgameEncounterRepository.storageKeyForPhase(
          destinationPhase.name,
        ),
        receiptKey,
      ];

  Future<void> recover() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(journalKey);
    if (raw == null) return;
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic> || decoded['version'] != 1 ||
        decoded['before'] is! Map<String, dynamic>) {
      throw StateError('The Tribute save journal is invalid.');
    }
    final before = decoded['before'] as Map<String, dynamic>;
    if (before.length != _keys.length || _keys.any((key) =>
        !before.containsKey(key) ||
        (before[key] != null && before[key] is! String))) {
      throw StateError('The Tribute save journal is incomplete.');
    }
    for (final key in _keys) {
      final previous = before[key] as String?;
      final saved = previous == null
          ? await prefs.remove(key)
          : await prefs.setString(key, previous);
      if (!saved && prefs.getString(key) != previous) {
        throw StateError('The earlier Tribute owner could not be restored.');
      }
    }
    if (!await prefs.remove(journalKey)) {
      throw StateError('The Tribute save journal could not be cleared.');
    }
  }

  Future<bool> hasValidReceipt({
    required SuroyCampaignState campaign,
    required SuroyTraySnapshot tray,
  }) async {
    if (const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) !=
            destinationPhase ||
        !campaign.storyFlags.contains(
          SuroyBook1TributeCommitFactory.completionFlag,
        ) ||
        !campaign.consumedCoinIds.contains(
          SuroyEndgamePrototypeIds.goldCoinItemId,
        ) ||
        tray.quantityFor(SuroyKaptanCoinTutorialProgress.coinKey) != 0) {
      return false;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(receiptKey);
      if (raw == null) return false;
      final data = jsonDecode(raw);
      if (data is! Map || data['version'] != 1 ||
          data['traySignature'] != tray.signature ||
          data['participantIds'] is! List ||
          data['originalParty'] == null) return false;
      final original = SuroyPlayerPartySnapshot.fromJson(
        data['originalParty'],
      );
      if (original == null || original.mapId != 'siquijor' ||
          original.traySignature != data['sourceTraySignature']) return false;
      final ids = data['participantIds'] as List;
      return ids.length == 3 && ids.toSet().length == 3 &&
          ids.every((id) => id is String &&
              original.party.beings[id]?.isActive == true) &&
          ids.map((id) => original.party.beings[id]?.kind).toSet()
              .containsAll(const <SuroyPlayerBeingKind>{
                SuroyPlayerBeingKind.aswang,
                SuroyPlayerBeingKind.tikbalang,
                SuroyPlayerBeingKind.duwende,
              });
    } on Object {
      return false;
    }
  }

  Future<SuroyBook1TributeCommit> commit({
    required SuroyCampaignState campaign,
    required SuroyTraySnapshot tray,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState runtime,
  }) async {
    final next = const SuroyBook1TributeCommitFactory().commit(
      campaign: campaign, tray: tray, party: party, runtime: runtime,
    );
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(journalKey)) {
      throw StateError('Recover the previous Tribute save first.');
    }
    final before = <String, String?>{
      for (final key in _keys) key: prefs.getString(key),
    };
    if (before[SuroyPersistenceKeys.campaign] == null ||
        before[SuroyTrayRepository.storageKey] == null ||
        before[const SuroyPlayerPartyRepository()
            .storageKeyForMap('siquijor')] == null ||
        prefs.getString(SuroyBook1EndgameEncounterRepository
            .storageKeyForPhase(sourcePhase.name)) == null ||
        before[receiptKey] != null) {
      throw StateError('The armed Tribute owners are not authoritative.');
    }
    final authoritative =
        (await const SuroyPersistenceRepository().loadCampaign()).value;
    if (authoritative == null ||
        const SuroyBook1EndgamePhaseCatalog()
            .phaseForCampaign(authoritative) != sourcePhase ||
        authoritative.activeCheckpointId != campaign.activeCheckpointId ||
        SuroyKaptanCoinTutorialProgress.read(authoritative)?.armed != true ||
        (await const SuroyTrayRepository().load()).signature != tray.signature ||
        (await const SuroyPlayerPartyRepository()
                .loadForMap('siquijor'))?.traySignature != tray.signature ||
        (await const SuroyBook1EndgameEncounterRepository()
                .loadForPhase(sourcePhase.name))?.traySignature != tray.signature) {
      throw StateError('The armed Tribute state changed before commit.');
    }
    final destinationParty = SuroyPlayerPartySnapshot(
      mapId: 'siquijor', traySignature: next.tray.signature, party: next.party,
    );
    final originalParty = SuroyPlayerPartySnapshot(
      mapId: 'siquijor', traySignature: tray.signature, party: party,
    );
    final destinationRuntime = SuroyBook1EndgameRuntimeStateCodec.capture(
      canonicalPhaseId: next.runtime.canonicalPhaseId,
      mapId: next.runtime.mapId,
      traySignature: next.runtime.traySignature,
      objective: next.runtime.objective,
      pressure: next.runtime.pressure,
      pveRuntime: next.runtime.pveRuntime,
      combatTurn: next.runtime.combatTurn,
      pveStatus: next.runtime.pveStatus,
      book1BossSkill: next.runtime.book1BossSkill,
      aswangSkill: next.runtime.aswangSkill,
      tikbalangSkill: next.runtime.tikbalangSkill,
      kapreSkill: next.runtime.kapreSkill,
      playerManananggalSkill: next.runtime.playerManananggalSkill,
      sirenaSkill: next.runtime.sirenaSkill,
      duwendeSkill: next.runtime.duwendeSkill,
      endgameActionsRemaining: next.runtime.endgameActionsRemaining,
      consumedOneShotIds: next.runtime.consumedOneShotIds,
    );
    final writes = <String, String>{
      const SuroyPlayerPartyRepository().storageKeyForMap('siquijor'):
          jsonEncode(destinationParty.toJson()),
      SuroyBook1EndgameEncounterRepository.storageKeyForPhase(
        destinationPhase.name,
      ): jsonEncode(destinationRuntime.toJson()),
      SuroyTrayRepository.storageKey: jsonEncode(next.tray.toJson()),
      receiptKey: jsonEncode(<String, Object>{
        'version': 1,
        'sourceTraySignature': tray.signature,
        'traySignature': next.tray.signature,
        'participantIds': next.participantIds,
        'originalParty': originalParty.toJson(),
      }),
      SuroyPersistenceKeys.campaign:
          const SuroyPersistenceCodec().encodeCampaign(next.campaign),
    };
    if (!await prefs.setString(journalKey,
        jsonEncode(<String, Object>{'version': 1, 'before': before}))) {
      throw StateError('The Tribute undo journal could not be prepared.');
    }
    try {
      for (final entry in writes.entries) {
        if (!await prefs.setString(entry.key, entry.value)) {
          throw StateError('The Tribute owner could not be saved.');
        }
      }
      if (!await prefs.remove(journalKey)) {
        throw StateError('The Tribute undo journal could not be completed.');
      }
      return next;
    } on Object {
      await recover();
      rethrow;
    }
  }
}
