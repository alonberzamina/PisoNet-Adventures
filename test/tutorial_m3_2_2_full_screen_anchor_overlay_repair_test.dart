import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('Tutorial M3.2.2 keeps anchored guide out of root Stack sizing',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    final start=source.indexOf('Widget _tutorialAnchoredAlitaptap');
    final end=source.indexOf('@override\n  Widget build',start);
    final method=source.substring(start,end);
    expect(method,contains('return Positioned.fill('));
    expect(method,contains('child:IgnorePointer('));
    expect(method,contains('child:Stack('));
    expect(method,contains('CompositedTransformFollower('));
    expect(method,contains('showWhenUnlinked:false'));
    expect(method,contains('_NanaiAlitaptapGuide(clearCenter:true)'));
    expect(method,isNot(startsWith('return CompositedTransformFollower(')));
  });
}
