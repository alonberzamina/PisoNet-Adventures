import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M68 has scenario-specific victory and failure outcome copy', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_outcome.dart',
    ).readAsStringSync();

    expect(source, contains('KEY RECOVERED'));
    expect(source, contains('GROUND HELD'));
    expect(source, contains('DAWN HELD'));
    expect(source, contains('LANTERN GUARDED'));
    expect(source, contains('BREAKTHROUGH'));
    expect(source, contains('RITUAL BROKEN'));
    expect(source, contains('POSITION OVERRUN'));
    expect(source, contains('ROUTE CLOSED'));
  });
}
