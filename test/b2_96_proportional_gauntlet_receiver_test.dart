import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/gauntlet_receiver_layout.dart';

void main(){
  test('B2.96 gauntlet scales continuously across reported viewports',(){
    final small=GauntletReceiverLayout.forViewport(
      viewportWidth:888,
      viewportHeight:372,
    );
    final medium=GauntletReceiverLayout.forViewport(
      viewportWidth:951,
      viewportHeight:595,
    );
    final large=GauntletReceiverLayout.forViewport(
      viewportWidth:1414,
      viewportHeight:877,
    );
    expect(small.visualHeight,closeTo(120.96,.01));
    expect(medium.visualHeight,closeTo(211.344,.01));
    expect(large.visualHeight,360);
    expect(small.visualHeight,lessThan(medium.visualHeight));
    expect(medium.visualHeight,lessThan(large.visualHeight));
  });

  test('B2.99 tablet summoning devices grow beyond the former phone cap',(){
    final tablet=GauntletReceiverLayout.forViewport(
      viewportWidth:1414,
      viewportHeight:877,
    );
    expect(tablet.visualHeight,360);
    expect(tablet.visualWidth,180);
    expect(tablet.visualHeight,greaterThan(270));
    expect(tablet.visualWidth,greaterThan(130));
  });

  test('B2.96 touch target remains safe without enlarging small art',(){
    final small=GauntletReceiverLayout.forViewport(
      viewportWidth:888,
      viewportHeight:372,
    );
    expect(small.visualWidth,closeTo(70.1568,.01));
    expect(small.touchWidth,closeTo(70.1568,.01));
    expect(small.edgeOffset,0);
  });

  test('B2.96 receiver removes binary phone tablet gauntlet presets',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final section=source
        .split('class _DirectAttackGauntletReceiverState').last
        .split('class _TribalGauntletPainter').first;
    expect(section.contains('GauntletReceiverLayout.forViewport('),isTrue);
    expect(section.contains('shortest>=650?82.0:62.0'),isFalse);
    expect(section.contains('shortest>=650?270.0:210.0'),isFalse);
    expect(section.contains('width:layout.touchWidth'),isTrue);
    expect(section.contains('left:maya?layout.edgeOffset:null'),isTrue);
  });

  test('B2.96 painter scales linework and effects with visual width',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source.contains('final strokeScale=(w/62).clamp(.55,1.35).toDouble();'),isTrue);
    expect(source.contains('strokeWidth=3*strokeScale'),isTrue);
    expect(source.contains("w*(.19+.13*targetGlow)"),isTrue);
  });

  test('B2.97 complete gauntlet art remains inside both screen edges',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source.contains('quarterTurns:maya?1:3'),isTrue);
    expect(source.contains('fit:BoxFit.contain'),isTrue);
    expect(source.contains('edgeOffset:-touchWidth'),isFalse);
  });
}
