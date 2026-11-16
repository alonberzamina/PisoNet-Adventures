import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main() {
  test('M70 still defers Player XP and KARMA economy', () {
    final source = File('lib/features/suroy/presentation/suroy_free_mode_entry.dart').readAsStringSync();
    expect(source.contains('playerXp'), isFalse);
    expect(source.contains('karmaBalance'), isFalse);
    expect(source.contains('marketplace'), isFalse);
    expect(source.contains('craftCoin'), isFalse);
  });
}
