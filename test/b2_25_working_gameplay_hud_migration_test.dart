import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('B2.30 Court uses vertical-first landscape scaling',(){
    expect(source.contains('final verticalScale='),isTrue);
    expect(source.contains('final scale=verticalScale'),isTrue);
    expect(source.contains('largeCourt?1.72:1.34'),isTrue);
  });

  test('Court has minimal endpoint gutters and coin-safe bottom line',(){
    expect(source.contains('(viewport.maxWidth*.008).clamp(8.0,12.0)'),isTrue);
    expect(source.contains('widget.liveGameplay && !widget.tutorialMode') && source.contains('?0'),isTrue);
  });

  test('horizontal swipe and label anchor remain intact',(){
    expect(source.contains('scrollDirection:Axis.horizontal'),isTrue);
    expect(source.contains('top:84,left:0,right:0'),isTrue);
  });

  test('unified Court hit architecture remains intact',(){
    expect(source.contains('_hitGlobalHex('),isTrue);
    expect(source.contains('final localHex=mesh.hitTest(local);'),isTrue);
  });
}
