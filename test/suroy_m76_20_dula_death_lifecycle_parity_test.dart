import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.20 copies Dula 1550ms defeated presentation retention', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();

    expect(court, contains('_defeatedPresentation'));
    expect(court, contains('_defeatedPresentationTimers'));
    expect(court, contains('Timer(const Duration(milliseconds: 1550)'));
  });

  test('M76.20 defeated GABA presentation is hp zero and non-controllable', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();

    expect(court, contains('hp: 0,'));
    expect(court, contains('playerControllable: false,'));
    expect(court, contains('summonOnMount: false,'));
    expect(court, contains('recoilPulse: oldVisual.recoilPulse + 1,'));
  });

  test('M76.20 live GABA presentation remains activeEnemies', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(screen, contains('for (final enemy in _pveState.activeEnemies)'));
    expect(
      screen,
      isNot(contains(
        'for (final enemy in _pveState.enemies.values)\n'
        '                SuroyPixelCourtVisualBeing(',
      )),
    );
  });

  test('M76.20 transient death presentation preserves GABA identity', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();

    expect(court, contains('for (final being in _presentationVisuals)'));
    expect(court, contains('if (being.gabaManifestation) being.instanceId'));
  });
}
