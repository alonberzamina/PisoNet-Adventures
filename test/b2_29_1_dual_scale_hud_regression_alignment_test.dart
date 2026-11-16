import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('HUD chrome and coins have independent responsive scales',(){
    expect(source.contains('final hudScale='),isTrue);
    expect(source.contains('.clamp(1.0,1.60)'),isTrue);
    expect(source.contains('final coinScale='),isTrue);
    expect(source.contains('.clamp(1.0,1.45)'),isTrue);
    expect(source.contains('chromeScale:hudScale'),isTrue);
    expect(source.contains('uiScale:coinScale'),isTrue);
  });

  test('thin bar and full coin hit envelope remain preserved',(){
    expect(source.contains('final hudHeight=30*chromeScale;'),isTrue);
    expect(source.contains('final coinSize=56*uiScale;'),isTrue);
    expect(source.contains('final focusSize=68*uiScale;'),isTrue);
    expect(source.contains('height:68*coinScale'),isTrue);
    expect(source.contains('behavior:HitTestBehavior.opaque'),isTrue);
  });

  test('landscape Court remains swipe-oriented and larger on big screens',(){
    expect(source.contains('verticalScale'),isTrue);
    expect(source.contains('largeCourt?1.72:1.34'),isTrue);
    expect(source.contains('scrollDirection:Axis.horizontal'),isTrue);
  });
}
