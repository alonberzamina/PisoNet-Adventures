import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AI-M2.1 legal enumerator encloses continue statements in blocks', () {
    final source = File(
      'lib/features/dula/ai/dula_legal_action_enumerator.dart',
    ).readAsStringSync();

    expect(RegExp(r'\)\s*continue;').hasMatch(source), isFalse);
  });
}
