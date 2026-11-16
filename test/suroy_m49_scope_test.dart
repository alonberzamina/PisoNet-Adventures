import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M49 is split-body foundation only and remains isolated from Dula', () {
    final player = File(
      'lib/features/suroy/pve/domain/suroy_player_being.dart',
    ).readAsStringSync();
    final engine = File(
      'lib/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart',
    ).readAsStringSync();

    expect(player, contains('secondaryHex'));
    expect(player.contains('DulaMatchController'), isFalse);
    expect(engine.contains('DulaMatchController'), isFalse);
    expect(engine.contains('LocalDula'), isFalse);

    // Live Dagit/Hagupit/Pagaspas behavior is intentionally deferred.
    expect(engine.contains('manananggal_pagaspas'), isFalse);
  });
}
