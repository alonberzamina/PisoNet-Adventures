import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M49 Story Court exposes both Manananggal bodies and shared damage recipient', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains("runtimeId: '\${being.runtimeId}::upper'"));
    expect(source, contains("runtimeId: '\${being.runtimeId}::lower'"));
    expect(source, contains('damageRecipientId: being.runtimeId'));
    expect(source, contains('damageMultiplierPercent: 150'));
    expect(source, contains("_ManananggalLowerBodyMarker"));
    expect(source, contains("...being.occupiedHexes"));
  });
}
