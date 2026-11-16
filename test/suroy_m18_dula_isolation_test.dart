import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M18 Book 1 exploration foundation is isolated from Dula systems', () {
    final files = <String>[
      File('lib/features/suroy/domain/suroy_exploration_state.dart').readAsStringSync(),
      File('lib/features/suroy/domain/suroy_hex_access.dart').readAsStringSync(),
      File('lib/features/suroy/domain/suroy_fog_of_war.dart').readAsStringSync(),
      File('lib/features/suroy/data/suroy_exploration_codec.dart').readAsStringSync(),
      File('lib/features/suroy/data/suroy_exploration_repository.dart').readAsStringSync(),
      File('lib/features/suroy/presentation/suroy_fog_of_war_overlay.dart').readAsStringSync(),
    ];

    for (final source in files) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('local_dula'), isFalse);
      expect(source.contains('DulaAi'), isFalse);
    }
  });
}
