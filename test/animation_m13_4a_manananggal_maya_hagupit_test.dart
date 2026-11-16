import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/manananggal_hagupit_presentation.dart';

void main() {
  const root = 'assets/beings/manananggal_production_atlas';

  test('M13.4A Maya Hagupit standalone PNGs remain installed', () {
    const names = <String>[
      'manananggal_right_hagupit_anticipation.png',
      'manananggal_right_hagupit_sweep_start.png',
      'manananggal_right_hagupit_impact.png',
      'manananggal_right_hagupit_followthrough.png',
      'manananggal_right_hagupit_recovery.png',
      'manananggal_right_hagupit_reset.png',
    ];
    for (final name in names) {
      final file = File('$root/$name');
      expect(file.existsSync(), isTrue, reason: 'Missing $name');
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(50000), reason: '$name looks too small');
      expect(bytes.sublist(0, 4), <int>[137, 80, 78, 71]);
      final width =
          (bytes[16] << 24) | (bytes[17] << 16) | (bytes[18] << 8) | bytes[19];
      final height =
          (bytes[20] << 24) | (bytes[21] << 16) | (bytes[22] << 8) | bytes[23];
      expect(width, 512);
      expect(height, 512);
      expect(bytes[25], 6, reason: '$name must be RGBA');
    }
  });

  test('Maya Hagupit keeps six readable semantic stages', () {
    expect(manananggalHagupitPoseName(.00, facesRight: true), 'hagupit_anticipation');
    expect(manananggalHagupitPoseName(.20, facesRight: true), 'hagupit_sweep_start');
    expect(manananggalHagupitPoseName(.68, facesRight: true), 'hagupit_impact');
    expect(manananggalHagupitPoseName(.78, facesRight: true), 'hagupit_followthrough');
    expect(manananggalHagupitPoseName(.90, facesRight: true), 'hagupit_recovery');
    expect(manananggalHagupitPoseName(.98, facesRight: true), 'hagupit_reset');
  });

  test('M13.4B supersedes M13.4A Diego legacy three-frame expectation', () {
    expect(manananggalHagupitPoseName(.00, facesRight: false), 'hagupit_anticipation');
    expect(manananggalHagupitPoseName(.20, facesRight: false), 'hagupit_sweep_start');
    expect(manananggalHagupitPoseName(.68, facesRight: false), 'hagupit_impact');
    expect(manananggalHagupitPoseName(.78, facesRight: false), 'hagupit_followthrough');
    expect(manananggalHagupitPoseName(.90, facesRight: false), 'hagupit_recovery');
    expect(manananggalHagupitPoseName(.98, facesRight: false), 'hagupit_reset');
  });

  test('renderer routes Hagupit through semantic pose selector', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    expect(source, contains("import 'manananggal_hagupit_presentation.dart';"));
    expect(source, contains('manananggalHagupitPoseName('));
    expect(source, contains('facesRight:_facesRight'));
  });

  test('Hagupit combat timing remains unchanged', () {
    final source = File(
      'lib/features/dula/presentation/manananggal_animation_runtime.dart',
    ).readAsStringSync();
    expect(source, contains('ManananggalAnimationState.hagupit: BeingAnimationContract('));
    expect(source, contains('duration: Duration(milliseconds: 1080)'));
    expect(source, contains('releaseProgress: .40'));
    expect(source, contains('impactProgress: .68'));
  });
}
