import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart';

void main() {
  test('M31 Hold Ground prototype adds no sacrifice or Coin consumption', () {
    const objective =
        SuroyBook1StoryObjectiveRegistry.firstHoldGroundObjective;

    expect(objective.wavesEnabled, isFalse);
    expect(objective.holdRounds, 3);

    final source = File(
      'lib/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart',
    ).readAsStringSync();

    expect(source.contains('consumedCoinIds'), isFalse);
    expect(source.contains('returnedToCore'), isFalse);
    expect(source.contains('consumeCoin'), isFalse);
    expect(source.toLowerCase().contains('tribute'), isFalse);
  });
}
