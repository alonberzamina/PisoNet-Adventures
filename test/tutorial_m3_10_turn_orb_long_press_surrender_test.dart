import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('Tutorial M3.10 removes standalone surrender UI',(){
    expect(source,isNot(contains('class _SurrenderOrbControl extends StatelessWidget')));
    expect(source,isNot(contains("'SURRENDER'")));
    expect(source,isNot(contains('Icons.flag_outlined')));
  });

  test('Tutorial M3.10 assigns deliberate surrender to red Turn orbs',(){
    expect(source,contains('required this.onSurrender'));
    expect(source,contains('onSurrender:_requestSurrender'));
    expect(source,contains("message:'Hold Turn orbs to surrender'"));
    expect(source,contains("label:'Turn orbs. Hold to surrender Dula.'"));
    expect(source,contains('onLongPress:paused?null:surrender'));
    expect(source,contains('Feedback.forLongPress(context)'));
  });

  test('Tutorial M3.10 preserves mandatory confirmation',(){
    expect(source,contains('barrierDismissible:false'));
    expect(source,contains("child:const Text('KEEP PLAYING')"));
    expect(source,contains("widget.tutorialMode?'LEAVE TUTORIAL':'SURRENDER DULA'"));
  });
}
