import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('large-screen HUD scales more strongly than before',(){
    expect(source.contains('/520+1.0'),isTrue);
    expect(source.contains('.clamp(1.0,1.60)'),isTrue);
  });

  test('coins use a separate capped scale',(){
    expect(source.contains('final coinScale='),isTrue);
    expect(source.contains('.clamp(1.0,1.45)'),isTrue);
    expect(source.contains('height:68*coinScale'),isTrue);
    expect(source.contains('chromeScale:hudScale'),isTrue);
  });

  test('large landscape Court favors fill plus horizontal swipe',(){
    expect(source.contains('verticalScale'),isTrue);
    expect(source.contains('largeCourt?1.72:1.34'),isTrue);
    expect(source.contains('SingleChildScrollView('),isTrue);
    expect(source.contains('scrollDirection:Axis.horizontal'),isTrue);
  });

  test('coin interaction envelope stays intact',(){
    expect(source.contains('behavior:HitTestBehavior.opaque'),isTrue);
    expect(source.contains('height:focusSize,'),isTrue);
    expect(source.contains('alignment:Alignment.bottomCenter'),isTrue);
  });

  test('elemental ALLAN orbs and PASS stay in the bottom HUD envelope',(){
    expect(source.contains('_ElementalAllanOrb('),isTrue);
    expect(source.contains('charged:i<allanCharge'),isTrue);
    expect(source.contains("'PASS'"),isTrue);
    expect(source.contains('final hudHeight=30*chromeScale;'),isTrue);
  });
}
