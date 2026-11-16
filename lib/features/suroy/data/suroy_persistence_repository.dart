import 'package:shared_preferences/shared_preferences.dart';

import '../domain/suroy_campaign_state.dart';
import '../domain/suroy_endgame_prototype.dart';
import 'suroy_persistence_codec.dart';

abstract final class SuroyPersistenceKeys {
  static const String campaign = SuroyCampaignState.persistenceNamespace;
  static const String endgameCheckpoint = 'pisonet.suroy.endgame.checkpoint.v1';
}

class SuroyPersistenceLoad<T> {
  const SuroyPersistenceLoad({this.value, this.failureCode, this.failureMessage});

  final T? value;
  final String? failureCode;
  final String? failureMessage;

  bool get succeeded => failureCode == null;
  bool get hasValue => value != null;
}

class SuroyStartupRestore {
  const SuroyStartupRestore({
    required this.campaign,
    required this.endgameCheckpoint,
    this.checkpointDiscardReason,
  });

  final SuroyCampaignState? campaign;
  final SuroyEndgameCheckpoint? endgameCheckpoint;
  final String? checkpointDiscardReason;

  bool get canResumeEndgame => endgameCheckpoint != null;
}

/// SharedPreferences repository dedicated to Suroy Story Mode.
///
/// Reads never mutate corrupt/incompatible data. Permanent campaign state is
/// independent from the endgame checkpoint, so checkpoint recovery cannot
/// erase a completed campaign or Free Suroy unlock.
class SuroyPersistenceRepository {
  const SuroyPersistenceRepository({
    this.codec = const SuroyPersistenceCodec(),
  });

  final SuroyPersistenceCodec codec;

  Future<void> saveCampaign(SuroyCampaignState campaign) async {
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setString(
      SuroyPersistenceKeys.campaign,
      codec.encodeCampaign(campaign),
    );
    if (!ok) {
      throw StateError('Failed to persist Suroy campaign state.');
    }
  }

  Future<void> saveEndgameCheckpoint(SuroyEndgameCheckpoint checkpoint) async {
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setString(
      SuroyPersistenceKeys.endgameCheckpoint,
      codec.encodeCheckpoint(checkpoint),
    );
    if (!ok) {
      throw StateError('Failed to persist Suroy endgame checkpoint.');
    }
  }

  Future<SuroyPersistenceLoad<SuroyCampaignState>> loadCampaign() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString(SuroyPersistenceKeys.campaign);
    if (encoded == null) return const SuroyPersistenceLoad<SuroyCampaignState>();
    try {
      return SuroyPersistenceLoad<SuroyCampaignState>(
        value: codec.decodeCampaign(encoded),
      );
    } on SuroyPersistenceFormatException catch (error) {
      return SuroyPersistenceLoad<SuroyCampaignState>(
        failureCode: error.code,
        failureMessage: error.message,
      );
    }
  }

  Future<SuroyPersistenceLoad<SuroyEndgameCheckpoint>>
      loadEndgameCheckpoint() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString(SuroyPersistenceKeys.endgameCheckpoint);
    if (encoded == null) {
      return const SuroyPersistenceLoad<SuroyEndgameCheckpoint>();
    }
    try {
      return SuroyPersistenceLoad<SuroyEndgameCheckpoint>(
        value: codec.decodeCheckpoint(encoded),
      );
    } on SuroyPersistenceFormatException catch (error) {
      return SuroyPersistenceLoad<SuroyEndgameCheckpoint>(
        failureCode: error.code,
        failureMessage: error.message,
      );
    }
  }

  /// Startup restore keeps permanent progression even when the transient
  /// checkpoint is corrupt, incompatible, stale, or belongs to another ID.
  Future<SuroyStartupRestore> loadForStartup() async {
    final campaignLoad = await loadCampaign();
    final campaign = campaignLoad.value;
    if (campaign == null) {
      return SuroyStartupRestore(
        campaign: null,
        endgameCheckpoint: null,
        checkpointDiscardReason: campaignLoad.failureCode,
      );
    }

    if (campaign.activeCheckpointId == null || campaign.campaignCompleted) {
      return SuroyStartupRestore(campaign: campaign, endgameCheckpoint: null);
    }

    final checkpointLoad = await loadEndgameCheckpoint();
    final checkpoint = checkpointLoad.value;
    if (checkpoint == null) {
      return SuroyStartupRestore(
        campaign: campaign,
        endgameCheckpoint: null,
        checkpointDiscardReason:
            checkpointLoad.failureCode ?? 'checkpoint_missing',
      );
    }
    if (checkpoint.id != campaign.activeCheckpointId) {
      return SuroyStartupRestore(
        campaign: campaign,
        endgameCheckpoint: null,
        checkpointDiscardReason: 'checkpoint_id_mismatch',
      );
    }

    return SuroyStartupRestore(
      campaign: campaign,
      endgameCheckpoint: checkpoint,
    );
  }

  Future<void> clearEndgameCheckpoint() async {
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.remove(SuroyPersistenceKeys.endgameCheckpoint);
    if (!ok && prefs.containsKey(SuroyPersistenceKeys.endgameCheckpoint)) {
      throw StateError('Failed to clear Suroy endgame checkpoint.');
    }
  }
}
