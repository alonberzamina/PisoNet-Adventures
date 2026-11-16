import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/suroy_book1_endgame_phase.dart';
import '../domain/suroy_campaign_state.dart';
import '../domain/suroy_story_defeat.dart';
import '../tray/data/suroy_tray_repository.dart';
import '../tray/domain/suroy_tray_snapshot.dart';
import '../pve/data/suroy_player_party_repository.dart';
import '../pve/data/suroy_player_party_snapshot.dart';
import 'suroy_book1_endgame_encounter_repository.dart';
import 'suroy_book1_endgame_encounter_snapshot.dart';
import 'suroy_book1_endgame_runtime_state_codec.dart';
import 'suroy_chapter16_story_start_service.dart';
import 'suroy_persistence_codec.dart';
import 'suroy_persistence_repository.dart';

/// One immutable, durable checkpoint per encounter and playthrough. Captures
/// persisted owners before combat writes, never a mixture of in-memory owners.
class SuroyStoryRetryService {
  const SuroyStoryRetryService();
  static const namespace = 'pisonet.suroy.story_retry.v1.';

  String storageKey(SuroyCampaignState campaign, String traySignature) {
    final runs = campaign.storyFlags.where((f) => f.startsWith('book1.playthrough.')).toList()..sort();
    final run = runs.isEmpty ? 'legacy' : runs.join('|');
    return '$namespace${Uri.encodeComponent(run)}.'
        '${campaign.activeCheckpointId}.${Uri.encodeComponent(traySignature)}';
  }

  Map<String, String>? _validated(Object? raw, SuroyCampaignState campaign,
      String traySignature) {
    if (raw is! Map || raw.keys.any((k) => k is! String ||
        !SuroyChapter16StoryStartService.ownsKey(k)) ||
        raw.values.any((v) => v is! String)) return null;
    final values = raw.cast<String, String>();
    final encoded = values[SuroyPersistenceKeys.campaign];
    if (encoded == null) return null;
    final saved = const SuroyPersistenceCodec().decodeCampaign(encoded);
    if (storageKey(saved, traySignature) != storageKey(campaign, traySignature)) return null;
    final trayRaw = values[SuroyTrayRepository.storageKey];
    if (trayRaw == null || SuroyTraySnapshot.fromJson(jsonDecode(trayRaw)).signature != traySignature) return null;
    final phase = const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(saved);
    if (phase == null || !SuroyStoryDefeat.combatPhases.contains(phase)) return null;
    final mapId = const SuroyBook1EndgamePhaseCatalog().definitionFor(phase).mapId;
    final partyRaw = values[const SuroyPlayerPartyRepository().storageKeyForMap(mapId)];
    if (partyRaw == null) return null;
    final party = SuroyPlayerPartySnapshot.fromJson(jsonDecode(partyRaw));
    if (party == null || party.mapId != mapId || party.traySignature != traySignature ||
        !const SuroyStoryDefeat().hasLivingTrio(party.party) ||
        !values.containsKey(SuroyBook1EndgameEncounterRepository.storageKeyForPhase(phase.name))) return null;
    final encounter = SuroyBook1EndgameEncounterSnapshot.fromJson(jsonDecode(
        values[SuroyBook1EndgameEncounterRepository.storageKeyForPhase(phase.name)]!));
    if (encounter == null || encounter.canonicalPhaseId != phase.name ||
        encounter.mapId != mapId || encounter.traySignature != traySignature ||
        SuroyBook1EndgameRuntimeStateCodec.restore(encounter) == null) return null;
    return values;
  }

  Future<bool> ensureCheckpoint(SuroyCampaignState campaign, String traySignature) async {
    final phase = const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign);
    if (!SuroyStoryDefeat.combatPhases.contains(phase)) return true;
    final prefs = await SharedPreferences.getInstance();
    final key = storageKey(campaign, traySignature);
    final existing = prefs.getString(key);
    if (existing != null) {
      if (_validated(jsonDecode(existing), campaign, traySignature) == null) {
        throw StateError('The encounter retry checkpoint is invalid.');
      }
      return true;
    }
    if (prefs.containsKey(SuroyChapter16StoryStartService.journalKey)) {
      throw StateError('Story recovery must finish before combat.');
    }
    final snapshot = <String, String>{
      for (final key in prefs.getKeys().where(SuroyChapter16StoryStartService.ownsKey))
        key: prefs.getString(key)!,
    };
    if (_validated(snapshot, campaign, traySignature) == null) return false;
    if (!await prefs.setString(key, jsonEncode(snapshot))) {
      throw StateError('The encounter retry checkpoint could not be saved.');
    }
    return true;
  }

  Future<void> retry(SuroyCampaignState campaign, String traySignature) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey(campaign, traySignature));
    final snapshot = raw == null ? null : _validated(jsonDecode(raw), campaign, traySignature);
    if (snapshot == null) {
      throw StateError('No healthy encounter checkpoint is available for this save.');
    }
    await const SuroyChapter16StoryStartService().restoreEncounter(snapshot);
  }
}
