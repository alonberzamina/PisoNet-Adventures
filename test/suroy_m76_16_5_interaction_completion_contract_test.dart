import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.16.5 routes endgame feedback into Nanai instead of SnackBar', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final hud = File(
      'lib/features/suroy/pixel_parity/presentation/dula_combat_hud_parity.dart',
    ).readAsStringSync();

    expect(screen, contains('if (_isEndgameCombat) {'));
    expect(screen, contains('_pixelFeedbackMessage = message;'));
    expect(screen, contains('_pixelFeedbackSerial++;'));
    expect(screen, contains('feedbackSerial: _pixelFeedbackSerial'));
    expect(screen, contains('feedbackMessage: _pixelFeedbackMessage'));
    expect(hud, contains('widget.feedbackSerial != oldWidget.feedbackSerial'));
    expect(hud, contains('_message = widget.feedbackMessage'));
    expect(hud, contains('_NanaiPortrait'));
    expect(hud, contains('_NanaiMessageBubble'));
  });

  test('M76.16.5 copied court no longer uses preview attack', () {
    final source = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();

    expect(source, isNot(contains('void _previewAttack(')));
    expect(source, contains('Future<void> _chooseAttack(BeingAttack attack)'));
    expect(source, contains('Future<void> _resolveAttackOn('));
    expect(source, contains('onAttackChosen: _chooseAttack'));
    expect(source, contains('onAttackTarget: _resolveAttackOn'));
    expect(source, contains('pendingAttack: _pendingAttack'));
    expect(source, contains('widget.controls.onAttackRequested!'));
  });

  test('M76.16.5 summon signal is event-driven, not permanent per rebuild', () {
    final source = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();

    expect(source, contains('final Set<String> _pendingSummonIds'));
    expect(source, contains('_scheduleSummonClear()'));
    expect(
      source,
      contains(
        'newlySummonedInstanceIds: '
        'Set<String>.unmodifiable(_pendingSummonIds)',
      ),
    );
    expect(
      source,
      isNot(
        contains(
          'for (final being in widget.beings) '
          'if (being.summonOnMount) being.instanceId',
        ),
      ),
    );
  });

  test('M76.16.5 maps copied Dula attack IDs to Suroy runtime handlers', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    for (final attackId in <String>[
      'aswang_claw',
      'aswang_pounce',
      'aswang_balat_kayo',
      'tikbalang_wild_kick',
      'tikbalang_lost_trail',
      'tikbalang_branch_throw',
      'manananggal_talon_slash',
      'manananggal_viscera_lash',
      'manananggal_pagaspas',
      'duwende_stone_toss',
      'duwende_earth_ripple',
      'duwende_tabi_tabi_po',
      'sirena_claw',
      'sirena_water_lash',
      'sirena_luring_song',
      'tiyanak_kagat',
      'tiyanak_tae_throw',
      'tiyanak_cry',
      'kapre_heavy_strike',
      'kapre_smoke_burst',
    ]) {
      expect(source, contains("case '$attackId':"));
    }
  });

  test('M76.16.5 remains Suroy-owned and does not import live Dula', () {
    for (final path in <String>[
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
      'lib/features/suroy/pixel_parity/presentation/dula_combat_hud_parity.dart',
      'lib/features/suroy/pixel_parity/presentation/dula_court_presentation_parity.dart',
    ]) {
      final source = File(path).readAsStringSync();
      expect(source, isNot(contains('features/dula/')));
    }
  });
}
