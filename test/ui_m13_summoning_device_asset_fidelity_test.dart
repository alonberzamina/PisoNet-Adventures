import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final source = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();
  final pubspec = File('pubspec.yaml').readAsStringSync();
  const mapping = {
    'Angkol Sling Bag': 'assets/ui/summoning_devices/angkol_heirloom.png',
    'Angkol Field Bag': 'assets/ui/summoning_devices/angkol_balete_guardian.png',
    'Angkol Night Hunter': 'assets/ui/summoning_devices/angkol_night_hunter.png',
    'Bisig Brass': 'assets/ui/gauntlets/tribal_gilded.png',
    'Bisig Forest': 'assets/ui/gauntlets/tribal_woven.png',
    'Bisig Night': 'assets/ui/gauntlets/tribal_steel.png',
  };

  test('UI-M13 maps every current cosmetic device to existing approved artwork', () {
    for (final entry in mapping.entries) {
      expect(source, contains("'${entry.key}': '${entry.value}'"));
      expect(File(entry.value).existsSync(), isTrue, reason: 'Missing ${entry.value}');
    }
  });

  test('UI-M13 keeps device asset directories registered once in pubspec', () {
    expect(pubspec, contains('- assets/ui/gauntlets/'));
    expect(pubspec, contains('- assets/ui/summoning_devices/'));
  });

  test('UI-M13 uses artwork in active preview and selection cards with fallback', () {
    expect(source, contains('class _SummoningDeviceArtwork'));
    expect(source, contains('Image.asset(path'));
    expect(source, contains('errorBuilder:'));
    expect(source, contains('_SummoningDeviceArtwork(name: state.equippedSummoningDevice'));
    expect(source, contains('_SummoningDeviceArtwork(name: selected'));
    expect(source, contains('_SummoningDeviceArtwork(name: name'));
  });

  test('UI-M13 preserves the cosmetic-only gameplay contract', () {
    expect(source, contains('COSMETIC ONLY · NO GAMEPLAY EFFECT'));
    expect(source, contains('Devices never change ALN, Coin legality, tray capacity, rank, or gameplay.'));
  });
}
