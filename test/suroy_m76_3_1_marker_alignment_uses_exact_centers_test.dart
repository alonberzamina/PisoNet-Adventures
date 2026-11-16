import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.3.1 endgame Being and GABA markers use exact-hex centers', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('centers[being.hex].dx'));
    expect(source, contains('centers[being.hex].dy'));
    expect(source, contains('centers[being.secondaryHex!].dx'));
    expect(source, contains('centers[enemy.hex].dx'));
    expect(source, contains('centers[enemy.hex].dy'));
  });
}
