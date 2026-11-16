import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M71 reuses canonical Usok Punso and Flash Flood runtimes', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyKapreSkillRuntime().useUsok'));
    expect(source, contains('SuroyDuwendeSkillRuntime().usePunso'));
    expect(source, contains('SuroySirenaSkillRuntime().useFlashFlood'));
    expect(source, contains('resolveFlashFloodReveal'));
  });
}
