import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/manananggal_defeat_presentation.dart';

void main() {
  const root = 'assets/beings/manananggal_production_atlas';

  test('M13.9A installs four Maya/right Defeat PNGs', () {
    const names = <String>[
      'manananggal_right_defeat_stagger.png',
      'manananggal_right_defeat_fold.png',
      'manananggal_right_defeat_descend.png',
      'manananggal_right_defeat_defeated.png',
    ];
    for (final name in names) {
      expect(File('$root/$name').existsSync(), isTrue, reason: 'Missing $name');
    }
  });

  test('Defeat choreography remains stagger -> fold -> descend -> defeated', () {
    expect(manananggalDefeatPoseName(.10), 'defeat_stagger');
    expect(manananggalDefeatPoseName(.34), 'defeat_fold');
    expect(manananggalDefeatPoseName(.62), 'defeat_descend');
    expect(manananggalDefeatPoseName(.90), 'defeat_defeated');
  });

  test('renderer routes semantic Defeat for both owners after M13.9B', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      contains("import 'manananggal_defeat_presentation.dart';"),
    );
    expect(source, contains('manananggalDefeatPoseName('));
    expect(
      source,
      isNot(contains("ManananggalAnimationState.defeat=>_facesRight")),
    );
  });

  test('flicker-free and prior semantic animation contracts remain intact', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
    expect(source, contains('manananggalMovePoseKey'));
    expect(source, contains('gaplessPlayback:usesTiyanakFrames||isManananggal'));
    expect(source, contains('manananggalSummonPoseName('));
    expect(source, contains('manananggalHitPoseName('));
    expect(source, contains('manananggalPagaspasPoseName('));
    expect(source, contains('manananggalHagupitPoseName('));
    expect(source, contains('manananggalDagitPoseName('));
  });
}
