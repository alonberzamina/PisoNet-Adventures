import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M70.0.3 removes direct ungated Replay from main Suroy hub', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    final start = source.indexOf('class SuroyScreen');
    final end = source.indexOf('class _SuroyJourneyPanel');
    final block = source.substring(start, end);

    expect(block.contains("label: 'REPLAY'"), isFalse);
    expect(block.contains('SuroyReplayScreen()'), isFalse);
    expect(block, contains("label: 'FREE SUROY'"));
    expect(block, contains('openPersistedFreeSuroy(context)'));
  });
}
