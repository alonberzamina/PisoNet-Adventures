import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M69 locked state explains Story completion requirement', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_story_mode_entry.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m69_free_suroy_locked')"));
    expect(
      source,
      contains('Complete Book 1 Story Mode to unlock Free Suroy.'),
    );
  });
}
