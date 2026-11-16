import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('Tutorial M3.7 anchors final Alitaptap to Diego Bisig receiver',(){
    expect(source,contains('tutorialDirectTargetLink:null'));
    expect(source,contains('final LayerLink? tutorialTargetLink'));
    expect(source,contains('tutorialTargetLink:widget.tutorialMode && _tutorialStep>=6 && _pendingAttack!=null?_tutorialDynamicTargetLink:null'));
    expect(source,contains('CompositedTransformTarget(link:widget.tutorialTargetLink!,child:receiver)'));
    expect(source,contains("onTap:()=>_resolveAttackOnPlayer('player_b')"));
  });

  test('Tutorial M3.7 names the real direct-attack target for children',(){
    expect(source,contains('Kalmot can reach Diego’s Bisig. Strike it!'));
    expect(source,contains('TAP: DIEGO’S BISIG'));
    expect(source,isNot(contains("if(_pendingAttack!=null)return 'TAP: DIEGO';")));
  });
}
