import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.26A Ikot-Ikot buttons enter hex-target mode without stale callback',
      () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('bool _ikotIkotTargetMode = false;'));
    expect(source, contains('void _beginIkotIkotTargeting()'));
    expect(source, contains('_useIkotIkotAtHex(hex);'));
    expect(source, contains('_beginIkotIkotTargeting'));
    expect(source, contains("CANCEL IKOT-IKOT"));
    expect(source, isNot(contains('? _useIkotIkot : null')));
    expect(source, isNot(contains('_selectedCanAttack ? _useIkotIkot')));
  });
}
