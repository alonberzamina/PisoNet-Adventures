import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.39 includes six Being battle action-figure assets', () {
    for (final id in <String>[
      'aswang',
      'tikbalang',
      'kapre',
      'manananggal',
      'duwende',
      'sirena',
    ]) {
      expect(File('assets/beings/$id.png').existsSync(), isTrue, reason: id);
    }
  });

  test('B2.39 locks Coin Action Ring and Home-only summon placement', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source, contains('class _CoinActionRing'));
    expect(source, contains('onLongPressCoin:_openCoinActionRing'));
    // B2.90: Coin Action Ring supports Being, Power, reactive, and deployed states.
    expect(
      source,
      contains(
        "label:isBeing?'SUMMON':(isPower?'ACTIVATE':(isReactiveOnly?'REACTIVE':'DEPLOY'))",
      ),
    );
    expect(source, contains('globalHex~/6!=_currentHomeZone'));
    expect(source, contains('_panToAvailableSummonHexes()'));
    // B2.42.2+: summon placement is Court-driven; no routine confirmation banner.
    expect(source, isNot(contains('HEX SELECTED · TAP AGAIN TO CONFIRM')));
    expect(source, contains('_pendingSummonHex!=globalHex'));
    expect(source, contains('match.summonSelectedCoin()'));
    // COMBAT-M13.1: one coin can create multiple figures. Every spawned figure
    // must use its authoritative domain hex instead of sharing the tapped hex.
    expect(
      source,
      contains(
        'final authoritativeHex=match.exactHexByBeingInstance[being.instanceId]',
      ),
    );
    expect(
      source,
      contains('_beingHexByInstance[being.instanceId]=authoritativeHex'),
    );
  });

  test('B2.39 deployed Beings use action figures, ownership, HP and feedback', () {
    final figure = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    expect(figure, contains("'assets/beings/\$beingId.png'"));
    expect(figure, contains("widget.ownerId == 'player_a'"));
    expect(figure, contains('Matrix4.diagonal3Values('));
    // AF-M2.5 / ANIMATION-M3: constructed directional atlases must not be
    // mirrored again. Tiyanak and Aswang now both use constructed directions.
    expect(
      figure,
      contains('usesTiyanakFrames||usesAswangFrames||isDuwende||isSirena'),
    );
    expect(figure, contains('AnimatedFractionallySizedBox'));
    expect(figure, isNot(contains("'-\$_damage'")));
    final court = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(court, contains('floatingDamageByInstance'));
    expect(court, contains("Text('-\${entry.value}'"));
    expect(figure, contains('_attackShift'));
    expect(figure, contains('_recoilShift'));
  });
}
