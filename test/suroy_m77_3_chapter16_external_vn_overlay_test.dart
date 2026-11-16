import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.3 VN remains an external overlay above the live court', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final start = screen.indexOf('Widget _buildChapter16SiquijorQaScene');
    final end = screen.indexOf('static void _noopChapter16Feedback', start);
    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));
    final chapter16 = screen.substring(start, end);

    expect(chapter16, contains('child: Stack('));
    expect(chapter16, contains('child: SuroyPixelCourt('));
    expect(chapter16, contains('child: _Chapter16Scene1OpeningCutscene('));
    expect(chapter16, isNot(contains('overlayBuilder:')));
    expect(screen, contains("key: const Key('m77_10_scene1_live_court_background')"));
    expect(screen, contains("key: const Key('m77_10_scene1_ocean_to_party_pan')"));
  });
}
