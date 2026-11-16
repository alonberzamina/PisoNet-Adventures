import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M12.3.2 explicitly registers Manananggal production asset folders', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(
      pubspec,
      contains('assets/beings/manananggal_production_atlas/'),
    );
    expect(
      pubspec,
      contains('assets/beings/manananggal_production_fx/'),
    );
  });

  test('production atlas and FX files exist on disk', () {
    for (final path in <String>[
      'assets/beings/manananggal_production_atlas/manananggal_right_idle_1.png',
      'assets/beings/manananggal_production_atlas/manananggal_left_idle_1.png',
      'assets/beings/manananggal_production_atlas/manananggal_lower_idle_1.png',
      'assets/beings/manananggal_production_fx/dagit_fx.png',
      'assets/beings/manananggal_production_fx/hagupit_fx.png',
      'assets/beings/manananggal_production_fx/pagaspas_fx.png',
      'assets/beings/manananggal_production_fx/hit_fx.png',
    ]) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });

  test('live renderer points to production atlas and FX', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    expect(source, contains('manananggal_production_atlas'));
    expect(source, contains('manananggal_production_fx/dagit_fx.png'));
    expect(source, contains('manananggal_production_fx/hagupit_fx.png'));
    expect(source, contains('manananggal_production_fx/pagaspas_fx.png'));
    expect(source, contains('manananggal_production_fx/hit_fx.png'));
  });
}
