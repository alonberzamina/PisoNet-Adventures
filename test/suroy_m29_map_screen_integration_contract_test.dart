import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M29 actual Book 1 map screen hosts the Story objective runtime', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyObjectiveDefinition? objectiveDefinition'));
    expect(source, contains('SuroyStoryObjectiveHud('));
    expect(source, contains('_runObjectiveInteraction'));
    expect(source, contains('_holdObjectivePosition'));
    expect(source, contains('_commitObjectiveCompletion'));
    expect(source, contains('SuroyStoryObjectiveCampaignBridge'));
  });
}
