import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M22.2 renders Dula route art through normalized PNG assets', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source, isNot(contains('_DulaArtworkClarity')));

    for (final name in const <String>[
      'online.png',
      'local_wifi.png',
      'ranked.png',
      'unranked.png',
      'direct_match.png',
      'create_match.png',
      'join_match.png',
    ]) {
      final path = 'assets/ui/mockup_graphics/dula_routes/$name';
      expect(source, contains(path));
      expect(File(path).existsSync(), isTrue, reason: 'Missing $path');
    }
  });
}