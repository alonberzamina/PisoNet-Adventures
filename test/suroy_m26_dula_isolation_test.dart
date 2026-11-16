import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M26 final battle story panels remain presentation-only', () {
    final source = File('lib/features/suroy/presentation/suroy_bakunawa_story_panels.dart').readAsStringSync();
    expect(source.contains('DulaMatchController'), isFalse);
    expect(source.contains('LocalDula'), isFalse);
    expect(source.contains('local_dula'), isFalse);
    expect(source.contains('DulaAi'), isFalse);
  });
}
