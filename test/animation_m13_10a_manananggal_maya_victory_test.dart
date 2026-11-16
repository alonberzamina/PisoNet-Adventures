import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/manananggal_victory_presentation.dart';

void main() {
  const root = 'assets/beings/manananggal_production_atlas';

  test('M13.10A installs four Maya/right Victory semantic PNGs', () {
    const names = <String>[
      'manananggal_right_victory_rise.png',
      'manananggal_right_victory_wing_spread.png',
      'manananggal_right_victory_triumph.png',
      'manananggal_right_victory_settle.png',
    ];
    for (final name in names) {
      expect(File('$root/$name').existsSync(), isTrue, reason: 'Missing $name');
    }
  });

  test('Victory choreography remains rise -> wing_spread -> triumph -> settle', () {
    expect(sampleManananggalVictoryPresentation(.10).pose, 'victory_rise');
    expect(sampleManananggalVictoryPresentation(.34).pose, 'victory_wing_spread');
    expect(sampleManananggalVictoryPresentation(.62).pose, 'victory_triumph');
    expect(sampleManananggalVictoryPresentation(.90).pose, 'victory_settle');
  });

  test('renderer routes semantic Victory for both owners after M13.10B', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      contains("import 'manananggal_victory_presentation.dart';"),
    );
    expect(source, contains('sampleManananggalVictoryPresentation('));
    expect(
      source,
      isNot(contains("ManananggalAnimationState.victory=>_facesRight")),
    );
  });

  test('flicker-free contract remains intact', () {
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
