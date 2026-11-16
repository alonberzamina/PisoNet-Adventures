import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M68 results surface scenario outcome and Nanai reaction', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_screen.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m68_nanai_result_feedback')"));
    expect(source, contains("Key('m68_nanai_result_line')"));
    expect(source, contains('outcome.nanaiLine'));
    expect(source, contains("'RESULT VICTORY'"));
    expect(source, contains("'RESULT FAILED'"));
  });
}
