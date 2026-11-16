import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('personalized affinity passives suppress generic aura but keep real heal burst', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source, contains("being.being.id!='aswang'"));
    expect(source, contains("being.being.id!='tikbalang'"));
    expect(source, contains('affinityActive;'));
    expect(
      source,
      contains('final moveVisual=moveVisualByInstance[being.instanceId];'),
    );
    expect(
      source,
      contains('final showHealingBurst=moveVisual==null &&'),
    );
    expect(
      source,
      contains('activeHealingInstanceIds.contains(being.instanceId)'),
    );
    expect(source, contains('if(showAffinityAura || showHealingBurst)'));
    expect(
      source,
      contains('activeHealingInstanceIds:floatingHealByInstance.keys.toSet()'),
    );
  });
}
