import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const root = 'assets/beings/manananggal_production_atlas';

  test('M13.8B installs four Diego/left Summon PNGs', () {
    const names = <String>[
      'manananggal_left_summon_manifest.png',
      'manananggal_left_summon_emerge.png',
      'manananggal_left_summon_wing_open.png',
      'manananggal_left_summon_settle.png',
    ];

    for (final name in names) {
      final file = File('$root/$name');
      expect(file.existsSync(), isTrue, reason: 'Missing $name');
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(50000));
      expect(bytes.sublist(0,4), <int>[137,80,78,71]);
    }
  });

  test('both owners use semantic Summon routing', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('ManananggalAnimationState.summon=>'));
    expect(source, contains('manananggalSummonPoseName(manananggalProgress)'));
    expect(
      source,
      isNot(contains("ManananggalAnimationState.summon=>_facesRight")),
    );
  });

  test('flicker-free renderer contract remains preserved', () {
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
