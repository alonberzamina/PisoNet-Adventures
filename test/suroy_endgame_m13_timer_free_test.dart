import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M13 aftermath adds no timer-backed sequencing', () {
    final s = File('lib/features/suroy/presentation/suroy_aftermath_presentation.dart').readAsStringSync();
    expect(s.contains('Timer('), isFalse);
    expect(s.contains('Future.delayed'), isFalse);
  });
}
