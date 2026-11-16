import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Suroy Endgame M2 transaction remains isolated from Dula defeat/network state', () {
    final file = File('lib/features/suroy/domain/tribute_transaction.dart');
    expect(file.existsSync(), isTrue);
    final text = file.readAsStringSync();

    for (final forbidden in <String>[
      'BattleBeingInstance',
      'DulaMatchController',
      'dula_match_snapshot_codec.dart',
      '/features/dula/ai/',
      '/features/dula/local/',
      r'\features\dula\ai\',
      r'\features\dula\local\',
      'hp = 0',
      'isDefeated',
    ]) {
      expect(
        text.contains(forbidden),
        isFalse,
        reason: 'Tribute transaction must not depend on $forbidden',
      );
    }
  });
}
