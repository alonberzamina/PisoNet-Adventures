import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.16.8.3 keeps the Davao-only live adapter retired while preserving five Suroy actions', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(screen, contains('Widget _buildSuroyEndgameHud('));
    expect(
      screen,
      contains('_buildSuroyEndgameHud(current, centers, radius)'),
    );
    expect(screen, contains('return SuroyEndgameHud('));
    // The retired Davao-only adapter must stay gone. The final Suroy
    // endgame is allowed to own its established five-action counter.
    expect(screen, isNot(contains('_davaoLiveActionsRemaining')));
    expect(screen, contains('int _endgameActionsRemaining = 5;'));
    expect(screen, isNot(contains('DAVAO LIVE')));
  });
}
