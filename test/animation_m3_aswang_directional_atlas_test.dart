import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/aswang_animation_runtime.dart';

void main(){
  test('Aswang uses separately drawn Maya-right and Diego-left atlases',(){
    expect(
      aswangDirectionalVisualProfile.frameAsset(
        facesRight:true,
        frameIndex:4,
      ),
      'assets/beings/aswang_atlas/aswang_right_04.png',
    );
    expect(
      aswangDirectionalVisualProfile.frameAsset(
        facesRight:false,
        frameIndex:4,
      ),
      'assets/beings/aswang_atlas/aswang_left_04.png',
    );
  });

  test('both directional atlases contain all nine production frames',(){
    for(final direction in ['right','left']){
      for(var frame=0;frame<9;frame++){
        final path=aswangDirectionalVisualProfile.frameAsset(
          facesRight:direction=='right',
          frameIndex:frame,
        );
        final file=File(path);
        expect(file.existsSync(),isTrue,reason:path);
        expect(file.lengthSync(),greaterThan(100000),reason:path);
      }
    }
  });

  test('Court renderer selects directional frames without mirroring',(){
    final art=File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    expect(art,contains("final aswangFrameDirection=_facesRight?'right':'left'"));
    expect(
      art,
      contains('usesTiyanakFrames||usesAswangFrames||isDuwende||isSirena'),
    );
    expect(art,contains('aswangFrameAsset'));
  });
}
