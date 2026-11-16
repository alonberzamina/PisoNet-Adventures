import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('B2.95 summon replaces stale InteractiveViewer controller',(){
    expect(source.contains('TransformationController _newCourtCameraController='),isTrue);
    expect(source.contains('final previousCameraController=_newCourtCameraController;'),isTrue);
    expect(source.contains('final summonCameraController=TransformationController(begin.clone());'),isTrue);
    expect(source.contains('setState(()=>_newCourtCameraController=summonCameraController);'),isTrue);
    expect(source.contains('key:ValueKey(_newCourtCameraController)'),isTrue);
  });

  test('B2.95 summon never skips Diego because of stale controller X',(){
    final section=source
        .split('void _panToAvailableSummonHexes()').last
        .split('void _panToAvailableTrapHexes()').first;
    expect(section.contains("if((targetX-current.storage[12]).abs()<.5)return;"),isFalse);
    expect(section.contains('summonCameraController.value=tween.evaluate(curve);'),isTrue);
    expect(section.contains('summonCameraController.value=target.clone();'),isTrue);
  });

  testWidgets('B2.95 a fresh keyed controller changes the rendered camera identity',(tester)async{
    await tester.binding.setSurfaceSize(const Size(951,500));
    addTearDown(()=>tester.binding.setSurfaceSize(null));
    final key=GlobalKey<_CameraReattachHarnessState>();
    await tester.pumpWidget(MaterialApp(home:_CameraReattachHarness(key:key)));
    final original=key.currentState!.controller;
    key.currentState!.reattach(-679);
    await tester.pump();
    expect(key.currentState!.controller,same(key.currentState!.attachedController));
    expect(key.currentState!.controller,isNot(same(original)));
    expect(key.currentState!.controller.value.storage[12],-679);
  });
}

class _CameraReattachHarness extends StatefulWidget {
  const _CameraReattachHarness({super.key});

  @override
  State<_CameraReattachHarness> createState()=>_CameraReattachHarnessState();
}

class _CameraReattachHarnessState extends State<_CameraReattachHarness> {
  TransformationController controller=TransformationController();
  TransformationController? attachedController;

  void reattach(double x){
    final old=controller;
    final matrix=Matrix4.identity()..storage[12]=x;
    setState(()=>controller=TransformationController(matrix));
    WidgetsBinding.instance.addPostFrameCallback((_){old.dispose();});
  }

  @override
  void dispose(){
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    attachedController=controller;
    return InteractiveViewer(
      key:ValueKey(controller),
      transformationController:controller,
      constrained:false,
      boundaryMargin:const EdgeInsets.all(80),
      child:const SizedBox(width:1620,height:500),
    );
  }
}
