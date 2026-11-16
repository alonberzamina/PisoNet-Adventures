import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M22.3 removes frame shadow overlays from Dula artwork only', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source, contains('this.overlayShadow = true'));
    expect(source, contains('boxShadow: overlayShadow'));
    expect(
      RegExp(r'overlayShadow: false').allMatches(source).length,
      7,
    );
    expect(source, contains('Color(0x66000000)'));
    expect(source, contains('Color(0x337A4B0C)'));
    expect(source, isNot(contains('_DulaArtworkClarity')));
  });
}