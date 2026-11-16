import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('route artwork remains free from tint overlays', () {
    final source = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();
    expect(source, contains('child: SizedBox.expand('));
    expect(source, isNot(contains('stops: [0, .55, .76, 1]')));
    expect(source, isNot(contains('Color(0x38D39A3B)')));
  });
}
