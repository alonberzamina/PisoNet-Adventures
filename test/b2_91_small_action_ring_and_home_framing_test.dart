import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('B2.91 Being and attack overlays remain small in screen space',(){
    expect(source,contains('actionOverlayScale:1/(scale*(widget.liveGameplay && !widget.tutorialMode?_newCourtZoom:1.0))'));
    expect('scale:actionOverlayScale'.allMatches(source).length,2);
    expect(source,contains('child:SizedBox(width:60,height:60'));
    expect(source,contains('Icon(icon,color:const Color(0xFFE7CA78),size:22)'));
  });

  test('B2.91 summon camera side-frames Home without blank overscroll',(){
    final summonSection=source
        .split('void _panToAvailableSummonHexes()').last
        .split('void _panToAvailableTrapHexes()').first;
    expect(source,contains('const sideMargin=10.0;'));
    expect(source,contains('final contentWidth=(courtWidth*_newCourtRenderScale+_newCourtEdgeInset*2)*zoom;'));
    expect(source,contains('final homeCenterX=('));
    expect(source,contains('SummonCameraFraming.targetTranslationX('));
    expect(source,contains('final targetY=current.storage[13];'));
    expect(summonSection,isNot(contains('final targetCenter = Offset((minX + maxX) / 2')));
  });

  test('B2.91 summon camera uses one cancellable animation',(){
    expect(source,contains('AnimationController? _summonCameraAnimationController;'));
    expect(source,contains('duration:const Duration(milliseconds:400)'));
    expect(source,contains('void _stopSummonCameraMotion()'));
    expect(source,contains('final tween=Matrix4Tween(begin:begin,end:target);'));
  });
}
