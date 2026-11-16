import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/manananggal_hit_presentation.dart';

void main() {
  const root = 'assets/beings/manananggal_production_atlas';

  test('M13.7C installs four Hit PNGs for both owners', () {
    const names = <String>[
      'manananggal_right_hit_brace.png',
      'manananggal_right_hit_recoil.png',
      'manananggal_right_hit_heavy_recoil.png',
      'manananggal_right_hit_recover.png',
      'manananggal_left_hit_brace.png',
      'manananggal_left_hit_recoil.png',
      'manananggal_left_hit_heavy_recoil.png',
      'manananggal_left_hit_recover.png',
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

  test('Maya and Diego share the same four-stage Hit choreography', () {
    const samples = <double>[.10, .34, .60, .88];
    const expected = <String>[
      'hit_brace',
      'hit_recoil',
      'hit_heavy_recoil',
      'hit_recover',
    ];

    for (var i = 0; i < samples.length; i++) {
      expect(
        manananggalHitPoseName(samples[i], facesRight: true),
        expected[i],
      );
      expect(
        manananggalHitPoseName(samples[i], facesRight: false),
        expected[i],
      );
    }
  });

  test('renderer routes Hit through semantic Hit selector', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      contains("import 'manananggal_hit_presentation.dart';"),
    );
    expect(source, contains('manananggalHitPoseName('));
    expect(source, contains('facesRight:_facesRight'));
  });

  test('existing Manananggal hit effect remains wired', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('manananggalHitEffectKey'));
    expect(
      source,
      contains('assets/beings/manananggal_production_fx/hit_fx.png'),
    );
  });
}
