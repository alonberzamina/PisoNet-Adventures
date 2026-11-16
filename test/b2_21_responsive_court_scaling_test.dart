import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('landscape Court scale is driven by vertical playable space',(){
    expect(source.contains('final verticalScale='),isTrue);
    expect(source.contains('final scale=verticalScale'),isTrue);
    expect(source.contains('largeCourt?1.72:1.34'),isTrue);
    expect(source.contains('horizontalScale'),isFalse);
  });

  test('Court uses minimal symmetric endpoint gutters',(){
    expect(source.contains('(viewport.maxWidth*.008).clamp(8.0,12.0)'),isTrue);
    expect(source.contains('width:scaledWidth+edgeInset*2'),isTrue);
  });

  test('Court preserves coin-safe playable boundary',(){
    expect(source.contains('widget.liveGameplay && !widget.tutorialMode') && source.contains('?0'),isTrue);
    expect(source.contains('height:68*coinScale'),isTrue);
  });

  test('horizontal swipe and Court hit architecture remain intact',(){
    expect(source.contains('scrollDirection:Axis.horizontal'),isTrue);
    expect(source.contains('_hitGlobalHex('),isTrue);
  });
}
