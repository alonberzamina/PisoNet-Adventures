import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M17.6.1 uses compact route information controls', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source, contains('width: 34'));
    expect(source, contains('height: 34'));
    expect(source, contains('size: 16'));
    expect(source, contains('EdgeInsets.fromLTRB(12, 5, 12, 5)'));
    expect(source, contains('const SizedBox(height: 3)'));
  });
}
