import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M48 difficulty and Nakaugat strength are visible to the player', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m48_difficulty_status')"));
    expect(source, contains("'DIFFICULTY "));
    expect(source, contains("'NAKAUGAT +"));
  });
}
