import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/suroy_campaign_state.dart';
import '../domain/suroy_chapter16_story_opening.dart';
import '../domain/suroy_exploration_state.dart';
import '../pve/data/suroy_player_party_repository.dart';
import '../pve/data/suroy_player_party_snapshot.dart';
import '../tray/data/suroy_tray_repository.dart';
import 'suroy_book1_endgame_encounter_repository.dart';
import 'suroy_book1_kaptan_climax_handoff_service.dart';
import 'suroy_book1_tribute_commit_service.dart';
import 'suroy_exploration_codec.dart';
import 'suroy_kaptan_coin_tutorial_service.dart';
import 'suroy_persistence_codec.dart';
import 'suroy_persistence_repository.dart';

/// Explicit New Story archives all replaced Story owners. An undo journal
/// recovers interrupted starts before normal Continue reads any owner.
class SuroyChapter16StoryStartService {
  const SuroyChapter16StoryStartService();
  static const archivePrefix = 'pisonet.suroy.story_archive.v1.';
  static const latestArchiveKey = 'pisonet.suroy.story_archive.latest.v1';
  static const journalKey = 'pisonet.suroy.story_start.journal.v1';
  static bool _busy = false;

  static bool ownsKey(String key) => <String>{
    SuroyPersistenceKeys.campaign, SuroyPersistenceKeys.endgameCheckpoint,
    SuroyBook1ExplorationState.persistenceNamespace, SuroyTrayRepository.storageKey,
    SuroyBook1KaptanClimaxHandoffService.storageKey,
    SuroyBook1TributeCommitService.journalKey,
    SuroyBook1TributeCommitService.receiptKey,
    SuroyKaptanCoinTutorialService.journalKey,
  }.contains(key) || key.startsWith(SuroyPlayerPartyRepository.storagePrefix) ||
      key.startsWith('${SuroyBook1EndgameEncounterRepository.persistenceNamespace}.');

  Map<String, String> _snapshot(SharedPreferences prefs) => <String, String>{
    for (final key in prefs.getKeys().where(ownsKey))
      key: prefs.getString(key)!,
  };

  Map<String, String> _decode(Object? raw) {
    if (raw is! Map || raw.keys.any((k) => k is! String || !ownsKey(k)) ||
        raw.values.any((v) => v is! String)) {
      throw StateError('Story recovery data is invalid.');
    }
    return raw.cast<String, String>();
  }

  Future<void> _put(SharedPreferences prefs, String key, String value) async {
    if (!await prefs.setString(key, value)) {
      throw StateError('Story progress could not be saved.');
    }
  }

  Future<void> _remove(SharedPreferences prefs, String key) async {
    if (!await prefs.remove(key) && prefs.containsKey(key)) {
      throw StateError('Story progress could not be updated.');
    }
  }

  Future<void> _replace(SharedPreferences prefs, Map<String, String> values) async {
    // Campaign is the last authoritative write, after its runtime owners.
    for (final key in prefs.getKeys().where(ownsKey).toList()) {
      if (!values.containsKey(key)) await _remove(prefs, key);
    }
    for (final entry in values.entries) {
      if (entry.key != SuroyPersistenceKeys.campaign) {
        await _put(prefs, entry.key, entry.value);
      }
    }
    final campaign = values[SuroyPersistenceKeys.campaign];
    if (campaign != null) await _put(prefs, SuroyPersistenceKeys.campaign, campaign);
  }

  bool _same(Map<String, String> a, Map<String, String> b) =>
      a.length == b.length && a.entries.every((entry) => b[entry.key] == entry.value);

  Future<void> recover() async {
    if (_busy) throw StateError('Story progress is being updated.');
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(journalKey);
    if (raw == null) return;
    final decoded = jsonDecode(raw);
    if (decoded is! Map || decoded['version'] != 1) {
      throw StateError('Story recovery data is invalid.');
    }
    final before = _decode(decoded['before']);
    final after = _decode(decoded['after']);
    if (!_same(_snapshot(prefs), after)) await _replace(prefs, before);
    await _remove(prefs, journalKey);
  }

  Future<bool> get hasArchive async {
    final prefs = await SharedPreferences.getInstance();
    final key = prefs.getString(latestArchiveKey);
    return key != null && key.startsWith(archivePrefix) && prefs.containsKey(key);
  }

  Future<void> _swap(Map<String, String> after, {bool archiveCurrent = true}) async {
    if (_busy) throw StateError('Story progress is being updated.');
    _busy = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final before = _snapshot(prefs);
      if (archiveCurrent && before.isNotEmpty) {
        final stamp = DateTime.now().microsecondsSinceEpoch;
        var archive = '$archivePrefix$stamp';
        var suffix = 0;
        while (prefs.containsKey(archive)) {
          suffix++;
          archive = '$archivePrefix${stamp}_$suffix';
        }
        await _put(prefs, archive, jsonEncode(before));
        await _put(prefs, latestArchiveKey, archive);
      }
      await _put(prefs, journalKey,
          jsonEncode(<String, Object>{'version': 1, 'before': before, 'after': after}));
      await _replace(prefs, after);
      await _remove(prefs, journalKey);
    } finally { _busy = false; }
  }

  Future<SuroyCampaignState> start() async {
    await recover();
    await const SuroyBook1TributeCommitService().recover();
    await const SuroyKaptanCoinTutorialService().recover();
    const opening = SuroyChapter16StoryOpening();
    final campaign = opening.campaign('${DateTime.now().microsecondsSinceEpoch}');
    final tray = opening.tray;
    await _swap(<String, String>{
      SuroyPersistenceKeys.campaign:
          const SuroyPersistenceCodec().encodeCampaign(campaign),
      SuroyTrayRepository.storageKey: jsonEncode(tray.toJson()),
      const SuroyPlayerPartyRepository().storageKeyForMap('siquijor'):
          jsonEncode(SuroyPlayerPartySnapshot(mapId: 'siquijor',
            traySignature: tray.signature, party: opening.party).toJson()),
      SuroyBook1ExplorationState.persistenceNamespace:
          const SuroyExplorationCodec().encode(opening.exploration),
    });
    return campaign;
  }

  /// Reuses the undo journal without replacing the New Story archive.
  Future<void> restoreEncounter(Map<String, String> snapshot) async {
    await recover();
    await _swap(_decode(snapshot), archiveCurrent: false);
  }

  Future<void> restorePrevious() async {
    await recover();
    final prefs = await SharedPreferences.getInstance();
    final key = prefs.getString(latestArchiveKey);
    if (key == null || !key.startsWith(archivePrefix)) {
      throw StateError('No previous Story save is available.');
    }
    final raw = prefs.getString(key);
    if (raw == null) throw StateError('The previous Story save is unavailable.');
    await _swap(_decode(jsonDecode(raw)));
  }
}
