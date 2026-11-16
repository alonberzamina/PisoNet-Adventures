import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/summon_camera_framing.dart';

void main(){
  test('B2.94 phone landscape frames Diego Home B at the right boundary',(){
    final target=SummonCameraFraming.targetTranslationX(
      viewportWidth:951,
      contentWidth:1620,
      homeCenterX:1380,
      zoom:1,
    );
    expect(target,-679);
    expect(target,lessThan(0));
  });

  test('B2.94 phone landscape frames Maya Home A at the left boundary',(){
    final target=SummonCameraFraming.targetTranslationX(
      viewportWidth:951,
      contentWidth:1620,
      homeCenterX:240,
      zoom:1,
    );
    expect(target,10);
  });

  test('B2.94 camera does not move when the complete Court fits',(){
    expect(
      SummonCameraFraming.targetTranslationX(
        viewportWidth:1800,
        contentWidth:1620,
        homeCenterX:1380,
        zoom:1,
      ),
      isNull,
    );
  });

  testWidgets('B2.94 InteractiveViewer accepts committed Diego transform',(tester)async{
    await tester.binding.setSurfaceSize(const Size(951,500));
    addTearDown(()=>tester.binding.setSurfaceSize(null));
    final controller=TransformationController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home:SizedBox(
          width:951,
          height:500,
          child:InteractiveViewer(
            transformationController:controller,
            constrained:false,
            boundaryMargin:const EdgeInsets.all(80),
            child:const SizedBox(width:1620,height:500),
          ),
        ),
      ),
    );
    final target=controller.value.clone()..storage[12]=-679;
    controller.value=target;
    await tester.pump();
    expect(controller.value.storage[12],-679);
  });
}
