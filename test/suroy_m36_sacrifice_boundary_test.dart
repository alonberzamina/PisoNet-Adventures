import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M36 tray-to-party bridge does not consume Coins or invoke Tribute', () {
    final paths = <String>[
      'lib/features/suroy/tray/domain/suroy_tray_snapshot.dart',
      'lib/features/suroy/tray/data/suroy_tray_repository.dart',
      'lib/features/suroy/tray/domain/suroy_tray_party_bridge.dart',
    ];

    for (final path in paths) {
      final source = File(path).readAsStringSync();
      expect(source.contains('consumedCoinIds'), isFalse);
      expect(source.contains('consumeCoin('), isFalse);
      expect(source.contains('returnedToCore'), isFalse);
      expect(source.toLowerCase().contains('tribute'), isFalse);
    }
  });
}
