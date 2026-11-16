import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('B2.95.1 Court supports repeated summon camera tickers',(){
    final declaration=source
        .split('class _B1ForestTerrainPrototypeScreenState').last
        .split('{').first;
    expect(declaration.contains('TickerProviderStateMixin'),isTrue);
    expect(declaration.contains('SingleTickerProviderStateMixin'),isFalse);
  });

  test('B2.95.1 summon controller has centralized lifecycle cleanup',(){
    expect(source.contains('void _disposeSummonCameraAnimation()'),isTrue);
    expect(source.contains('_summonCameraAnimationController=null;'),isTrue);
    expect(source.contains('controller?.stop();'),isTrue);
    expect(source.contains('controller?.dispose();'),isTrue);
    expect(source.contains('if(_summonCameraAnimationController==controller)'),isTrue);
  });

  testWidgets('B2.95.1 Maya Diego Maya camera animations can run sequentially',(tester)async{
    final key=GlobalKey<_RepeatedTickerHarnessState>();
    await tester.pumpWidget(MaterialApp(home:_RepeatedTickerHarness(key:key)));
    key.currentState!.startCameraMove();
    await tester.pump();
    await tester.pump(const Duration(milliseconds:450));
    key.currentState!.startCameraMove();
    await tester.pump();
    await tester.pump(const Duration(milliseconds:450));
    key.currentState!.startCameraMove();
    await tester.pump();
    await tester.pump(const Duration(milliseconds:450));
    expect(tester.takeException(),isNull);
    expect(key.currentState!.completedMoves,3);
  });
}

class _RepeatedTickerHarness extends StatefulWidget {
  const _RepeatedTickerHarness({super.key});

  @override
  State<_RepeatedTickerHarness> createState()=>_RepeatedTickerHarnessState();
}

class _RepeatedTickerHarnessState extends State<_RepeatedTickerHarness>
    with TickerProviderStateMixin {
  AnimationController? camera;
  int completedMoves=0;

  void startCameraMove(){
    camera?.dispose();
    final next=AnimationController(
      vsync:this,
      duration:const Duration(milliseconds:400),
    );
    camera=next;
    next.addStatusListener((status){
      if(status==AnimationStatus.completed)completedMoves++;
    });
    next.forward();
  }

  @override
  void dispose(){
    camera?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context)=>const SizedBox();
}
