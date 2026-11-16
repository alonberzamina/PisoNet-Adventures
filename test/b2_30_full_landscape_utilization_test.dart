import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('Court viewport expands close to screen edges',(){
    expect(source.contains('left:8,'),isTrue);
    expect(source.contains('right:8,'),isTrue);
    expect(source.contains('top:34,'),isTrue);
  });

  test('largest coin defines playable hex safe line',(){
    expect(source.contains('widget.liveGameplay && !widget.tutorialMode') && source.contains('?0'),isTrue);
    expect(source.contains('height:68*coinScale'),isTrue);
  });

  test('Court maximizes vertical scale and relies on horizontal swipe',(){
    expect(source.contains('final scale=verticalScale'),isTrue);
    expect(source.contains('largeCourt?1.72:1.34'),isTrue);
    expect(source.contains('scrollDirection:Axis.horizontal'),isTrue);
  });

  test('Court endpoints have only tiny gutters',(){
    expect(source.contains('(viewport.maxWidth*.008).clamp(8.0,12.0)'),isTrue);
  });

  test('ALLAN allocation hugs the approved elemental-orb indicator',(){
    expect(source.contains('final allanWidth=92*chromeScale;'),isTrue);
    expect(source.contains('alignment:Alignment.bottomLeft'),isTrue);
    expect(source.contains('_ElementalAllanOrb('),isTrue);
    expect(source.contains('charged:i<allanCharge'),isTrue);
  });

  test('working coin hit envelope remains locked',(){
    expect(source.contains('behavior:HitTestBehavior.opaque'),isTrue);
    expect(source.contains('height:focusSize,'),isTrue);
    expect(source.contains('alignment:Alignment.bottomCenter'),isTrue);
  });
}
