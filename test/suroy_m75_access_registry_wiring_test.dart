import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M75 Biringan arrival contract remains represented after M76 authoring', () {
    final source = File(
      'lib/features/suroy/domain/suroy_book1_story_access_registry.dart',
    ).readAsStringSync();

    // M75 introduced the Biringan arrival reveal. M76 legitimately upgraded
    // that temporary transition profile into the authored Hold Ground profile.
    expect(source, contains('book1.biringan.endgame_hold_ground'));
    expect(
      source,
      contains('SuroyBook1EndgameBiringanProfile.initialRevealHexes'),
    );

    // Story still does not expose a player-facing Biringan map-selection label.
    expect(source.contains("label: 'BIRINGAN'"), isFalse);
  });
}
