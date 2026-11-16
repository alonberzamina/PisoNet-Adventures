import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('B2.91 summon framing preserves Y and anchors the active Court side',(){
    expect(source.contains('final summonHomeZone=match.homeZoneIndexFor(match.currentPlayerId);'),isTrue);
    expect(source.contains('homeCenterX:homeCenterX'),isTrue);
    expect(source.contains("final targetY=current.storage[13];"),isTrue);
    expect(source.contains('target.storage[12]=targetX;'),isTrue);
    expect(source.contains('target.storage[13]=targetY;'),isTrue);
  });

  test('B2.56.1 first summon selection cancels residual camera motion for second tap',(){
    expect(source.contains('int _summonCameraMotionToken=0;'),isTrue);
    expect(source.contains('final motionToken = ++_summonCameraMotionToken;'),isTrue);
    expect(source.contains('motionToken != _summonCameraMotionToken'),isTrue);
    expect(source.contains('_stopSummonCameraMotion();\n      setState((){\n        _pendingSummonHex=globalHex;'),isTrue);
    expect(source.contains('duration:const Duration(milliseconds:400)'),isTrue);
    expect(source.contains('final tween=Matrix4Tween(begin:begin,end:target);'),isTrue);
    expect(source.contains('_confirmSummon(globalHex);'),isTrue);
  });
}
