
import 'package:shared_preferences/shared_preferences.dart';

import '../../dula/domain/pisonet_court_services.dart';

class DevMatchConfigStore {
  DevMatchConfigStore._();

  static const String courtPersistenceKey =
      'pisonet.dev_tray.selected_court.v1';

  static String _selectedCourtId =
      BibayCourtManifest.siquijorHexCourt15.id;

  static String get selectedCourtId => _selectedCourtId;

  static Future<void> restoreCourt() async {
    var restored = BibayCourtManifest.siquijorHexCourt15.id;

    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = preferences.getString(courtPersistenceKey);
      if (saved != null &&
          BibayCourtManifest.devDulaCourts.any(
            (court) => court.id == saved,
          )) {
        restored = saved;
      }
    } catch (_) {
      // Dev persistence must never block gameplay testing.
    }

    _selectedCourtId = restored;
    await saveCourt(restored);
  }

  static Future<void> saveCourt(String courtId) async {
    if (!BibayCourtManifest.devDulaCourts.any(
      (court) => court.id == courtId,
    )) {
      throw ArgumentError.value(courtId, 'courtId', 'Not a Dev Dula Court');
    }

    _selectedCourtId = courtId;

    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(courtPersistenceKey, courtId);
    } catch (_) {
      // Persistence failure must not block Dev testing.
    }
  }

  static Future<void> resetCourt() async {
    await saveCourt(BibayCourtManifest.siquijorHexCourt15.id);
  }

  static void clearRuntimeCacheForTest() {
    _selectedCourtId = BibayCourtManifest.siquijorHexCourt15.id;
  }
}
