import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('PASS safety implementation remains present',(){
    expect(source.contains('final passClearance=focusSize*.62;'),isTrue);
    expect(
      source.contains(
        'right:5*chromeScale+passWidth+arrowWidth+8*chromeScale+passClearance'
      ),
      isTrue,
    );
  });

  test('biome-under-coin architecture remains present',(){
    expect(source.contains('clipBehavior:Clip.none'),isTrue);
    expect(source.contains('widget.liveGameplay && !widget.tutorialMode') && source.contains('?0'),isTrue);
  });

  test('working full-circle coin interaction remains present',(){
    expect(source.contains('behavior:HitTestBehavior.opaque'),isTrue);
    expect(source.contains('height:focusSize,'),isTrue);
  });
}
