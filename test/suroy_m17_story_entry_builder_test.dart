import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M17 Story entry passes destination builder to journey resume', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_story_mode_entry.dart',
    ).readAsStringSync();

    expect(source.contains('journeyBuilder'), isTrue);
    expect(source.contains('journeyBuilder: journeyBuilder'), isTrue);
  });
}
