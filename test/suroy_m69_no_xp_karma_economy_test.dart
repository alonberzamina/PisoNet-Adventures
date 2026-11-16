import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M69 intentionally defers XP KARMA and marketplace economy', () {
    final gate = File(
      'lib/features/suroy/domain/suroy_free_mode_gate.dart',
    ).readAsStringSync();
    final entry = File(
      'lib/features/suroy/presentation/suroy_free_mode_entry.dart',
    ).readAsStringSync();

    for (final source in <String>[gate, entry]) {
      expect(source.contains('playerXp'), isFalse);
      expect(source.contains('karmaBalance'), isFalse);
      expect(source.contains('marketplace'), isFalse);
      expect(source.contains('craftCoin'), isFalse);
    }
  });
}
