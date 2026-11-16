
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M2.1.5 B2.53 test no longer requires exactly three red orbs', () {
    final source =
        File('test/b2_53_hud_day_night_redesign_test.dart').readAsStringSync();

    expect(
      source,
      isNot(
        contains(
          'B2.53 uses three red turn orbs above five blue ALLAN orbs at identical size',
        ),
      ),
    );

    expect(
      source,
      contains(
        'B2.53 uses dynamic red turn orbs above five blue ALN orbs at identical size',
      ),
    );
  });

  test('M2.1.5 production HUD carries dynamic max action contract', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    expect(
      compact,
      contains('maxActions:_liveMatch?.maxActionsPerTurn??3,'),
    );
    expect(
      compact,
      contains(
        'actions:_displayActions'
        '.clamp(0,_liveMatch?.maxActionsPerTurn??3)'
        '.toInt(),',
      ),
    );
  });
}
