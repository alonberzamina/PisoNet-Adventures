import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('thin bottom HUD uses chromeScale while coins use uiScale',(){
    expect(source.contains('final hudHeight=30*chromeScale;'),isTrue);
    expect(source.contains('final coinSize=56*uiScale;'),isTrue);
    expect(source.contains('final focusSize=68*uiScale;'),isTrue);
    expect(source.contains('chromeScale:hudScale'),isTrue);
    expect(source.contains('height:68*coinScale'),isTrue);
  });

  test('elemental ALLAN orbs and PASS use the live HUD envelope',(){
    expect(source.contains('final allanWidth=92*chromeScale;'),isTrue);
    expect(source.contains('final passWidth=75*chromeScale;'),isTrue);
    expect(source.contains('_ElementalAllanOrb('),isTrue);
    expect(source.contains('charged:i<allanCharge'),isTrue);
    expect(source.contains("'PASS'"),isTrue);
  });

  test('full coin interaction envelope remains intact',(){
    expect(source.contains('height:focusSize,'),isTrue);
    expect(source.contains('behavior:HitTestBehavior.opaque'),isTrue);
    expect(source.contains('alignment:Alignment.bottomCenter'),isTrue);
  });

  test('Court and gameplay remain intact',(){
    expect(source.contains('_hitGlobalHex('),isTrue);
    expect(source.contains('_allanCharge=math.min(5,_allanCharge+1);'),isTrue);
  });
}
