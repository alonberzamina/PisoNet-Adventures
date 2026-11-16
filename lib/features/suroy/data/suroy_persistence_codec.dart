import 'dart:convert';

import '../../../core/enums/affinity_type.dart';
import '../domain/suroy_campaign_state.dart';
import '../domain/suroy_encounter_state.dart';
import '../domain/suroy_endgame_prototype.dart';
import '../domain/suroy_manifestation.dart';

class SuroyPersistenceFormatException implements Exception {
  const SuroyPersistenceFormatException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'SuroyPersistenceFormatException($code): $message';
}

/// Versioned JSON codec for persistent Suroy Story Mode state.
///
/// Mid-transition Tribute/legendary/climax sessions are intentionally not
/// serialized. An interrupted endgame restores its authoritative checkpoint.
class SuroyPersistenceCodec {
  const SuroyPersistenceCodec();

  static const int checkpointSchemaVersion = 1;

  String encodeCampaign(SuroyCampaignState state) => jsonEncode(<String, Object?>{
        'schemaVersion': SuroyCampaignState.schemaVersion,
        'campaign': _campaignToJson(state),
      });

  SuroyCampaignState decodeCampaign(String encoded) {
    final root = _decodeObject(encoded, 'campaign_invalid_json');
    _requireVersion(
      root['schemaVersion'],
      SuroyCampaignState.schemaVersion,
      'campaign_unsupported_version',
    );
    return _campaignFromJson(_object(root['campaign'], 'campaign_missing'));
  }

  String encodeCheckpoint(SuroyEndgameCheckpoint checkpoint) => jsonEncode(
        <String, Object?>{
          'schemaVersion': checkpointSchemaVersion,
          'checkpoint': <String, Object?>{
            'id': checkpoint.id,
            'campaign': _campaignToJson(checkpoint.campaign),
            'encounter': _encounterToJson(checkpoint.encounter),
          },
        },
      );

  SuroyEndgameCheckpoint decodeCheckpoint(String encoded) {
    final root = _decodeObject(encoded, 'checkpoint_invalid_json');
    _requireVersion(
      root['schemaVersion'],
      checkpointSchemaVersion,
      'checkpoint_unsupported_version',
    );
    final body = _object(root['checkpoint'], 'checkpoint_missing');
    return SuroyEndgameCheckpoint(
      id: _string(body['id'], 'checkpoint_id_missing'),
      campaign: _campaignFromJson(
        _object(body['campaign'], 'checkpoint_campaign_missing'),
      ),
      encounter: _encounterFromJson(
        _object(body['encounter'], 'checkpoint_encounter_missing'),
      ),
    );
  }

  static Map<String, Object?> _campaignToJson(SuroyCampaignState state) =>
      <String, Object?>{
        'campaignId': state.campaignId,
        'currentChapterId': state.currentChapterId,
        'currentStoryNodeId': state.currentStoryNodeId,
        'completedStoryNodeIds': _sorted(state.completedStoryNodeIds),
        'storyFlags': _sorted(state.storyFlags),
        'unlockedCourtIds': _sorted(state.unlockedCourtIds),
        'inventoryItemIds': _sorted(state.inventoryItemIds),
        'consumedCoinIds': _sorted(state.consumedCoinIds),
        'freeSuroyUnlocked': state.freeSuroyUnlocked,
        'campaignCompleted': state.campaignCompleted,
        'epilogueReady': state.epilogueReady,
        'activeCheckpointId': state.activeCheckpointId,
        'endgameResult': state.endgameResult,
      };

  static SuroyCampaignState _campaignFromJson(Map<String, Object?> json) =>
      SuroyCampaignState(
        campaignId: _string(json['campaignId'], 'campaign_id_missing'),
        currentChapterId:
            _string(json['currentChapterId'], 'current_chapter_missing'),
        currentStoryNodeId:
            _string(json['currentStoryNodeId'], 'current_story_node_missing'),
        completedStoryNodeIds: _stringSet(json['completedStoryNodeIds']),
        storyFlags: _stringSet(json['storyFlags']),
        unlockedCourtIds: _stringSet(json['unlockedCourtIds']),
        inventoryItemIds: _stringSet(json['inventoryItemIds']),
        consumedCoinIds: _stringSet(json['consumedCoinIds']),
        freeSuroyUnlocked: _bool(json['freeSuroyUnlocked'], false),
        campaignCompleted: _bool(json['campaignCompleted'], false),
        epilogueReady: _bool(json['epilogueReady'], false),
        activeCheckpointId: _nullableString(json['activeCheckpointId']),
        endgameResult: _nullableString(json['endgameResult']),
      );

  static Map<String, Object?> _encounterToJson(SuroyEncounterState state) =>
      <String, Object?>{
        'encounterId': state.encounterId,
        'courtId': state.courtId,
        'locationId': state.locationId,
        'phase': state.phase.name,
        'manifestations': state.manifestations.map(_manifestationToJson).toList(),
        'activeLocationAffinities':
            state.activeLocationAffinities.map((value) => value.name).toList()..sort(),
        'localStoryFlags': _sorted(state.localStoryFlags),
        'availableItemIds': _sorted(state.availableItemIds),
        'karma': state.karma,
        'gaba': state.gaba,
        'completed': state.completed,
        'result': state.result,
      };

