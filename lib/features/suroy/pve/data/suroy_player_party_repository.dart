import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/suroy_player_party_runtime.dart';
import 'suroy_player_party_snapshot.dart';

class SuroyPlayerPartyRepository {
  const SuroyPlayerPartyRepository();

  static const String storagePrefix = 'pisonet.suroy.party.v1.';

  String storageKeyForMap(String mapId) => '$storagePrefix$mapId';

  Future<SuroyPlayerPartySnapshot?> loadForMap(String mapId) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(storageKeyForMap(mapId));
      if (raw == null || raw.isEmpty) return null;

      final snapshot = SuroyPlayerPartySnapshot.fromJson(jsonDecode(raw));
      if (snapshot == null || snapshot.mapId != mapId) return null;
      return snapshot;
    } on Object {
      return null;
    }
  }

  Future<bool> saveForMap({
    required String mapId,
    required String traySignature,
    required SuroyPlayerPartyState party,
  }) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final snapshot = SuroyPlayerPartySnapshot(
        mapId: mapId,
        traySignature: traySignature,
        party: party,
      );
      return await preferences.setString(
        storageKeyForMap(mapId),
        jsonEncode(snapshot.toJson()),
      );
    } on Object {
      return false;
    }
  }

  Future<bool> clearForMap(String mapId) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return await preferences.remove(storageKeyForMap(mapId));
    } on Object {
      return false;
    }
  }
}
