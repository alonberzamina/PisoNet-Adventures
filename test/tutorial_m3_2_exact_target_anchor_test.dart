import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('Tutorial M3.2 anchors alitaptap to Duwende and the required action',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source,contains('final LayerLink _tutorialDuwendeLink=LayerLink()'));
    expect(source,contains('final LayerLink _tutorialPrimaryActionLink=LayerLink()'));
    expect(source,contains("coin.coinKey=='being:duwende'"));
    expect(source,contains('CompositedTransformTarget(link:tutorialDuwendeLink!'));
    expect(source,contains('CompositedTransformFollower('));
    expect(source,contains('targetAnchor:Alignment.center'));
    expect(source,contains('followerAnchor:Alignment.center'));
    expect(source,contains('showWhenUnlinked:false'));
    expect(source,contains('tutorialTarget:true'));
    expect(source,contains('_NanaiAlitaptapGuide(clearCenter:true)'));
    final overlayStart=source.indexOf('Widget _tutorialAnchoredAlitaptap');
    final overlayEnd=source.indexOf('@override\n  Widget build',overlayStart);
    final overlay=source.substring(overlayStart,overlayEnd);
    expect(overlay,contains('return Positioned.fill('));
    expect(overlay,contains('child:IgnorePointer('));
    expect(overlay,contains('child:Stack('));
  });
}
