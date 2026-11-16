import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('route cards retain separate artwork and information regions', () {
    final source = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();
    expect(source, contains('constraints: const BoxConstraints(minHeight: 86)'));
    expect(source, isNot(contains('height: 86')));
    expect(source, contains('role: AccessibilityTextRole.tactical'));
    expect(source, contains('child: SizedBox.expand('));
    expect(source, contains('mainAxisExtent: spec.isLandscape ? (cards.length == 2 ? 380 : 285) : 300'));
    expect(source, contains('width: 34'));
    expect(source, contains('height: 34'));
  });
}
