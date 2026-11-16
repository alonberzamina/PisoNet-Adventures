import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.44.4.5 tutorial target camera and coach contracts are wired', () {
    final source = File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source, contains('HOLD: Snare Wire'));
    expect(source, contains('_panTutorialToGlobalHex'));
    expect(source, contains('tutorial_finisher_aswang'));
    expect(source, contains('_NanaiMessageBubble'));
    expect(source, contains("tooltip:'Hide Nanai message'"));
    expect(source, contains("tooltip:'Show Nanai message'"));
  });
}
