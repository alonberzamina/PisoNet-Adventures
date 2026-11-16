import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M24 final battle uses the reusable M22 Story Panel host', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_bakunawa_final_battle_screen.dart',
    ).readAsStringSync();
    final binder = File(
      'lib/features/suroy/presentation/suroy_bakunawa_story_panels.dart',
    ).readAsStringSync();

    expect(screen.contains('StoryPanelHost('), isTrue);
    expect(screen.contains('StoryPanelController'), isTrue);
    expect(screen.contains('SuroyBakunawaStoryPanelBinder().select'), isTrue);

    expect(
      binder.contains('StoryPanelSemanticEvent.bossPhaseChanged'),
      isTrue,
    );
    expect(binder.contains('StoryPanelSemanticEvent.victory'), isTrue);
    expect(binder.contains('StoryPanelSemanticEvent.defeat'), isTrue);
  });
}
