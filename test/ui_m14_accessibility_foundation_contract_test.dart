import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final mythic = File('lib/app/mythic_ui.dart').readAsStringSync();
  final architecture = File('lib/app/pisonet_ui_architecture.dart').readAsStringSync();
  final screens = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();

  test('UI-M14 screen headers expose route headings and a named Back action', () {
    expect(mythic, contains("tooltip: 'Back'"));
    expect(mythic, contains('header: true'));
    expect(mythic, contains("label: '\$title screen'"));
  });

  test('UI-M14 ornate actions expose state and minimum touch targets', () {
    expect(architecture, contains('button: true'));
    expect(architecture, contains('enabled: onPressed != null'));
    expect(architecture, contains('minimumSize: const Size(48, 48)'));
  });

  test('UI-M14 status badges announce their meaning without duplicate children', () {
    expect(architecture, contains("label: 'Status: \$label'"));
    expect(architecture, contains('ExcludeSemantics(child: Container('));
  });

  test('UI-M14 device artwork and cards expose meaningful cosmetic labels', () {
    expect(screens, contains("label: '\$name cosmetic summoning device'"));
    expect(screens, contains("semanticLabel: '\$name, \${name == selected ? 'equipped' : 'owned'}, cosmetic summoning device'"));
  });
}
