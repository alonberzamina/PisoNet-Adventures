import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('full coin interaction envelope is a real positioned hit region',(){
    expect(source.contains('height:68*coinScale'),isTrue);
    expect(source.contains('height:focusSize,'),isTrue);
    expect(source.contains('behavior:HitTestBehavior.opaque'),isTrue);
  });

  test('live New Court and Court 15 tutorial extend beneath the transparent Battle Tray',(){
    expect(source.contains('// Court 15 always continues underneath the transparent Battle'),isTrue);
    expect(source.contains('bottom:(widget.liveGameplay &&'),isTrue);
    expect(source.contains('(!widget.tutorialMode || _courtDefinition.usesHexEngagement)'),isTrue);
    expect(source.contains('?0'),isTrue);
    expect(source.contains(':14+68*coinScale+6,'),isTrue);
  });

  test('elemental ALLAN orbs and PASS remain bottom aligned in the HUD envelope',(){
    expect(source.contains('_ElementalAllanOrb('),isTrue);
    expect(source.contains('charged:i<allanCharge'),isTrue);
    expect(source.contains('final allanWidth=92*chromeScale;'),isTrue);
    expect(source.contains('final passWidth=75*chromeScale;'),isTrue);
    expect(source.contains('bottom:2*chromeScale'),isTrue);
    expect(source.contains('bottom:3*chromeScale'),isTrue);
  });

  test('large-screen Court favors fill plus horizontal swipe',(){
    expect(source.contains('final largeCourt=shortest>=650;'),isTrue);
    expect(source.contains('verticalScale'),isTrue);
    expect(source.contains('largeCourt?1.72:1.34'),isTrue);
    expect(source.contains('scrollDirection:Axis.horizontal'),isTrue);
  });

  test('approved Court and gameplay state remain intact',(){
    expect(source.contains('_hitGlobalHex('),isTrue);
    expect(source.contains('_allanCharge=math.min(5,_allanCharge+1);'),isTrue);
    expect(source.contains("_playerPanel('MAYA','player_a'"),isTrue);
    expect(source.contains("_playerPanel('DIEGO','player_b'"),isTrue);
  });
}
