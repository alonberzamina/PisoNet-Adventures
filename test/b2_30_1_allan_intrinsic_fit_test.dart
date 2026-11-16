import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('ALLAN slot has responsive safety width for free-floating elemental orbs',(){
    expect(source.contains('final allanWidth=92*chromeScale;'),isTrue);
    expect(source.contains('alignment:Alignment.bottomLeft'),isTrue);
    expect(source.contains('_ElementalAllanOrb('),isTrue);
    expect(source.contains('charged:i<allanCharge'),isTrue);
  });

  test('full-screen Court utilization remains locked',(){
    expect(source.contains('final scale=verticalScale'),isTrue);
    expect(source.contains('(viewport.maxWidth*.008).clamp(8.0,12.0)'),isTrue);
    expect(source.contains('widget.liveGameplay && !widget.tutorialMode') && source.contains('?0'),isTrue);
  });

  test('working coin interaction envelope remains locked',(){
    expect(source.contains('behavior:HitTestBehavior.opaque'),isTrue);
    expect(source.contains('height:focusSize,'),isTrue);
  });
}
