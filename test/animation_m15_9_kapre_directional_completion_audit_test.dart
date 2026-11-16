
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';

class PngInfo {
  const PngInfo(this.width, this.height);
  final int width;
  final int height;
}

PngInfo readPngInfo(String path) {
  final bytes = File(path).readAsBytesSync();
  expect(bytes.length, greaterThan(24), reason: path);
  const sig = <int>[137,80,78,71,13,10,26,10];
  expect(bytes.sublist(0,8), sig, reason: '$path is not PNG');
  final data = ByteData.sublistView(Uint8List.fromList(bytes));
  return PngInfo(
    data.getUint32(16, Endian.big),
    data.getUint32(20, Endian.big),
  );
}

void main() {
  const atlas = 'assets/beings/kapre_production_atlas';
  final frames = <String>[
    'alert',
    'idle_1','idle_2','idle_3',
    'move_1','move_2','move_3',
    'hampas_1','hampas_2','hampas_3','hampas_4','hampas_5','hampas_6',
    'usok_1','usok_2','usok_3',
    'hit_1','hit_2','hit_3',
    'summon_1','summon_2','summon_3',
    'defeat_1','defeat_2','defeat_3','defeat_4',
    'victory_1','victory_2','victory_3','victory_4',
  ];

  test('M15.9 all Kapre production frames exist both directions', () {
    for (final direction in ['right','left']) {
      for (final frame in frames) {
        final path = '$atlas/kapre_${direction}_$frame.png';
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: path);
        expect(file.lengthSync(), greaterThan(50000), reason: path);
      }
    }
  });

  test('M15.9 all Kapre production frames use 1024x1024 canvas', () {
    for (final direction in ['right','left']) {
      for (final frame in frames) {
        final path = '$atlas/kapre_${direction}_$frame.png';
        final info = readPngInfo(path);
        expect(info.width, 1024, reason: '$path width');
        expect(info.height, 1024, reason: '$path height');
      }
    }
  });

  test('M15.9 renderer keeps stable production key and fallback', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains("ValueKey('kapre_production_image')"));
    expect(source, contains('key: kapreProductionImageKey'));
    expect(source, contains('gaplessPlayback: true'));
    expect(source, contains('kapreFallbackFrameAsset'));
    expect(source, contains("kapre_\${kapreFrameDirection}_idle_1.png"));
  });

  test('M15.9 all dedicated Kapre states remain wired', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    for (final contract in <String>[
      'kapreHampasPresentation',
      'kapreUsokPresentation',
      'kapreHitPresentation',
      'kapreSummonPresentation',
      'kapreDefeatPresentation',
      'kapreVictoryPresentation',
      '_precacheKapreHitFrames',
      '_precacheKapreSummonFrames',
      '_precacheKapreDefeatFrames',
      '_precacheKapreVictoryFrames',
    ]) {
      expect(source, contains(contract), reason: contract);
    }
  });

  test('M15.9 production branch covers every Kapre production state', () {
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

  test('M15.9 Kapre still has only Hampas and Usok gameplay attacks', () {
    final runtime = File(
      'lib/features/dula/presentation/kapre_animation_runtime.dart',
    ).readAsStringSync();

    expect(runtime, contains('kapre_heavy_strike'));
    expect(runtime, contains('kapre_smoke_burst'));
    expect(runtime, isNot(contains('KapreAnimationState.special')));
  });

  test('M15.9 no generic Kapre fallback regression', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, isNot(contains("beingBattleAsset('kapre')")));
    expect(source, contains('kapreFallbackFrameAsset'));
  });

  test('M15.9 Manananggal flicker protection stays locked', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
  });
}
