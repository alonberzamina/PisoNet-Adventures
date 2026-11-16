import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('Tutorial M3.3 anchors Lesson 6 alitaptap to Snare Wire',(){
    expect(source,contains('final LayerLink _tutorialSnareWireLink=LayerLink()'));
    expect(source,contains('tutorialSnareWireLink:widget.tutorialMode?_tutorialSnareWireLink:null'));
    expect(source,contains("coin.coinKey=='trap:snare_wire' && tutorialSnareWireLink!=null"));
    expect(source,contains('CompositedTransformTarget(link:tutorialSnareWireLink!'));
    expect(source,contains('final snareTarget=_tutorialStep==5 && _trapDeployId==null'));
    expect(source,contains('snareTarget?_tutorialSnareWireLink:'));
    expect(source,contains('duwendeCoinTarget?_tutorialDuwendeLink:_tutorialDynamicTargetLink'));
    expect(source,contains('final actionTarget=(_tutorialStep==1 || _tutorialStep==5) && _coinActionRingOpen'));
    expect(source,contains('tutorialPrimaryActionLink:widget.tutorialMode && (_tutorialStep==1 || _tutorialStep==5)?_tutorialPrimaryActionLink:null'));
  });

  test('Tutorial M3.3 keeps AI difficulty and Hearts inside responsive HUD',(){
    expect(source,contains('final playerPanelWidth=(aiPlayerId==null?126.0:176.0)*uiScale;'));
    expect(source,contains("Expanded(child:Text('AI · \${aiDifficulty!.name.toUpperCase()}'"));
    expect(source,contains('overflow:TextOverflow.ellipsis'));
    expect(source,contains('if(heartText.isNotEmpty)Text(heartText'));
    expect(source,contains(':heartsVisible'));
    expect(source,contains("?'♥'*life"));
    expect(source,contains('if(heartText.isNotEmpty)Text(heartText'));
    expect(source,contains('Court15HeartHudVisibility.shouldShow('));
    expect(source,contains('final playerPanelWidth=(aiPlayerId==null?126.0:176.0)*uiScale'));
    expect(source,contains('final designWidth=math.max(playerPanelWidth*2+248*uiScale,c.maxWidth)'));
    expect(source,contains('width:playerPanelWidth'));
  });
}
