import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('current responsive HUD contract remains intact',(){
    expect(source.contains('.clamp(1.0,1.60)'),isTrue);
    expect(source.contains('final coinScale='),isTrue);
    expect(source.contains('chromeScale:hudScale'),isTrue);
    expect(source.contains("_playerPanel('MAYA','player_a'"),isTrue);
    expect(source.contains("_playerPanel('DIEGO','player_b'"),isTrue);
  });

  test('B2.30 Court remains coin-safe and swipeable',(){
    expect(source.contains('widget.liveGameplay && !widget.tutorialMode') && source.contains('?0'),isTrue);
    expect(source.contains('final scale=verticalScale'),isTrue);
    expect(source.contains('scrollDirection:Axis.horizontal'),isTrue);
  });
}
