import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M35 allied Being defeat does not become Tribute or Coin consumption', () {
    final files = <File>[
      File('lib/features/suroy/pve/domain/suroy_player_being.dart'),
      File('lib/features/suroy/pve/domain/suroy_player_party_runtime.dart'),
      File('lib/features/suroy/pve/domain/suroy_player_being_combat_runtime.dart'),
    ];

    for (final file in files) {
      final source = file.readAsStringSync();
      expect(source.contains('consumeCoin('), isFalse);
      expect(source.contains('consumedCoinIds'), isFalse);
      expect(source.contains('returnedToCore'), isFalse);
      expect(source.toLowerCase().contains('tribute'), isFalse);
    }
  });
}
