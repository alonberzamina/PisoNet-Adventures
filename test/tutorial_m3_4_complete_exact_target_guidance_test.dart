import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('Tutorial M3.4 removes estimated firefly coordinates',(){
    expect(source,isNot(contains('Widget _tutorialAlitaptap(')));
    expect(source,contains('final LayerLink _tutorialDynamicTargetLink=LayerLink()'));
    expect(source,contains('_tutorialAnchoredAlitaptap(coinScale)'));
    expect(source,contains('showWhenUnlinked:false'));
  });

  test('Tutorial M3.4 follows Beings, action circles, choices and legal hexes',(){
    expect(source,contains('tutorialTargetBeingInstanceId:widget.tutorialMode?_tutorialTargetBeingInstanceId:null'));
    expect(source,contains('tutorialTargetHex:widget.tutorialMode?_tutorialTargetHex:null'));
    expect(source,contains('tutorialTargetMoveAction:widget.tutorialMode && _beingActionRingInstanceId!=null'));
    expect(source,contains('(_tutorialStep==3 || (_tutorialStep>=6 && !_tutorialFinisherMoved))'));
    expect(source,contains('tutorialTargetAttackAction:widget.tutorialMode && _beingActionRingInstanceId!=null'));
    expect(source,contains('(_tutorialStep==4 || (_tutorialStep>=6 && _tutorialFinisherMoved))'));
    expect(source,contains('tutorialTargetAttackChoice:widget.tutorialMode && _attackBeingInstanceId!=null'));
    expect(source,contains('tutorialTargetBeingInstanceId==being.instanceId'));
    expect(source,contains('targetMove && tutorialTargetLink!=null'));
    expect(source,contains('targetAttack && tutorialTargetLink!=null'));
    expect(source,contains('i==0 && tutorialTargetLink!=null'));
  });

  test('Tutorial M3.4 guides direct attack at Diego and compacts gauntlets',(){
    expect(source,contains('tutorialDirectTargetLink:null'));
    expect(source,contains('tutorialTargetLink:widget.tutorialMode && _tutorialStep>=6 && _pendingAttack!=null?_tutorialDynamicTargetLink:null'));
    expect(source,contains('CompositedTransformTarget(link:widget.tutorialTargetLink!,child:receiver)'));
    expect(source,contains('tutorialCompact:widget.tutorialMode'));
    expect(source,contains('Transform.scale(scale:.58'));
  });
}
