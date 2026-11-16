import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M70 removes player-facing regional map selection from Suroy hub', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    final start = source.indexOf('class SuroyScreen');
    final end = source.indexOf('class _SuroyJourneyPanel');
    expect(start, isNonNegative);
    expect(end, greaterThan(start));
    final suroyBlock = source.substring(start, end);

    // SuroyMapScreen is retained only as the legacy class name for the BOOKS
    // selector. The player must not receive a regional ADVENTURE MAP button.
    expect(suroyBlock, contains("label: 'BOOKS'"));
    expect(suroyBlock, contains('SuroyMapScreen()'));
    expect(suroyBlock.contains("label: 'ADVENTURE MAP'"), isFalse);
  });
}
