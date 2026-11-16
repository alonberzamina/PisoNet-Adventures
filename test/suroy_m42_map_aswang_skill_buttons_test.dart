import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M42 Court exposes canonical Aswang active skill controls', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m42_tik_tik')"));
    expect(source, contains("Text('TIK-TIK')"));
    expect(source, contains("Key('m42_balat_kayo')"));
    expect(source, contains("Text('BALAT-KAYO')"));
    expect(source, contains("Key('m42_balat_kayo_status')"));
  });
}
