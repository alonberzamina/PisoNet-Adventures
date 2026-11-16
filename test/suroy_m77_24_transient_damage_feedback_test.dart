import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.24 allied damage number is transient and stale-safe', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('void _showTransientAlliedDamageFeedback('),
    );
    expect(
      source,
      contains('Duration(milliseconds: 850)'),
    );
    expect(
      source,
      contains('_alliedReceivedDamageByBeingId.remove(entry.key);'),
    );
    expect(
      source,
      contains('_alliedDamageFeedbackSerialByBeingId[entry.key] != serial'),
    );
    expect(
      source,
      contains('_showTransientAlliedDamageFeedback(actualDamageByBeingId);'),
    );

    // The old permanent assignment loop must not remain inside the GABA-turn
    // state commit.
    expect(
      source,
      isNot(
        contains(
          '''for (final entry in actualDamageByBeingId.entries) {
        _alliedReceivedDamageByBeingId[entry.key] = entry.value;
        _alliedRecoilPulseByBeingId[entry.key] =''',
        ),
      ),
    );
  });
}
