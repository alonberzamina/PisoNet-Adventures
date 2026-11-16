import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.9 persistent Suroy Battle Tray is composed by the final Suroy HUD', () {
    final chrome = File(
      'lib/features/suroy/presentation/suroy_battle_chrome.dart',
    ).readAsStringSync();

    expect(chrome, contains('class SuroyEndgameHud extends StatefulWidget'));
    expect(
      chrome,
      contains('class _SuroyEndgameHudState extends State<SuroyEndgameHud>'),
    );
    expect(chrome, contains('_SuroyDulaLookBottomHud('));
    expect(chrome, contains('tray: widget.tray'));
    expect(
      chrome,
      contains("key: const Key('m76_16_2_dula_look_bottom_hud')"),
    );
    expect(chrome, contains('CoinArt(coinKey: entry.key)'));
    expect(chrome, isNot(contains("features/dula/")));
  });

  test('M76.16 final HUD integrates objective, commands and Battle Tray', () {
    final chrome = File(
      'lib/features/suroy/presentation/suroy_battle_chrome.dart',
    ).readAsStringSync();
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(chrome, contains('_SuroyDulaLookTopHud('));
    expect(chrome, contains('_SuroyDulaLookBottomHud('));
    expect(chrome, contains('_SuroyBeingActionRing('));
    expect(chrome, contains('_SuroyAttackChoiceRing('));
    expect(chrome, contains('_SuroyObjectiveFloat('));
    expect(chrome, contains("key: const Key('m76_16_pass')"));
    expect(chrome, contains("key: const Key('m76_16_move')"));
    expect(chrome, contains("key: const Key('m76_16_attack')"));
    expect(screen, contains('return SuroyEndgameHud('));
    expect(screen, contains('objective: _endgameHudObjective(currentHex)'));
    expect(screen, contains('tray: _presentedBattleTray'));
    expect(screen, contains('onPass: _endgameCanPass ? _endPlayerPhase : null'));
    expect(
      screen,
      contains(
        'bool get _endgameCanPass =>\n'
        '      _combatTurn.phase == SuroyPveTurnPhase.player',
      ),
    );
    expect(screen, isNot(contains("import '../dula/")));
    expect(screen, isNot(contains("import '../../dula/")));
  });
}
