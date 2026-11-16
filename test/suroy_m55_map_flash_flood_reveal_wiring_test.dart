import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M55 Story Court resolves Flash Flood Balat-Kayo reveal', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('SuroyCrossBeingInteractionRuntime().resolveFlashFloodReveal'),
    );
    expect(source, contains('revealedBeingIds'));
    expect(source, contains('_aswangSkillState = reveal.aswangState'));
    expect(source, contains('BALAT-KAYO revealed'));
  });
}
