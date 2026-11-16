import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';


class DevTestTrayStore {
  DevTestTrayStore._();

  static const String persistenceKey =
      'pisonet.dev_test_tray.loadouts.v1';
  static bool _restored = false;

  static const int duplicateLimit = 2;

  // Stable deterministic Dev inventory order. This mirrors the established
  // 12-coin test loadout but is NOT backed by AppState production trays.
  static const Map<String, int> _seedFull12 = <String, int>{
    'being:aswang': 2,
    'being:duwende': 1,
    'being:tiyanak': 1,
    'being:tikbalang': 1,
    'being:kapre': 1,
    'being:sirena': 1,
    'being:manananggal': 1,
    'trap:snare_wire': 2,
    'trap:guardian_veil': 1,
    'power:ipo_ipo': 1,
  };

  static final Map<int, Map<String, int>> _trayByLimit =
      <int, Map<String, int>>{
    5: <String, int>{},
    8: <String, int>{},
    12: <String, int>{},
  };

  static Future<void> restorePersisted() async {
    if (_restored) return;

    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(persistenceKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          for (final limit in <int>[5, 8, 12]) {
            final source = decoded['$limit'];
            final restored = _validatedPersistedTray(limit, source);
            _trayByLimit[limit]!
              ..clear()
              ..addAll(restored);
          }
        }
      }
    } catch (_) {
      // Dev tooling persistence must never block gameplay testing.
    }

    for (final limit in <int>[5, 8, 12]) {
      ensureFilledForLimit(limit, persist: false);
    }

    _restored = true;
    await _persistAll();
  }

  static Map<String, int> _validatedPersistedTray(
    int limit,
    Object? source,
  ) {
    if (source is! Map) return <String, int>{};

    final restored = <String, int>{};
    var total = 0;

    for (final rawEntry in source.entries) {
      if (total >= limit) break;

      final key = rawEntry.key.toString();
      if (!_seedFull12.containsKey(key)) continue;

      final rawQty = rawEntry.value;
      final parsedQty = rawQty is int
          ? rawQty
          : int.tryParse(rawQty.toString()) ?? 0;

      final maxInventory = _seedFull12[key] ?? 0;
      final qty = parsedQty
          .clamp(0, duplicateLimit)
          .clamp(0, maxInventory)
          .clamp(0, limit - total);

      if (qty <= 0) continue;
      restored[key] = qty;
      total += qty;
    }

    return restored;
  }

  static Future<void> _persistAll() async {
    final payload = <String, Object?>{
      for (final limit in <int>[5, 8, 12])
        '$limit': Map<String, int>.from(_trayByLimit[limit]!),
    };

    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        persistenceKey,
        jsonEncode(payload),
      );
    } catch (_) {
      // Persistence failure must not break the Dev testing workflow.
    }
  }

  static void _persistSoon() {
    if (!_restored) return;
    unawaited(_persistAll());
  }

  static void clearRuntimeCacheForTest() {
    _restored = false;
    for (final tray in _trayByLimit.values) {
      tray.clear();
    }
  }

  static Map<String, int> trayForLimit(int limit) {
    _validateLimit(limit);
    return _trayByLimit[limit]!;
  }

  static Map<String, int> snapshotForLimit(int limit) =>
      Map<String, int>.unmodifiable(
        Map<String, int>.from(trayForLimit(limit)),
      );

  static List<String> get inventoryKeys =>
      List<String>.unmodifiable(_seedFull12.keys);

  static int inventoryQuantity(String key) => _seedFull12[key] ?? 0;

  static bool canReplace(int limit, String oldKey, String newKey) {
    final tray = trayForLimit(limit);
    if ((tray[oldKey] ?? 0) <= 0) return false;
    if (!_seedFull12.containsKey(newKey)) return false;
    if (oldKey == newKey) return true;

    final newQty = tray[newKey] ?? 0;
    return newQty < duplicateLimit &&
        newQty < (_seedFull12[newKey] ?? 0);
  }

  static bool replace(int limit, String oldKey, String newKey) {
    if (!canReplace(limit, oldKey, newKey)) return false;
    if (oldKey == newKey) return true;

    final tray = trayForLimit(limit);
    final oldQty = tray[oldKey] ?? 0;
    if (oldQty <= 1) {
      tray.remove(oldKey);
    } else {
      tray[oldKey] = oldQty - 1;
    }
    tray[newKey] = (tray[newKey] ?? 0) + 1;
    _persistSoon();
    return true;
  }

  static int countForLimit(int limit) =>
      trayForLimit(limit).values.fold<int>(0, (sum, value) => sum + value);

  static int quantityForLimit(int limit, String key) =>
      trayForLimit(limit)[key] ?? 0;

  static bool hasBeingForLimit(int limit) => trayForLimit(limit)
      .entries
      .any((entry) => entry.key.startsWith('being:') && entry.value > 0);

  static bool canAdd(int limit, String key, [int amount = 1]) {
    if (amount <= 0) return false;
    final tray = trayForLimit(limit);
    final current = tray[key] ?? 0;
    return countForLimit(limit) + amount <= limit &&
        current + amount <= duplicateLimit &&
        (_seedFull12[key] ?? 0) >= current + amount;
  }

  static void add(int limit, String key, [int amount = 1]) {
    if (!canAdd(limit, key, amount)) return;
    final tray = trayForLimit(limit);
    tray[key] = (tray[key] ?? 0) + amount;
    _persistSoon();
  }

  static void remove(int limit, String key, [int amount = 1]) {
    if (amount <= 0) return;
    final tray = trayForLimit(limit);
    final next = ((tray[key] ?? 0) - amount).clamp(0, duplicateLimit);
    if (next == 0) {
      tray.remove(key);
    } else {
      tray[key] = next;
    }
    _persistSoon();
  }

  static void ensureFilledForLimit(
    int limit, {
    bool persist = true,
  }) {
    _validateLimit(limit);
    final tray = trayForLimit(limit);
    final before = Map<String, int>.from(tray);

    // Never replace the developer's existing choices. Fill vacancies only.
    for (final entry in _seedFull12.entries) {
      if (countForLimit(limit) >= limit) break;

      final existing = tray[entry.key] ?? 0;
      final available = entry.value - existing;
      if (available <= 0) continue;

      final remaining = limit - countForLimit(limit);
      final amount = available < remaining ? available : remaining;

      if (amount > 0) {
        tray[entry.key] = existing + amount;
      }
    }

    // Defensive guarantee for test contracts.
    if (!hasBeingForLimit(limit) && countForLimit(limit) < limit) {
      final key = _seedFull12.keys.firstWhere((key) => key.startsWith('being:'));
      tray[key] = 1;
    }

    if (persist && !_sameTray(before, tray)) {
      _persistSoon();
    }
  }

  static bool _sameTray(
    Map<String, int> left,
    Map<String, int> right,
  ) {
    if (left.length != right.length) return false;
    for (final entry in left.entries) {
      if (right[entry.key] != entry.value) return false;
    }
    return true;
  }

  static void resetFormat(int limit) {
    _validateLimit(limit);
    _trayByLimit[limit]!.clear();
    ensureFilledForLimit(limit, persist: false);
    _persistSoon();
  }

  static void resetAll() {
    for (final limit in _trayByLimit.keys) {
      _trayByLimit[limit]!.clear();
      ensureFilledForLimit(limit, persist: false);
    }
    _persistSoon();
  }

  static void _validateLimit(int limit) {
    if (!_trayByLimit.containsKey(limit)) {
      throw ArgumentError.value(limit, 'limit', 'Expected 5, 8, or 12');
    }
  }
}
