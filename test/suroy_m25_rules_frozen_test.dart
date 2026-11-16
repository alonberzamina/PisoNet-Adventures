import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M25 presentation pass leaves M23/M24 battle rules untouched', () {
    final m23 = File(
      'lib/features/suroy/domain/suroy_bakunawa_final_battle.dart',
    ).readAsStringSync();
    final m24 = File(
      'lib/features/suroy/domain/suroy_bakunawa_final_battle_runtime.dart',
    ).readAsStringSync();

    expect(m23.contains('holyRainTwoReady'), isTrue);
    expect(m23.contains('gabaAnchorsRequired'), isTrue);
    expect(m24.contains('anchorHexes = <int>{8, 14}'), isTrue);
    expect(m24.contains('finalInvocationHex'), isTrue);
  });
}
