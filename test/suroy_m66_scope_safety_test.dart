import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M66 stays Replay-only and does not mutate Story or Dula', () {
    final helper = File(
      'lib/features/suroy/replay/presentation/suroy_replay_objective_presentation.dart',
    ).readAsStringSync();
    final setup = File(
      'lib/features/suroy/replay/presentation/suroy_replay_screen.dart',
    ).readAsStringSync();

    for (final source in <String>[helper, setup]) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('saveCampaign'), isFalse);
      expect(source.contains('storyFlags'), isFalse);
      expect(source.contains('consumedCoinIds'), isFalse);
    }
  });
}
