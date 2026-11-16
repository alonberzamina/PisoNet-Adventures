import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M70.0.3 Story Books and gated Free Suroy coexist', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    final start = source.indexOf('class SuroyScreen');
    final end = source.indexOf('class _SuroyJourneyPanel');
    final block = source.substring(start, end);

    expect(block, contains("label: 'BOOKS'"));
    expect(block, contains("label: 'FREE SUROY'"));
    expect(block.indexOf("label: 'BOOKS'"),
        lessThan(block.indexOf("label: 'FREE SUROY'")));
  });
}
