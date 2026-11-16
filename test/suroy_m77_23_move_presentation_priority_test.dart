import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.28 Suroy uses Dula-style pulse lifecycle instead of stale-action priority hacks', () {
    final source = File(
      'lib/features/suroy/pixel_parity/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, isNot(contains('_attackOnMountPending')));
    expect(
      source,
      isNot(contains('once MOVE owns presentation, it must outrank stale ATTACK')),
    );

    expect(
      source,
      contains(
        'if (widget.attackPulse != oldWidget.attackPulse && widget.attackPulse>0)',
      ),
    );
    expect(
      source,
      contains(
        'if(widget.movePulse!=oldWidget.movePulse && widget.movePulse>0)',
      ),
    );

    // Both controllers may exist in the copied presentation object, but neither
    // is replayed from historical mount state. A new pulse owns each action.
    expect(source, contains('_playAttackPresentation();'));
    expect(source, contains('_moveController'));
  });
}
