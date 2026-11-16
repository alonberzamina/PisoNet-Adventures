import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/suroy_campaign_state.dart';
import '../domain/suroy_tray_snapshot.dart';

enum SuroyTraySaveStatus {
  saved,
  checkpointRequired,
  invalidTray,
  persistenceFailed,
}

class SuroyTraySaveResult {
  const SuroyTraySaveResult({
    required this.status,
    required this.snapshot,
  });

  final SuroyTraySaveStatus status;
  final SuroyTraySnapshot snapshot;

  bool get saved => status == SuroyTraySaveStatus.saved;
}

class SuroyTrayRepository {
  const SuroyTrayRepository();

  static const String storageKey = 'pisonet.suroy.tray.v1';

  Future<SuroyTraySnapshot> load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(storageKey);
      if (raw == null || raw.isEmpty) return const SuroyTraySnapshot();
      return SuroyTraySnapshot.fromJson(jsonDecode(raw));
    } on Object {
      return const SuroyTraySnapshot();
    }
  }

  Future<SuroyTraySaveResult> saveAtCheckpoint({
    required SuroyTraySnapshot snapshot,
    required SuroyCampaignState? campaign,
  }) async {
    if (!snapshot.isWithinCapacity) {
      return SuroyTraySaveResult(
        status: SuroyTraySaveStatus.invalidTray,
        snapshot: snapshot,
      );
    }

    if (campaign?.activeCheckpointId == null) {
      return SuroyTraySaveResult(
        status: SuroyTraySaveStatus.checkpointRequired,
        snapshot: snapshot,
      );
    }

    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString(
        storageKey,
        jsonEncode(snapshot.toJson()),
      );
      return SuroyTraySaveResult(
        status: saved
            ? SuroyTraySaveStatus.saved
            : SuroyTraySaveStatus.persistenceFailed,
        snapshot: snapshot,
      );
    } on Object {
      return SuroyTraySaveResult(
        status: SuroyTraySaveStatus.persistenceFailed,
        snapshot: snapshot,
      );
    }
  }
}
