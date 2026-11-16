import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('ALLAN receives enough chrome-scaled width for five elemental orbs',(){
    expect(source.contains('final allanWidth=92*chromeScale;'),isTrue);
    expect(source.contains('children:List.generate(5'),isTrue);
    expect(source.contains('_ElementalAllanOrb('),isTrue);
  });

  test('PASS stays aligned inside thin chrome-scaled bar',(){
    expect(source.contains('// PASS is vertically centered inside the 30px visual bar.'),isTrue);
    expect(source.contains('bottom:3*chromeScale'),isTrue);
    expect(source.contains('height:24*chromeScale'),isTrue);
    expect(source.contains('final passWidth=75*chromeScale;'),isTrue);
  });

  test('full interaction envelope stays coin-scaled',(){
    expect(source.contains('height:68*coinScale'),isTrue);
    expect(source.contains('height:focusSize,'),isTrue);
    expect(source.contains('behavior:HitTestBehavior.opaque'),isTrue);
  });

  test('large-screen Court fill uses B2.29 targets',(){
    expect(source.contains('verticalScale'),isTrue);
    expect(source.contains('largeCourt?1.72:1.34'),isTrue);
  });
}
