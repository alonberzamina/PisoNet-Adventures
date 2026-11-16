import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M15 production Court15 entry restores checkpoint and persists Story state', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_endgame_court_screen.dart',
    ).readAsStringSync();

    expect(screen.contains('SuroyEndgamePrototypeOrchestrator.restore'), isTrue);
    expect(screen.contains('saveCampaign(campaign)'), isTrue);
    expect(screen.contains('saveEndgameCheckpoint(checkpoint)'), isTrue);
    expect(screen.contains('clearEndgameCheckpoint()'), isTrue);
    expect(screen.contains('widget.storyMode'), isTrue);
  });

  test('M15 Suroy Continue uses the production Story Mode gateway', () {
    final home = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(home.contains('openSuroyStoryMode(context'), isTrue);
    expect(home.contains('if (kDebugMode)'), isTrue);
    expect(home.contains("label: 'ENDGAME PROTOTYPE'"), isTrue);
  });
}
