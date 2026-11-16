import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('Tutorial M3.6 moves Nanai away from the Snare action circle',(){
    expect(source,contains('final tutorialSnareRingOpen=widget.tutorialMode && _tutorialStep==5 && _coinActionRingOpen'));
    expect(source,contains('top:tutorialSnareRingOpen?82:null'));
    expect(source,contains('bottom:tutorialSnareRingOpen?null:14+68*coinScale+8'));
  });

  test('Tutorial M3.6 prevents Guardian Veil from interrupting final lesson',(){
    expect(source,contains('if(widget.tutorialMode && match.hasPendingReactiveInterception)'));
    expect(source,contains('result=match.declineReactiveTrapWindow()'));
    expect(source,contains('if(match.hasPendingReactiveInterception){'));
  });
}
