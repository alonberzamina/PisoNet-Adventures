import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('B2.93 summon pan uses actual viewport fit on phone landscape',(){
    final section=source
        .split('void _panToAvailableSummonHexes()').last
        .split('void _panToAvailableTrapHexes()').first;
    expect(section.contains('if (available.isEmpty || match==null) return;'),isTrue);
    expect(section.contains('_smallCourtViewport'),isFalse);
    expect(section.contains('SummonCameraFraming.targetTranslationX('),isTrue);
  });

  test('B2.93 captures and clamps Maya and Diego Home framing',(){
    expect(source.contains('final summonHomeZone=match.homeZoneIndexFor(match.currentPlayerId);'),isTrue);
    expect(source.contains('mesh.centers[globalHex%6].dx'),isTrue);
    expect(source.contains('homeCenterX:homeCenterX'),isTrue);
  });

  test('B2.93 preserves zoom matrix and vertical camera position',(){
    expect(source.contains('final target=current.clone();'),isTrue);
    expect(source.contains('target.storage[12]=targetX;'),isTrue);
    expect(source.contains('target.storage[13]=targetY;'),isTrue);
    expect(source.contains('duration:const Duration(milliseconds:400)'),isTrue);
  });
}
