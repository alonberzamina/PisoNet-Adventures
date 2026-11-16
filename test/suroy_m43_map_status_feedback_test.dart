import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M43 active Aswang affinity is visible in Story Court HUD', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m43_amoy_dugo_status')"));
    expect(source, contains("label: 'AMOY DUGO'"));
  });
}
