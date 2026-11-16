
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/home/domain/dev_test_tray_store.dart';

void main() {
  setUp(DevTestTrayStore.resetAll);

  test('M3.2.1-R2 deterministic Dev formats fill to 5, 8 and 12', () {
    expect(DevTestTrayStore.countForLimit(5), 5);
    expect(DevTestTrayStore.countForLimit(8), 8);
    expect(DevTestTrayStore.countForLimit(12), 12);
  });

  test('M3.2.1-R2 every autofilled format contains at least one Being', () {
    for (final limit in <int>[5, 8, 12]) {
      expect(
        DevTestTrayStore.hasBeingForLimit(limit),
        isTrue,
        reason: '$limit coin Dev tray',
      );
    }
  });

  test('M3.2.1-R2 manual removals persist until ensure is requested', () {
    final before = DevTestTrayStore.countForLimit(5);
    final key = DevTestTrayStore.snapshotForLimit(5).keys.first;

    DevTestTrayStore.remove(5, key);

    expect(DevTestTrayStore.countForLimit(5), before - 1);

    DevTestTrayStore.ensureFilledForLimit(5);

    expect(DevTestTrayStore.countForLimit(5), 5);
  });

  test('M3.2.1-R2 format stores are isolated from one another', () {
    final quickBefore = DevTestTrayStore.snapshotForLimit(5);
    DevTestTrayStore.remove(
      8,
      DevTestTrayStore.snapshotForLimit(8).keys.first,
    );

    expect(DevTestTrayStore.snapshotForLimit(5), quickBefore);
    expect(DevTestTrayStore.countForLimit(8), 7);
  });

  test('M3.2.1-R2 duplicate limit remains two', () {
    expect(DevTestTrayStore.quantityForLimit(12, 'being:aswang'), 2);
    expect(DevTestTrayStore.canAdd(12, 'being:aswang'), isFalse);
  });

  test('M3.2.1-R2 Test Tray routes through isolated store', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    expect(source, contains("import '../domain/dev_test_tray_store.dart';"));
    expect(source, contains('Map<String, int> _activeTray(AppState state)'));
    expect(
      source,
      contains(
        'widget.testTray ? DevTestTrayStore.trayForLimit(_devTrayLimit) : state.tray',
      ),
    );
    expect(source, contains('_ensureDevTrayFilled();'));
    expect(
      source,
      contains('Map<String,int>.from(_activeTray(state))'),
    );
  });

  test('M3.2.1-R2 helper production fallbacks are non-recursive', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), ' ');

    expect(
      compact,
      contains(
        'int _activeTrayCount(AppState state) => widget.testTray ? '
        'DevTestTrayStore.countForLimit(_devTrayLimit) : state.trayCount;',
      ),
    );
    expect(
      compact,
      contains(
        'int _activeTrayQty(AppState state, String key) => widget.testTray ? '
        'DevTestTrayStore.quantityForLimit(_devTrayLimit, key) : state.trayQty(key);',
      ),
    );
    expect(
      compact,
      contains(
        'else { state.remove(key, amount); }',
      ),
    );

    expect(
      compact,
      isNot(contains(': _activeTrayCount(state);')),
    );
    expect(
      compact,
      isNot(contains(': _activeTrayQty(state, key);')),
    );
  });

}

