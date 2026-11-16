import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.16.4 frozen pixel HUD is driven by real Suroy state', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final hud = File(
      'lib/features/suroy/pixel_parity/presentation/dula_combat_hud_parity.dart',
    ).readAsStringSync();

    expect(screen, contains("leftLabel: _kaptanBattle == null ? 'PARTY' : 'KAPTAN'"));
    expect(screen, contains(r"'GUARD ${_kaptanBattle!.battle.kaptanGuard}/3'"));
    expect(screen, contains("rightLabel: 'GABA'"));
    expect(screen, contains('round: _combatTurn.round'));
    expect(screen, contains('moveReady: _selectedCanMove'));
    expect(screen, contains('attackReady: _selectedCanAttack'));
    expect(screen, contains('trayCoins: _pixelHudTrayCoins'));
    expect(screen, contains('onPass: _endgameCanPass ? _endPlayerPhase : null'));
    expect(
      screen,
      contains(
        'bool get _endgameCanPass =>\n'
        '      _combatTurn.phase == SuroyPveTurnPhase.player',
      ),
    );
    expect(screen, contains('!_sirenaDefeatTransitionInProgress'));
    expect(screen, contains('!_isSiquijorSirenaDefeated'));
    expect(screen, contains('objectiveTitle: objective?.title'));

    expect(hud, contains('mayaName: widget.leftLabel'));
    expect(hud, contains('diegoName: widget.rightLabel'));
    expect(hud, contains('mayaHeartsVisible: false'));
    expect(hud, contains('diegoHeartsVisible: false'));
    expect(hud, contains('maxActions: 5'));
    expect(hud, contains('widget.actionsRemaining.clamp(0, 5)'));
    expect(hud, contains('showTurnOrbs: true'));
    expect(hud, contains('for (final coin in widget.trayCoins)'));
    expect(hud, isNot(contains('_B1ForestTerrainPrototypeScreenState._hudCoins')));
    expect(hud, isNot(contains("playerName = _mayaTurn ? 'MAYA' : 'DIEGO'")));

    // Physical isolation remains mandatory.
    expect(screen, isNot(contains("features/dula/")));
    expect(hud, isNot(contains("features/dula/")));
  });

  test('M76.16.4 does not restore the rejected custom dashboard as endgame root', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final impactMount = screen.indexOf('child: SuroyTiyanakDefeatImpact(');
    final pixelMount = screen.indexOf('child: SuroyPixelCombatHud(', impactMount);
    expect(impactMount, greaterThanOrEqualTo(0));
    expect(pixelMount, greaterThan(impactMount),
        reason: 'The impact wraps the existing pixel-parity HUD.');
    final oldHudMount = screen.indexOf('return SuroyEndgameHud(');
    expect(pixelMount, greaterThanOrEqualTo(0));
    expect(oldHudMount, greaterThanOrEqualTo(0));
    expect(pixelMount, greaterThan(oldHudMount),
        reason: 'The old helper may remain for now, but the endgame build path '
            'must mount the frozen pixel-parity HUD.');
  });
}
