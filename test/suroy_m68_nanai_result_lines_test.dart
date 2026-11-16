import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M68 outcome copy includes Nanai reactions without raw AI data', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_outcome.dart',
    ).readAsStringSync();

    expect(source, contains('nanaiLine:'));
    expect(source.contains('targetScore'), isFalse);
    expect(source.contains('pathWeight'), isFalse);
  });
}
