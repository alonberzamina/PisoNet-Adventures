import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M33.0.2 PvE spawn reserves the actual current Story hex', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source.contains('_exploration!.currentHex'), isFalse);

    // Formatting may wrap the null-coalescing fallback across lines. Preserve
    // the behavioral contract instead of depending on one physical line.
    final normalized = source.replaceAll(RegExp(r'\s+'), ' ');
    expect(
      normalized,
      contains(
        '_bookState.forMap(widget.mapId).currentHex ?? '
        '_definition.startHex',
      ),
    );
  });
}
