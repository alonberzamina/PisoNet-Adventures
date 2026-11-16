import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

void main(){
  test('all Aswang frames retain transparent limb-safe margins',()async{
    for(final direction in ['right','left']){
      for(var frame=0;frame<9;frame++){
        final id=frame.toString().padLeft(2,'0');
        final path='assets/beings/aswang_atlas/aswang_${direction}_$id.png';
        final bytes=await File(path).readAsBytes();
        final codec=await ui.instantiateImageCodec(bytes);
        final image=(await codec.getNextFrame()).image;
        expect(image.width,512,reason:path);
        expect(image.height,512,reason:path);
        final rgba=await image.toByteData(format:ui.ImageByteFormat.rawRgba);
        expect(rgba,isNotNull,reason:path);

        var minX=image.width;
        var minY=image.height;
        var maxX=-1;
        var maxY=-1;
        final data=rgba!;
        for(var y=0;y<image.height;y++){
          for(var x=0;x<image.width;x++){
            if(data.getUint8((y*image.width+x)*4+3)==0)continue;
            if(x<minX)minX=x;
            if(y<minY)minY=y;
            if(x>maxX)maxX=x;
            if(y>maxY)maxY=y;
          }
        }
        expect(maxX,greaterThanOrEqualTo(0),reason:path);
        expect(minX,greaterThanOrEqualTo(48),reason:'left margin: $path');
        expect(minY,greaterThanOrEqualTo(48),reason:'top margin: $path');
        expect(image.width-1-maxX,greaterThanOrEqualTo(48),
            reason:'right margin: $path');
        expect(image.height-1-maxY,greaterThanOrEqualTo(48),
            reason:'bottom margin: $path');
      }
    }
  });
}
