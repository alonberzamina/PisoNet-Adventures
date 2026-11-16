
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M1-R5 evolved capacity contract keeps Dev and production isolated', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), ' ');

    expect(source, contains('int get _devTrayLimit =>'));
    expect(
      source,
      contains('DevTrayRulesStore.current.battleTrayCoinLimit'),
    );
    expect(
      compact,
      contains(
        'int _activeTrayCount(AppState state) => widget.testTray ? '
        'DevTestTrayStore.countForLimit(_devTrayLimit) : state.trayCount;',
      ),
    );
    expect(
      compact,
      isNot(contains('widget.testTray ? widget.testTray')),
    );
  });
}
