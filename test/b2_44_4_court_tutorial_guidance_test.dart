import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Tutorial M3 uses Nanai alitaptap guidance instead of detached arrows', () {
    final source = File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source, contains('class _NanaiMessageBubble'));
    expect(source, contains('class _NanaiAlitaptapGuide'));
    expect(source, contains('class _AlitaptapPainter'));
    expect(source, isNot(contains('class _TutorialArrow')));
    expect(source, contains("Text('DO THIS: \$action'"));
    expect(source, contains('FOLLOW THE ALITAPTAP'));
    expect(source, contains('ALITAPTAP LESSON'));
    expect(source, contains('if(widget.tutorialMode)return;'));
    expect(source, isNot(contains('_tutorialTapTarget')));
  });
}
