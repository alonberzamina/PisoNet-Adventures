import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M27 book selector changes no Dula or Local Dula production logic', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source.contains('DulaMatchController'), isFalse);
    expect(source.contains('LocalDula'), isFalse);
    expect(source.contains('local_dula'), isFalse);
    expect(source.contains('DulaAi'), isFalse);
  });
}
