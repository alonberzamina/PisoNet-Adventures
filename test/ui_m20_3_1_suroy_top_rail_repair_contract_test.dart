import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Suroy top rail has two segments and one inward diamond', () {
    final architecture = File('lib/app/pisonet_ui_architecture.dart').readAsStringSync();
    final screens = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();
    expect(architecture, contains('final borderPath = Path()'));
    expect(architecture, contains('..lineTo(centerX - railGap, 0)'));
    expect(architecture, contains('..moveTo(centerX + railGap, 0)'));
    expect(architecture, contains('..lineTo(size.width, 0)'));
    expect(architecture, contains('..moveTo(centerX, 0)'));
    expect(architecture, isNot(contains('..moveTo(centerX, -diamondHalf)')));
    expect(screens, contains('OrnateFrame(padding: EdgeInsets.zero, singleTopRail: true'));
  });
}