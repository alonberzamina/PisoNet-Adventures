import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M17.4 maps every approved Dula route to distinct artwork', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();
    const files = <String>[
      'online.png',
      'local_wifi.png',
      'ranked.png',
      'unranked.png',
      'direct_match.png',
      'create_match.png',
      'join_match.png',
    ];
    for (final name in files) {
      expect(source, contains('dula_routes/$name'));
      expect(
        File('assets/ui/mockup_graphics/dula_routes/$name').existsSync(),
        isTrue,
      );
    }
    expect(source, contains("'MATCHMAKING ASSIGNED'"));
    expect(source, contains("'COURT NOT SELECTED'"));
    expect(source, contains('mainAxisExtent: spec.isLandscape ? (cards.length == 2 ? 380 : 285) : 300'));
  });
}

