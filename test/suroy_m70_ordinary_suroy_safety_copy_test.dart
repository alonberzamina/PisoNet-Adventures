import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main() {
  test('M70 Suroy hub uses ordinary-play no-consumption safety copy', () {
    final source = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();
    final start = source.indexOf('class SuroyScreen');
    final end = source.indexOf('class _SuroyJourneyPanel');
    final block = source.substring(start, end);
    expect(block, contains('Ordinary Suroy objectives do not consume Coins or permanently sacrifice Beings.'));
    expect(block.contains('Activated Being Coins are permanently consumed.'), isFalse);
  });
}