  static SuroyEncounterState _encounterFromJson(Map<String, Object?> json) {
    final manifestationsRaw = json['manifestations'];
    if (manifestationsRaw is! List) {
      throw const SuroyPersistenceFormatException(
        'manifestations_invalid',
        'Checkpoint manifestations must be a list.',
      );
    }
    return SuroyEncounterState(
      encounterId: _string(json['encounterId'], 'encounter_id_missing'),
      courtId: _string(json['courtId'], 'court_id_missing'),
      locationId: _string(json['locationId'], 'location_id_missing'),
      phase: _enumValue(
        SuroyEncounterPhase.values,
        json['phase'],
        'encounter_phase_invalid',
      ),
      manifestations: manifestationsRaw
          .map((value) => _manifestationFromJson(
                _object(value, 'manifestation_invalid'),
              ))
          .toList(growable: false),
      activeLocationAffinities: _enumSet(
        AffinityType.values,
        json['activeLocationAffinities'],
        'location_affinity_invalid',
      ),
      localStoryFlags: _stringSet(json['localStoryFlags']),
      availableItemIds: _stringSet(json['availableItemIds']),
      karma: _int(json['karma'], 0),
      gaba: _int(json['gaba'], 0),
      completed: _bool(json['completed'], false),
      result: _nullableString(json['result']),
    );
  }

  static Map<String, Object?> _manifestationToJson(SuroyManifestation value) =>
      <String, Object?>{
        'instanceId': value.instanceId,
        'identity': <String, Object?>{
          'beingId': value.identity.beingId,
          'manifestationIdentityId': value.identity.manifestationIdentityId,
          'gameplayIdentityId': value.identity.gameplayIdentityId,
          'storyIdentityId': value.identity.storyIdentityId,
        },
        'state': value.state.name,
        'currentHex': value.currentHex,
        'sourceCoinId': value.sourceCoinId,
        'affinities': value.affinities.map((item) => item.name).toList()..sort(),
      };

  static SuroyManifestation _manifestationFromJson(Map<String, Object?> json) {
    final identity = _object(json['identity'], 'manifestation_identity_missing');
    return SuroyManifestation(
      instanceId: _string(json['instanceId'], 'manifestation_instance_missing'),
      identity: SuroyBeingIdentity(
        beingId: _string(identity['beingId'], 'being_id_missing'),
        manifestationIdentityId: _string(
          identity['manifestationIdentityId'],
          'manifestation_identity_id_missing',
        ),
        gameplayIdentityId: _string(
          identity['gameplayIdentityId'],
          'gameplay_identity_id_missing',
        ),
        storyIdentityId:
            _string(identity['storyIdentityId'], 'story_identity_id_missing'),
      ),
      state: _enumValue(
        SuroyManifestationState.values,
        json['state'],
        'manifestation_state_invalid',
      ),
      currentHex: json['currentHex'] == null ? null : _int(json['currentHex'], 0),
      sourceCoinId: _nullableString(json['sourceCoinId']),
      affinities: _enumSet(
        AffinityType.values,
        json['affinities'],
        'manifestation_affinity_invalid',
      ),
    );
  }

  static Map<String, Object?> _decodeObject(String encoded, String code) {
    try {
      return _object(jsonDecode(encoded), code);
    } on SuroyPersistenceFormatException {
      rethrow;
    } on Object catch (_) {
      throw SuroyPersistenceFormatException(code, 'Stored Suroy JSON is invalid.');
    }
  }

  static void _requireVersion(Object? raw, int expected, String code) {
    if (raw is! int || raw != expected) {
      throw SuroyPersistenceFormatException(
        code,
        'Stored schema version $raw is not supported; expected $expected.',
      );
    }
  }

  static Map<String, Object?> _object(Object? raw, String code) {
    if (raw is Map<String, Object?>) return raw;
    if (raw is Map) {
      return raw.map((key, value) => MapEntry(key.toString(), value));
    }
    throw SuroyPersistenceFormatException(code, 'Expected an object.');
  }

  static String _string(Object? raw, String code) {
    if (raw is String && raw.isNotEmpty) return raw;
    throw SuroyPersistenceFormatException(code, 'Expected a non-empty string.');
  }

  static String? _nullableString(Object? raw) => raw is String ? raw : null;

  static bool _bool(Object? raw, bool fallback) => raw is bool ? raw : fallback;

  static int _int(Object? raw, int fallback) => raw is int ? raw : fallback;

  static Set<String> _stringSet(Object? raw) {
    if (raw == null) return <String>{};
    if (raw is! List || raw.any((value) => value is! String)) {
      throw const SuroyPersistenceFormatException(
        'string_set_invalid',
        'Expected a list of strings.',
      );
    }
    return raw.cast<String>().toSet();
  }

  static T _enumValue<T extends Enum>(List<T> values, Object? raw, String code) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value;
      }
    }
    throw SuroyPersistenceFormatException(code, 'Unknown enum value: $raw.');
  }

  static Set<T> _enumSet<T extends Enum>(
    List<T> values,
    Object? raw,
    String code,
  ) {
    if (raw == null) return <T>{};
    if (raw is! List) {
      throw SuroyPersistenceFormatException(code, 'Expected a list of enum names.');
    }
    return raw.map((value) => _enumValue(values, value, code)).toSet();
  }

  static List<String> _sorted(Iterable<String> values) =>
      values.toList(growable: false)..sort();
}
