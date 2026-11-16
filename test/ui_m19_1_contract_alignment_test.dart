import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M19.1 preserves legacy Court policy and new access workflow', () {
    final source = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();

    expect(source, contains("mode: 'DIRECT MATCH', courtSelectable: true"));
    expect(source, contains("const ArrangedMatchAccessScreen(mode: 'DIRECT MATCH')"));
    expect(source, contains('ArrangedMatchAccessScreen.directPreparation'));
    expect(source, contains('const summary = _PreparationPanel'));
  });
}
