import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/manananggal_summon_presentation.dart';

void main() {
  const root = 'assets/beings/manananggal_production_atlas';

  test('M13.8A installs four Maya/right Summon PNGs', () {
    const names = <String>[
      'manananggal_right_summon_manifest.png',
      'manananggal_right_summon_emerge.png',
      'manananggal_right_summon_wing_open.png',
      'manananggal_right_summon_settle.png',
    ];
    for (final name in names) {
      final file = File('$root/$name');
      expect(file.existsSync(), isTrue, reason: 'Missing $name');
    }
  });

  test('Summon choreography remains manifest -> emerge -> wing_open -> settle', () {
    expect(manananggalSummonPoseName(.10), 'summon_manifest');
    expect(manananggalSummonPoseName(.36), 'summon_emerge');
    expect(manananggalSummonPoseName(.62), 'summon_wing_open');
    expect(manananggalSummonPoseName(.90), 'summon_settle');
  });

  test('renderer routes semantic Summon for both owners after M13.8B', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      contains("import 'manananggal_summon_presentation.dart';"),
    );
    expect(source, contains('manananggalSummonPoseName('));
    expect(
      source,
      isNot(contains("ManananggalAnimationState.summon=>_facesRight")),
    );
  });

  test('flicker-free frame policy remains intact', () {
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
