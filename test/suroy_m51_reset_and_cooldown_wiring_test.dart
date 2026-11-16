import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M51 retry clears Pagaspas cooldown state', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final retryStart = source.indexOf('void _retryObjective()');
    expect(retryStart, greaterThanOrEqualTo(0));
    final retryEnd = source.indexOf('Future<void> _save(', retryStart);
    final region = source.substring(retryStart, retryEnd);

    expect(
      region,
      contains('_manananggalSkillState = const SuroyManananggalSkillState()'),
    );
  });
}
