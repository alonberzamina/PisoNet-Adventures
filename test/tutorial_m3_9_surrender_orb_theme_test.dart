import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('Tutorial M3.9 standalone surrender ornament is cleanly retired',(){
    expect(source,isNot(contains('class _SurrenderOrbControl extends StatelessWidget')));
    expect(source,isNot(contains('Icon(Icons.flag_outlined')));
    expect(source,contains("message:'Hold Turn orbs to surrender'"));
    expect(source,contains("label:'Turn orbs. Hold to surrender Dula.'"));
  });

  test('Tutorial M3.9 protection remains after visual cleanup',(){
    expect(source,contains('Feedback.forLongPress(context)'));
    expect(source,contains('onLongPress:paused?null:surrender'));
    expect(source,contains("widget.tutorialMode?'LEAVE HOW TO PLAY?':'SURRENDER DULA?'"));
  });
}
