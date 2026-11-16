import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M59 Free Suroy opens shared Hold Ground battles through its canonical gate', () {
    final hub = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();
    final entry = File(
      'lib/features/suroy/presentation/suroy_free_mode_entry.dart',
    ).readAsStringSync();

    final start = hub.indexOf('class SuroyScreen');
    final end = hub.indexOf('class _SuroyJourneyPanel');
    expect(start, isNonNegative);
    expect(end, greaterThan(start));
    final suroyBlock = hub.substring(start, end);

    expect(suroyBlock, contains("label: 'FREE SUROY'"));
    expect(suroyBlock, contains('openPersistedFreeSuroy(context)'));
    expect(suroyBlock.contains("label: 'REPLAY'"), isFalse);

    // Shared battles are now the Free Suroy destination, and the main Suroy
    // hub no longer bypasses the Book 1 completion gate.
    expect(entry, contains('SuroyFreeBattleScreen()'));
    expect(entry, contains('SuroyFreeModeGate().resolve(campaign)'));
  });
}
