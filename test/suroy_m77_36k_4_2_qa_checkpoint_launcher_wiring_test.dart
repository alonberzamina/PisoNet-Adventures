import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.36K.4.2 QA launcher exposes every canonical phase visibly', () {
    final qa = File(
      'lib/features/suroy/presentation/suroy_endgame_qa_launcher.dart',
    ).readAsStringSync();

    const phaseTokens = <String>[
      'SuroyBook1EndgamePhase.ch16SiquijorPreTeleport',
      'SuroyBook1EndgamePhase.ch16DavaoArrival',
      'SuroyBook1EndgamePhase.ch16DavaoHoldGround',
      'SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss',
      'SuroyBook1EndgamePhase.ch16BiringanArrival',
      'SuroyBook1EndgamePhase.ch16BiringanHoldGround',
      'SuroyBook1EndgamePhase.ch16BiringanManananggalBoss',
      'SuroyBook1EndgamePhase.ch16SiquijorReturn',
      'SuroyBook1EndgamePhase.ch17SiquijorHoldGround',
      'SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss',
      'SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated',
      'SuroyBook1EndgamePhase.ch17KapreDefeatCinematic',
      'SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand',
      'SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic',
      'SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal',
      'SuroyBook1EndgamePhase.ch19KaptanTributeCinematic',
    ];

    expect(qa.contains("subtitle: 'Canonical phase checkpoint'"), isTrue);
    expect(qa.contains('static void _openCanonical('), isTrue);

    for (final token in phaseTokens) {
      expect(qa.contains(token), isTrue, reason: 'Missing QA phase: $token');
    }
  });

  test('M77.36K.4.2 Story screen accepts canonical QA phase', () {
    final story = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      story.contains('final SuroyBook1EndgamePhase? qaCanonicalPhase;'),
      isTrue,
    );
    expect(story.contains('_loadCanonicalPhaseQaPreset'), isTrue);
    expect(story.contains("currentStoryNodeId: 'qa_canonical_phase'"), isTrue);
    expect(
      story.contains('qaPreset: SuroyEndgameQaPreset.canonicalPhase'),
      isFalse,
      reason: 'QA preset creation belongs in launcher, not live Story logic.',
    );
  });

  test('M77.36K.4.2 QA launcher owns canonical QA preset creation', () {
    final qa = File(
      'lib/features/suroy/presentation/suroy_endgame_qa_launcher.dart',
    ).readAsStringSync();

    expect(
      qa.contains('qaPreset: SuroyEndgameQaPreset.canonicalPhase'),
      isTrue,
    );
    expect(qa.contains('qaCanonicalPhase: checkpoint.phase'), isTrue);
  });
}
