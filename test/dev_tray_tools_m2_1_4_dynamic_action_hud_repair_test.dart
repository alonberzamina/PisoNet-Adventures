
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M2.1.4 live HUD reads controller max actions directly', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    expect(
      compact,
      contains(
        'actions:_displayActions'
        '.clamp(0,_liveMatch?.maxActionsPerTurn??3)'
        '.toInt(),',
      ),
    );

    expect(
      compact,
      contains(
        'maxActions:_liveMatch?.maxActionsPerTurn??3,',
      ),
    );
  });

  test('M2.1.4 removes first live HUD hard cap of three', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    expect(
      compact,
      isNot(
        contains(
          'actions:_displayActions.clamp(0,3).toInt(),'
          'maxActions:3,',
        ),
      ),
    );
  });

  test('M2.1 controller remains action authority', () {
    final source = File(
      'lib/features/dula/domain/dula_match_controller.dart',
    ).readAsStringSync();

    expect(source, contains('int get maxActionsPerTurn'));
    expect(
      source,
      contains('effectiveRuntimeRules?.maxActionsPerTurn'),
    );
  });
}

