import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M37 party persistence and movement remain Suroy-only and non-sacrificial', () {
    final paths = <String>[
      'lib/features/suroy/pve/data/suroy_player_party_snapshot.dart',
      'lib/features/suroy/pve/data/suroy_player_party_repository.dart',
      'lib/features/suroy/pve/domain/suroy_player_being_movement.dart',
    ];

    for (final path in paths) {
      final source = File(path).readAsStringSync();
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('consumedCoinIds'), isFalse);
      expect(source.contains('consumeCoin('), isFalse);
      expect(source.toLowerCase().contains('tribute'), isFalse);
    }
  });
}
