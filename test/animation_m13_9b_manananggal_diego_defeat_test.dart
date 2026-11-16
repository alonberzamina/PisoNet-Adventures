import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const root = 'assets/beings/manananggal_production_atlas';

  test('M13.9B installs four Diego/left Defeat PNGs', () {
    const names = <String>[
      'manananggal_left_defeat_stagger.png',
      'manananggal_left_defeat_fold.png',
      'manananggal_left_defeat_descend.png',
      'manananggal_left_defeat_defeated.png',
    ];

    for (final name in names) {
      final file = File('$root/$name');
      expect(file.existsSync(), isTrue, reason: 'Missing $name');
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(50000));
      expect(bytes.sublist(0,4), <int>[137,80,78,71]);
    }
  });

  test('both owners use semantic Defeat routing', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('ManananggalAnimationState.defeat=>'));
    expect(source, contains('manananggalDefeatPoseName(manananggalProgress)'));
    expect(
      source,
      isNot(contains("ManananggalAnimationState.defeat=>_facesRight")),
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
