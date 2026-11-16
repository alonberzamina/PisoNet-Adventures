import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('Court presentation avoids retired analyzer findings',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source.contains("import 'package:flutter/services.dart';"),isFalse);
    expect(source.contains('..translate(targetX, targetY)'),isFalse);
    expect(source.contains('..scale(zoom)'),isFalse);
    expect(source.contains('..translateByDouble(targetX,targetY,0,1)'),isTrue);
    expect(source.contains('..scaleByDouble(zoom,zoom,zoom,1)'),isTrue);
    expect(source.contains('_panToCurrentHome'),isFalse);
    expect(source.contains('_phaseStep'),isFalse);
    expect(source.contains('exactHexEntryTriggersTrap(moved!,'),isFalse);
  });

  test('analyzer hygiene keeps strict Flutter lint baseline enabled',(){
    final options=File('analysis_options.yaml').readAsStringSync();
    expect(options.contains('package:flutter_lints/flutter.yaml'),isTrue);
    expect(options.contains('prefer_const_constructors: true'),isTrue);
    expect(options.contains('prefer_const_literals_to_create_immutables: true'),isTrue);
  });

  test('legacy source contracts follow the current camera implementation',(){
    final summon=File(
      'test/b2_56_1_summon_camera_lock_confirmation_test.dart',
    ).readAsStringSync();
    expect(summon.contains('target.storage[12]=targetX;'),isTrue);
    expect(summon.contains('target.storage[13]=targetY;'),isTrue);
    expect(summon.contains('translateByDouble'),isFalse);
    expect(summon.contains('scaleByDouble'),isFalse);
    final actionFigure=File(
      'test/b2_39_action_figure_summon_combat_presentation_test.dart',
    ).readAsStringSync();
    expect(actionFigure.contains('_panToAvailableSummonHexes()'),isTrue);
  });
}
