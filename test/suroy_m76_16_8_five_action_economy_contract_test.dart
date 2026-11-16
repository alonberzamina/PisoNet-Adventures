import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.16.8 Suroy endgame keeps the locked five-action economy', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final hud = File(
      'lib/features/suroy/pixel_parity/presentation/dula_combat_hud_parity.dart',
    ).readAsStringSync();

    expect(screen, contains('int _endgameActionsRemaining = 5;'));
    expect(screen, contains('actionsRemaining: _endgameActionsRemaining'));
    expect(screen, contains('_endgameActionsRemaining > 0'));
    expect(screen, contains('_consumePlayerMoveAction'));
    expect(screen, contains('_consumePlayerAttackAction'));
    expect(
      screen,
      contains("return 'No Suroy actions remain this round.';"),
    );

    // Endgame MOVE/ATTACK availability is the shared pool, not per-Being
    // moveUsed/attackUsed usage. Legacy rules remain only in the non-endgame
    // branches of the isolated helpers.
    expect(
      screen,
      contains(
        '_isEndgameCombat\n'
        '          ? _endgameCanSpendPlayerAction\n'
        '          : _combatTurn.canMove(runtimeId)',
      ),
    );
    expect(
      screen,
      contains(
        '_isEndgameCombat\n'
        '          ? _endgameCanSpendPlayerAction\n'
        '          : _combatTurn.canAttack(runtimeId)',
      ),
    );

    expect(hud, contains('maxActions: 5'));
    expect(hud, contains('widget.actionsRemaining.clamp(0, 5)'));
    expect(hud, contains('showTurnOrbs: true'));
    expect(hud, isNot(contains('_turnActionCharge')));
    expect(hud, isNot(contains('maxActions: 3')));
  });
}
