import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Suroy hero uses one decorative top rail', () {
    final architecture = File('lib/app/pisonet_ui_architecture.dart').readAsStringSync();
    final screens = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();
    expect(architecture, contains('this.singleTopRail = false'));
    expect(architecture, contains('if (singleTopRail)'));
    expect(architecture, contains('const railGap = 10.0'));
    expect(screens, contains('OrnateFrame(padding: EdgeInsets.zero, singleTopRail: true'));
  });
}