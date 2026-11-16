import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('timer and pause remain adjacent in centered match state', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    final hudStart = source.indexOf('class _GameplayStatusBar extends StatelessWidget');
    expect(hudStart, greaterThanOrEqualTo(0));

    final nextClass = source.indexOf('\nclass ', hudStart + 1);
    final hud = source.substring(
      hudStart,
      nextClass > hudStart ? nextClass : source.length,
    );

    final timer = hud.indexOf('seconds~/60');
    final pauseButton = hud.indexOf('child:TextButton(', timer);
    final pauseHandler = hud.indexOf('onPressed:onPause', pauseButton);

    expect(timer, greaterThanOrEqualTo(0));
    expect(pauseButton, greaterThan(timer));
    expect(pauseHandler, greaterThan(pauseButton));

    // Preserve the approved compact center-state adjacency.
    expect(pauseHandler - timer, lessThan(2500));
  });
}