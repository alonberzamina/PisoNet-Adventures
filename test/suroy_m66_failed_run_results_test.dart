import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M66 summary can represent failed Replay objectives', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_screen.dart',
    ).readAsStringSync();

    expect(source, contains('completed || failed'));
    expect(source, contains('!completed && !failed'));
    expect(source, contains('outcome.title'));
    expect(source, contains("'RESULT FAILED'"));
  });
}
