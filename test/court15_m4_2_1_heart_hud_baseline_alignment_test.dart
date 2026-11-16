import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  test('Heart HUD retains host-authoritative Local Dula player attacks',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(
      RegExp(r'LocalDulaSyncActionKind\.attackPlayer').allMatches(source).length,
      greaterThanOrEqualTo(2),
    );
    expect(source,contains('Court15HeartHudVisibility.shouldShow('));
    expect(source,contains('mayaHeartsVisible:Court15HeartHudVisibility.shouldShow('));
    expect(source,contains('diegoHeartsVisible:Court15HeartHudVisibility.shouldShow('));
    expect(source,contains('mayaTargetable:_courtDefinition.usesHexEngagement?false:_mayaTargetable'));
    expect(source,contains('diegoTargetable:_courtDefinition.usesHexEngagement?false:_diegoTargetable'));
  });
}
