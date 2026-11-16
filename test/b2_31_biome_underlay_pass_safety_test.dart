import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('playable Court keeps focused-coin hex-safe line',(){
    expect(source.contains('widget.liveGameplay && !widget.tutorialMode') && source.contains('?0'),isTrue);
    expect(source.contains('final scale=verticalScale'),isTrue);
  });

  test('Court decorative pixels may paint below safe viewport',(){
    expect(source.contains('clipBehavior:Clip.none'),isTrue);
    expect(source.contains('scrollDirection:Axis.horizontal'),isTrue);
    expect(source.contains('return ClipRect('),isFalse);
  });

  test('biome asset stack permits decorative foreground overflow',(){
    expect(
      source.contains('return Stack(clipBehavior:Clip.none,children:children);'),
      isTrue,
    );
  });

  test('coin rack reserves focused-coin clearance before PASS',(){
    expect(source.contains('final passClearance=focusSize*.62;'),isTrue);
    expect(
      source.contains(
        'right:5*chromeScale+passWidth+arrowWidth+8*chromeScale+passClearance'
      ),
      isTrue,
    );
  });

  test('coins remain full-circle clickable and bottom anchored',(){
    expect(source.contains('behavior:HitTestBehavior.opaque'),isTrue);
    expect(source.contains('alignment:Alignment.bottomCenter'),isTrue);
    expect(source.contains('height:focusSize,'),isTrue);
  });

  test('PASS remains fixed inside thin HUD',(){
    expect(source.contains('final passWidth=75*chromeScale;'),isTrue);
    expect(source.contains('bottom:3*chromeScale'),isTrue);
    expect(source.contains("'PASS'"),isTrue);
  });
}
