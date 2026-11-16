import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('Tutorial M3 replaces orientation arrows with Nanai alitaptap child flow',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    final tray=File('lib/features/home/presentation/tutorial_tray_screen.dart').readAsStringSync();
    expect(source,contains('class _NanaiAlitaptapGuide'));
    expect(source,contains('class _AlitaptapPainter'));
    expect(source,contains('FOLLOW THE ALITAPTAP'));
    expect(source,contains('Nanai’s alitaptap found Duwende'));
    expect(source,contains('FOLLOW THE LIGHT'));
    expect(source,contains('FACE THE ENEMY'));
    expect(source,contains('SET A SNARE'));
    expect(source,contains('ALITAPTAP LESSON'));
    expect(source,contains('if(widget.tutorialMode)return;'));
    expect(source,isNot(contains('class _TutorialArrow')));
    expect(source,isNot(contains('_tutorialTapTarget')));
    expect(source,isNot(contains('ORIENTATION')));
    expect(tray,contains('MEET DUWENDE'));
    expect(tray,contains('WAKE ITS CHOICES'));
    expect(tray,contains('CALL YOUR FRIEND'));
    expect(tray,contains('LESSON \${step >= 2 ? 3 : step + 1} OF 3'));
    expect(tray,isNot(contains('TRY A REACTION')));
  });
}
