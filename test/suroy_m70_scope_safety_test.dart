import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main() {
  test('M70 hub audit does not touch Dula production controllers', () {
    final source = File('lib/features/suroy/presentation/suroy_free_mode_entry.dart').readAsStringSync();
    expect(source.contains('DulaMatchController'), isFalse);
    expect(source.contains('LocalDula'), isFalse);
    expect(source.contains('consumedCoinIds'), isFalse);
  });
}
