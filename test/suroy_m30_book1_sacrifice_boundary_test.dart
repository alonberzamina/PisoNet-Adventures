import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart';

void main() {
  test('M30 authored Search objective does not encode sacrifice mechanics', () {
    const objective = SuroyBook1StoryObjectiveRegistry.firstSearchObjective;

    expect(objective.itemId, 'book1_missing_item');
    expect(objective.wavesEnabled, isFalse);

    final registry = File(
      'lib/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart',
    ).readAsStringSync();

    expect(registry.contains('consumedCoinIds'), isFalse);
    expect(registry.contains('returnedToCore'), isFalse);
    expect(registry.contains('consumeCoin'), isFalse);
    expect(registry.contains('Tribute'), isFalse);
  });
}
