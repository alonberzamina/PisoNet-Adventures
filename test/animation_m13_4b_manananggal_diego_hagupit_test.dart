import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/manananggal_hagupit_presentation.dart';

void main() {
  const root = 'assets/beings/manananggal_production_atlas';

  test('M13.4B installs six standalone Diego Hagupit PNGs', () {
    const names = <String>[
      'manananggal_left_hagupit_anticipation.png',
      'manananggal_left_hagupit_sweep_start.png',
      'manananggal_left_hagupit_impact.png',
      'manananggal_left_hagupit_followthrough.png',
      'manananggal_left_hagupit_recovery.png',
      'manananggal_left_hagupit_reset.png',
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

  test('Maya and Diego share the same six-stage Hagupit choreography', () {
    const samples = <double>[.00, .20, .68, .78, .90, .98];
    const expected = <String>[
      'hagupit_anticipation',
      'hagupit_sweep_start',
      'hagupit_impact',
      'hagupit_followthrough',
      'hagupit_recovery',
      'hagupit_reset',
    ];

    for (var i = 0; i < samples.length; i++) {
      expect(
        manananggalHagupitPoseName(samples[i], facesRight: true),
        expected[i],
      );
      expect(
        manananggalHagupitPoseName(samples[i], facesRight: false),
        expected[i],
      );
    }
  });

  test('renderer still routes Hagupit through semantic pose selector', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    expect(
      source,
      contains("import 'manananggal_hagupit_presentation.dart';"),
    );
    expect(source, contains('manananggalHagupitPoseName('));
    expect(source, contains('facesRight:_facesRight'));
  });

  test('Hagupit combat timing remains unchanged', () {
    final source = File(
      'lib/features/dula/presentation/manananggal_animation_runtime.dart',
    ).readAsStringSync();
    expect(
      source,
      contains('ManananggalAnimationState.hagupit: BeingAnimationContract('),
    );
    expect(source, contains('duration: Duration(milliseconds: 1080)'));
    expect(source, contains('releaseProgress: .40'));
    expect(source, contains('impactProgress: .68'));
  });

  test('M13.4B does not remove Maya Hagupit artwork', () {
    const names = <String>[
      'manananggal_right_hagupit_anticipation.png',
      'manananggal_right_hagupit_sweep_start.png',
      'manananggal_right_hagupit_impact.png',
      'manananggal_right_hagupit_followthrough.png',
      'manananggal_right_hagupit_recovery.png',
      'manananggal_right_hagupit_reset.png',
    ];
    for (final name in names) {
      expect(File('$root/$name').existsSync(), isTrue, reason: 'Missing $name');
    }
  });
}
