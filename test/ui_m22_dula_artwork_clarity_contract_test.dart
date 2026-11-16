import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M22.1 uses supplied Dula art without the clarity filter', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source, isNot(contains('_DulaArtworkClarity')));
    expect(source, contains('_dulaRouteArtwork[card.title]'));
    expect(source, contains('_dulaRouteArtwork[artworkKey]'));
    expect(source, contains('cards.length == 2 ? 380 : 285'));

    for (final name in const <String>[
      'online.png',
      'local_wifi.png',
      'ranked.png',
      'unranked.png',
      'direct_match.png',
      'create_match.png',
      'join_match.png',
    ]) {
      expect(
        File('assets/ui/mockup_graphics/dula_routes/$name').existsSync(),
        isTrue,
        reason: 'Missing approved Dula artwork: $name',
      );
    }
  });
}