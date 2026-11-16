import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final source = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();

  test('UI-M13.2 exposes three unique Angkol Bags and three unique Bisig Devices', () {
    const names = [
      'Angkol Sling Bag',
      'Angkol Field Bag',
      'Angkol Night Hunter',
      'Bisig Brass',
      'Bisig Forest',
      'Bisig Night',
    ];
    for (final name in names) {
      expect(source, contains(name));
    }
    expect(source, isNot(contains("'Bisig Tide':")));
  });

  test('UI-M13.2 uses the existing distinct Night Hunter artwork', () {
    expect(source, contains("'Angkol Night Hunter': 'assets/ui/summoning_devices/angkol_night_hunter.png'"));
    expect(File('assets/ui/summoning_devices/angkol_night_hunter.png').existsSync(), isTrue);
  });

  test('UI-M13.2 retains exactly six selectable cosmetic devices', () {
    expect(source, contains("static const devices = ['Angkol Sling Bag', 'Angkol Field Bag', 'Angkol Night Hunter', 'Bisig Brass', 'Bisig Forest', 'Bisig Night']"));
  });
}
