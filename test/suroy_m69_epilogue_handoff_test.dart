import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M69 epilogue exposes Free Suroy only on completed campaign', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_story_mode_entry.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m69_enter_free_suroy')"));
    expect(source, contains('campaign.freeSuroyUnlocked &&'));
    expect(source, contains('campaign.campaignCompleted'));
    expect(source, contains('openFreeSuroy('));
  });
}
