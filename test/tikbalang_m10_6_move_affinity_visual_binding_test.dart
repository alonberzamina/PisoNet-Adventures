import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('TIKBALANG-M10.6 hides hex-anchored affinity FX during movement', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('final moveVisual=moveVisualByInstance[being.instanceId];'),
    );
    expect(
      source,
      contains("final showAffinityAura=moveVisual==null &&"),
    );
    expect(
      source,
      contains("being.being.id!='tikbalang'"),
    );
    expect(
      source,
      contains("final showHealingBurst=moveVisual==null &&"),
    );
    expect(
      source,
      contains('activeHealingInstanceIds.contains(being.instanceId)'),
    );
  });

  test('TIKBALANG-M10.6 movement origin uses captured fromHex', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source, contains('final sourceZone=moveVisual.fromHex~/6;'));
    expect(source, contains('final sourceLocal=moveVisual.fromHex%6;'));
    expect(source, contains('sourceMesh.centers[sourceLocal]'));
  });
}
