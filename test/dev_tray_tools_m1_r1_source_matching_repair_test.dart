
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Dev Tray header routes capacity independently', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), ' ');

    expect(
      compact,
      contains(
        "'\${_activeTrayCount(state)} / "
        "\${widget.testTray ? DevTrayRulesStore.current.battleTrayCoinLimit : state.selectedTrayCapacity}'",
      ),
    );
    expect(
      source,
      contains('DevTestTrayStore.countForLimit(_devTrayLimit)'),
    );
  });
}
