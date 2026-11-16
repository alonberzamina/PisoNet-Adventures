
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/home/domain/dev_test_tray_store.dart';

void main() {
  setUp(DevTestTrayStore.resetAll);

  test('M3.3 exposes isolated Dev inventory without production AppState', () {
    expect(DevTestTrayStore.inventoryKeys, isNotEmpty);
    expect(DevTestTrayStore.inventoryKeys, contains('being:aswang'));
    expect(DevTestTrayStore.inventoryQuantity('being:aswang'), 2);
  });

  test('M3.3 replacement preserves total Dev tray count', () {
    final before = DevTestTrayStore.countForLimit(5);
    final oldKey = DevTestTrayStore.snapshotForLimit(5).keys.first;
    final replacement = DevTestTrayStore.inventoryKeys.firstWhere(
      (key) =>
          key != oldKey &&
          DevTestTrayStore.canReplace(5, oldKey, key),
    );

    expect(DevTestTrayStore.replace(5, oldKey, replacement), isTrue);
    expect(DevTestTrayStore.countForLimit(5), before);
  });

  test('M3.3 replacement respects duplicate and inventory limits', () {
    expect(
      DevTestTrayStore.canReplace(
        12,
        'being:duwende',
        'being:aswang',
      ),
      isFalse,
    );
  });

  test('M3.3 Dev collection and ring replace use isolated picker', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('Future<void> _openDevCoinPicker('),
    );
    expect(
      source,
      contains('onPressed: () => _openDevCoinPicker(context)'),
    );
    expect(
      source,
      contains(
        'onTap: () => _ringReplace(context, _ringCoinKey!)',
      ),
    );
    expect(
      source,
      contains('DevTestTrayStore.canReplace('),
    );
    expect(
      source,
      contains('DevTestTrayStore.replace('),
    );
    expect(
      source,
      contains('DevTestTrayStore.canAdd(_devTrayLimit, key)'),
    );
    expect(
      source,
      contains('DevTestTrayStore.add(_devTrayLimit, key)'),
    );
  });

  test('M3.3 production Collection fallback remains available', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        'if (!widget.testTray) {\n'
        '      Navigator.pushReplacement(',
      ),
    );
    expect(source, contains('const CollectionScreen()'));
  });
}
