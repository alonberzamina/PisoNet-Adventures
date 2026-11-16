import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const root = 'assets/beings/manananggal_production_atlas';

  test('M13.10B installs four Diego/left Victory PNGs', () {
    const names = <String>[
      'manananggal_left_victory_rise.png',
      'manananggal_left_victory_wing_spread.png',
      'manananggal_left_victory_triumph.png',
      'manananggal_left_victory_settle.png',
    ];

    for (final name in names) {
      final file = File('$root/$name');
      expect(file.existsSync(), isTrue, reason: 'Missing $name');
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(50000));
      expect(bytes.sublist(0,4), <int>[137,80,78,71]);
    }
  });

  test('both owners use semantic Victory routing', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('ManananggalAnimationState.victory=>'));
    expect(source, contains('sampleManananggalVictoryPresentation(manananggalProgress).pose'));
    expect(
      source,
      isNot(contains("ManananggalAnimationState.victory=>_facesRight")),
    );
  });

  test('Victory motion presentation applies to both directions', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('final manananggalVictoryPresentation='));
    expect(
      source,
      isNot(contains(
        'manananggalState==ManananggalAnimationState.victory &&\n                    _facesRight',
      )),
    );
  });

  test('flicker-free renderer remains preserved', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
    expect(source, contains('manananggalMovePoseKey'));
    expect(source, contains('gaplessPlayback:usesTiyanakFrames||isManananggal'));
  });
}
