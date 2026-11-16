
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/home/domain/dev_test_tray_store.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    DevTestTrayStore.clearRuntimeCacheForTest();
  });

  test('M3.4 restores independent persisted 5 / 8 / 12 loadouts', () async {
    final persisted = <String, Object?>{
      '5': <String, int>{
        'being:kapre': 1,
        'being:sirena': 1,
        'being:tiyanak': 1,
        'trap:snare_wire': 2,
      },
      '8': <String, int>{
        'being:aswang': 1,
        'being:duwende': 1,
        'being:tiyanak': 1,
        'being:tikbalang': 1,
        'being:kapre': 1,
        'being:sirena': 1,
        'trap:snare_wire': 2,
      },
      '12': <String, int>{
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
      },
    };

    SharedPreferences.setMockInitialValues(<String, Object>{
      DevTestTrayStore.persistenceKey: jsonEncode(persisted),
    });
    DevTestTrayStore.clearRuntimeCacheForTest();

    await DevTestTrayStore.restorePersisted();

    expect(DevTestTrayStore.countForLimit(5), 5);
    expect(DevTestTrayStore.quantityForLimit(5, 'being:kapre'), 1);
    expect(DevTestTrayStore.quantityForLimit(5, 'being:aswang'), 0);

    expect(DevTestTrayStore.countForLimit(8), 8);
    expect(DevTestTrayStore.quantityForLimit(8, 'being:aswang'), 1);

    expect(DevTestTrayStore.countForLimit(12), 12);
    expect(DevTestTrayStore.quantityForLimit(12, 'being:aswang'), 2);
  });

  test('M3.4 incomplete persisted tray is auto-filled safely', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      DevTestTrayStore.persistenceKey: jsonEncode(<String, Object?>{
        '5': <String, int>{'being:kapre': 1},
      }),
    });
    DevTestTrayStore.clearRuntimeCacheForTest();

    await DevTestTrayStore.restorePersisted();

    expect(DevTestTrayStore.countForLimit(5), 5);
    expect(DevTestTrayStore.quantityForLimit(5, 'being:kapre'), 1);
    expect(DevTestTrayStore.hasBeingForLimit(5), isTrue);
  });

  test('M3.4 manual replacement persists across runtime reset', () async {
    await DevTestTrayStore.restorePersisted();

    final oldKey = DevTestTrayStore.snapshotForLimit(5).keys.first;
    final newKey = DevTestTrayStore.inventoryKeys.firstWhere(
      (key) =>
          key != oldKey &&
          DevTestTrayStore.canReplace(5, oldKey, key),
    );

    expect(DevTestTrayStore.replace(5, oldKey, newKey), isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 80));

    final expected = DevTestTrayStore.snapshotForLimit(5);

    DevTestTrayStore.clearRuntimeCacheForTest();
    await DevTestTrayStore.restorePersisted();

    expect(DevTestTrayStore.snapshotForLimit(5), expected);
  });

  test('M3.4 production uses separate Dev-only persistence key', () {
    expect(
      DevTestTrayStore.persistenceKey,
      'pisonet.dev_test_tray.loadouts.v1',
    );

    final appState = File('lib/app/app_state.dart').readAsStringSync();
    expect(
      appState,
      isNot(contains(DevTestTrayStore.persistenceKey)),
    );
  });

  test('M3.4 TrayScreen restores persistent Dev loadout and exposes reset', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('Future<void> _restorePersistentDevTray() async'),
    );
    expect(source, contains('await DevTestTrayStore.restorePersisted()'));
    expect(source, contains('_restorePersistentDevTray();'));
    expect(source, contains("'RESET TEST LOADOUT'"));
    expect(
      source,
      contains('DevTestTrayStore.resetFormat(_devTrayLimit)'),
    );
  });
}
