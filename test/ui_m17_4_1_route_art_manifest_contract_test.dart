import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M17.4.1 bundles all distinct Dula route artwork', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(
      pubspec,
      contains('assets/ui/mockup_graphics/dula_routes/'),
    );

    const names = <String>[
      'online.png',
      'local_wifi.png',
      'ranked.png',
      'unranked.png',
      'direct_match.png',
      'create_match.png',
      'join_match.png',
    ];
    for (final name in names) {
      final asset = File('assets/ui/mockup_graphics/dula_routes/$name');
      expect(asset.existsSync(), isTrue, reason: '$name must be bundled');
      expect(asset.lengthSync(), greaterThan(1000));
    }
  });
}
