
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M16.1 Aswang runtime file exists', () {
    expect(
      File(
        'lib/features/dula/presentation/aswang_animation_runtime.dart',
      ).existsSync(),
      isTrue,
    );
  });

  test('M16.1 Aswang renderer exposes all baseline states', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    for (final contract in <String>[
      'AswangAnimationState.idle',
      'AswangAnimationState.alert',
      'AswangAnimationState.move',
      'AswangAnimationState.kalmot',
      'AswangAnimationState.tikTik',
      'AswangAnimationState.hit',
      'AswangAnimationState.summon',
      'AswangAnimationState.defeat',
      'AswangAnimationState.victory',
    ]) {
      expect(source, contains(contract), reason: contract);
    }
  });

  test('M16.1 Aswang gameplay attack mapping remains Kalmot and Tik-Tik', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains("widget.attackId=='aswang_claw'"));
    expect(source, contains("widget.attackId=='aswang_pounce'"));
  });

  test('M16.1 Aswang attack durations remain connected to runtime contracts', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        "widget.beingId=='aswang' && widget.attackId=='aswang_pounce'",
      ),
    );
    expect(
      source,
      contains(
        'aswangAnimationContracts[AswangAnimationState.tikTik]!.duration',
      ),
    );
  });

  test('M16.1 current Aswang atlas renderer remains active', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('final usesAswangFrames=isAswang;'));
    expect(source, contains('final aswangFrameIndex=switch(aswangState)'));
    expect(source, contains('final aswangFrameDirection=_facesRight'));
    expect(source, contains('assets/beings/aswang_atlas/'));
    expect(source, contains('aswangFrameAsset'));
  });

  test('M16.1 current Aswang frame map covers baseline states', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    for (final contract in <String>[
      'AswangAnimationState.idle=>',
      'AswangAnimationState.alert=>',
      'AswangAnimationState.move=>',
      'AswangAnimationState.kalmot=>',
      'AswangAnimationState.tikTik=>',
      'AswangAnimationState.hit=>',
      'AswangAnimationState.defeat=>',
      'AswangAnimationState.summon=>',
      'AswangAnimationState.victory=>',
    ]) {
      expect(source, contains(contract), reason: contract);
    }
  });

  test('M16.1 Aswang Kalmot and Tik-Tik effects remain wired', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('aswangKalmotEffectKey'));
    expect(source, contains('_AswangKalmotPainter'));
    expect(source, contains('aswangTikTikEffectKey'));
    expect(source, contains('_AswangTikTikPainter'));
  });

  test('M16.1 Aswang Balat-Kayo visual route remains preserved', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('widget.balatKayoActive'));
    expect(source, contains('balatKayoAsset'));
  });

  test('M16.1 Aswang directional rendering remains right/left owner based', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains("final aswangFrameDirection=_facesRight?'right':'left';"));
  });

  test('M16.1 Aswang gapless image playback remains enabled', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('gaplessPlayback:true'));
  });

  test('M16.1 protects Manananggal flicker contract during Aswang work', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
  });
}
