import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'suroy_book1_endgame_encounter_snapshot.dart';

class SuroyBook1EndgameEncounterRepository {
  const SuroyBook1EndgameEncounterRepository();

  static const String persistenceNamespace =
      'pisonet.suroy.book1.endgame.encounter.v1';

  static String storageKeyForPhase(String canonicalPhaseId) {
    if (canonicalPhaseId.isEmpty) {
      throw ArgumentError.value(canonicalPhaseId, 'canonicalPhaseId');
    }
    return '$persistenceNamespace.$canonicalPhaseId';
  }

  Future<SuroyBook1EndgameEncounterSnapshot?> loadForPhase(
    String canonicalPhaseId,
  ) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(storageKeyForPhase(canonicalPhaseId));
      if (raw == null) return null;
      final snapshot = SuroyBook1EndgameEncounterSnapshot.fromJson(
        jsonDecode(raw),
      );
      if (snapshot == null || snapshot.canonicalPhaseId != canonicalPhaseId) {
        return null;
      }
      return snapshot;
    } on Object {
      return null;
    }
  }

  Future<bool> save(SuroyBook1EndgameEncounterSnapshot snapshot) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return await preferences.setString(
        storageKeyForPhase(snapshot.canonicalPhaseId),
        jsonEncode(snapshot.toJson()),
      );
    } on Object {
      return false;
    }
  }

  Future<bool> clearForPhase(String canonicalPhaseId) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return await preferences.remove(storageKeyForPhase(canonicalPhaseId));
    } on Object {
      return false;
    }
  }
}