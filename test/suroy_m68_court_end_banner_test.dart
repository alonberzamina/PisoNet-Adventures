import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M68 Court clearly announces ended run before results', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m68_run_end_banner')"));
    expect(source, contains('m68_run_end_title'));
    expect(source, contains('SuroyReplayOutcomeRuntime()'));
  });
}
