
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

class _PngInfo {
  const _PngInfo(this.width, this.height);

  final int width;
  final int height;
}

_PngInfo _readPngInfo(String path) {
  final bytes = File(path).readAsBytesSync();
  expect(bytes.length, greaterThan(24), reason: path);

  const signature = <int>[137, 80, 78, 71, 13, 10, 26, 10];
  expect(bytes.sublist(0, 8), signature, reason: '$path is not a PNG');

  final data = ByteData.sublistView(Uint8List.fromList(bytes));
  return _PngInfo(
    data.getUint32(16, Endian.big),
    data.getUint32(20, Endian.big),
  );
}

void main() {
  const atlas = 'assets/beings/kapre_production_atlas';

  final frames = <String>[
    'alert',
    'idle_1',
    'idle_2',
    'idle_3',
    'move_1',
    'move_2',
    'move_3',
    'hampas_1',
    'hampas_2',
    'hampas_3',
    'hampas_4',
    'hampas_5',
    'hampas_6',
    'usok_1',
    'usok_2',
    'usok_3',
    'hit_1',
    'hit_2',
    'hit_3',
    'summon_1',
    'summon_2',
    'summon_3',
    'defeat_1',
    'defeat_2',
    'defeat_3',
    'defeat_4',
    'victory_1',
    'victory_2',
    'victory_3',
    'victory_4',
  ];

  test('M15.10 final Kapre asset set is complete in both directions', () {
    for (final direction in <String>['right', 'left']) {
      for (final frame in frames) {
        final path = '$atlas/kapre_${direction}_$frame.png';
        final file = File(path);

        expect(file.existsSync(), isTrue, reason: path);
        expect(file.lengthSync(), greaterThan(50000), reason: path);

        final info = _readPngInfo(path);
        expect(info.width, 1024, reason: '$path width');
        expect(info.height, 1024, reason: '$path height');
      }
    }
  });

  test('M15.10 final Kapre state enum has no unapproved special state', () {
    final runtime = File(
      'lib/features/dula/presentation/kapre_animation_runtime.dart',
    ).readAsStringSync();

    for (final state in <String>[
      'idle',
      'alert',
      'move',
      'attack1',
      'attack2',
      'hit',
      'summon',
      'defeat',
      'victory',
    ]) {
      expect(runtime, contains(state), reason: state);
    }

    expect(runtime, isNot(contains('KapreAnimationState.special')));
  });

  test('M15.10 final Kapre gameplay attack mapping remains Hampas and Usok only', () {
    final runtime = File(
      'lib/features/dula/presentation/kapre_animation_runtime.dart',
    ).readAsStringSync();

    expect(runtime, contains('kapre_heavy_strike'));
    expect(runtime, contains('kapre_smoke_burst'));

    expect(runtime, isNot(contains('kapre_special')));
    expect(runtime, isNot(contains('kapre_third')));
  });

  test('M15.10 every dedicated Kapre presentation file exists', () {
    for (final path in <String>[
      'lib/features/dula/presentation/kapre_animation_runtime.dart',
      'lib/features/dula/presentation/kapre_hampas_presentation.dart',
      'lib/features/dula/presentation/kapre_usok_presentation.dart',
      'lib/features/dula/presentation/kapre_hit_presentation.dart',
      'lib/features/dula/presentation/kapre_summon_presentation.dart',
      'lib/features/dula/presentation/kapre_defeat_presentation.dart',
      'lib/features/dula/presentation/kapre_victory_presentation.dart',
    ]) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });

  test('M15.10 renderer retains every final Kapre presentation contract', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    for (final contract in <String>[
      'kapreProductionBaseActive',
      'kapreHampasPresentation',
      'kapreUsokPresentation',
      'kapreHitPresentation',
      'kapreSummonPresentation',
      'kapreDefeatPresentation',
      'kapreVictoryPresentation',
    ]) {
      expect(source, contains(contract), reason: contract);
    }
  });

  test('M15.10 stable Kapre image/fallback contract is locked', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains("ValueKey('kapre_production_image')"));
    expect(source, contains('key: kapreProductionImageKey'));
    expect(source, contains('gaplessPlayback: true'));
    expect(source, contains('kapreFallbackFrameAsset'));
    expect(
      source,
      contains("kapre_\${kapreFrameDirection}_idle_1.png"),
    );

    expect(source, isNot(contains("beingBattleAsset('kapre')")));
  });

  test('M15.10 production render branch covers every final Kapre state', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync().replaceAll(RegExp(r'\s+'), '');

    expect(
      source,
      contains(
        'kapreProductionBaseActive||'
        'kapreCleanSummonFrameActive||'
        'kapreHampasPresentation!=null||'
        'kapreUsokPresentation!=null||'
        'kapreHitPresentation!=null||'
        'kapreSummonPresentation!=null||'
        'kapreDefeatPresentation!=null||'
        'kapreVictoryPresentation!=null?Image.asset(',
      ),
    );
  });

  test('M15.10 all Kapre precache protections remain active', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    for (final contract in <String>[
      '_precacheKapreHitFrames',
      '_precacheKapreSummonFrames',
      '_precacheKapreDefeatFrames',
      '_precacheKapreVictoryFrames',
    ]) {
      expect(source, contains(contract), reason: contract);
    }
  });

  test('M15.10 final renderer keeps directional no-double-mirror behavior', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync().replaceAll(RegExp(r'\s+'), '');

    expect(source, contains('kapreCleanSummonFrameActive'));
    expect(source, contains('kapreDefeatPresentation!=null'));
    expect(source, contains('kapreVictoryPresentation!=null'));
  });

  test('M15.10 Hit visibility fix remains intact', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('_kapreHitFramesPrecached'));
    expect(source, contains('_precacheKapreHitFrames();'));
    expect(source, contains('kapreProductionImageKey'));
    expect(source, contains('kapreFallbackFrameAsset'));
  });

  test('M15.10 Summon production replacement remains intact', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreSummonPresentation'));
    expect(source, contains('kapreSummonEffectKey'));
    expect(source, contains('kapreSummonReveal'));
    expect(source, contains("kapreSummonPresentation?.pose ?? 'summon_1'"));
  });

  test('M15.10 Defeat and Victory final-state wiring remains intact', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreDefeatPresentation'));
    expect(source, contains('kapreDefeatEffectKey'));
    expect(source, contains('kapreDefeatOpacity'));
    expect(source, contains('kapreVictoryPresentation'));
    expect(source, contains('kapreVictoryEffectKey'));
  });

  test('M15.10 Manananggal flicker protection remains locked', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
  });
}
