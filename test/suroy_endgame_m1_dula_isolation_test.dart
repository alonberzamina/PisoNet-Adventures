import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Suroy Endgame M1 domain does not import Dula controllers or networking', () {
    final domain = Directory('lib/features/suroy/domain');
    expect(domain.existsSync(), isTrue);

    final forbidden = <String>[
      'dula_match_controller.dart',
      'dula_match_snapshot_codec.dart',
      '/features/dula/ai/',
      '/features/dula/local/',
      r'\features\dula\ai\',
      r'\features\dula\local\',
    ];

    for (final file in domain.listSync().whereType<File>()) {
      final text = file.readAsStringSync();
      for (final token in forbidden) {
        expect(
          text.contains(token),
          isFalse,
          reason: '${file.path} must not depend on $token',
        );
      }
    }
  });
}
