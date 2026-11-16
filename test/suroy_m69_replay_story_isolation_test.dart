import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M69 Free Suroy gateway does not mutate campaign Story state', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_free_mode_entry.dart',
    ).readAsStringSync();

    expect(source.contains('saveCampaign'), isFalse);
    expect(source.contains('storyFlags'), isFalse);
    expect(source.contains('copyWith('), isFalse);
    expect(source.contains('freeSuroyUnlocked ='), isFalse);
  });
}
