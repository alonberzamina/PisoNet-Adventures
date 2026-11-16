import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M17.4.2 keeps independent mockup asset directories', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    const required = <String>[
      'assets/ui/mockup_graphics/dula_routes/',
      'assets/ui/mockup_graphics/dula_ai/',
      'assets/ui/mockup_graphics/home/',
      'assets/ui/mockup_graphics/play/',
    ];
    for (final path in required) {
      expect(pubspec, contains(path));
      expect(path.allMatches(pubspec).length, 1, reason: '$path duplicated');
    }
    expect(pubspec, isNot(contains('dula_routes/dula_ai/')));
    expect(pubspec, isNot(contains('dula_routes/home/')));
    expect(pubspec, isNot(contains('dula_routes/play/')));
  });

  test('critical artwork directories and AI images exist', () {
    expect(
      File('assets/ui/mockup_graphics/dula_ai/maya_opponent.png').existsSync(),
      isTrue,
    );
    expect(
      File('assets/ui/mockup_graphics/dula_ai/diego_opponent.png').existsSync(),
      isTrue,
    );
    expect(
      File('assets/ui/mockup_graphics/dula_routes/online.png').existsSync(),
      isTrue,
    );
  });
}
