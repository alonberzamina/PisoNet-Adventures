import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final screen = File(
    'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
  ).readAsStringSync();

  const startMarker =
      '// M77.36K.10.9.1: canonical Davao runtime capture bridge.';
  const endMarker = '// M77.36K.10.9.1 END: capture-only; no save trigger.';
  final helperStart = screen.indexOf(startMarker);
  final helperEnd = screen.indexOf(endMarker, helperStart + 1);

  test('K.10.9.1 bridge remains owned by one uncalled K.10.14 helper', () {
    expect(helperStart, isNonNegative);
    expect(helperEnd, greaterThan(helperStart));
    expect(
      RegExp(
        r'_captureCanonicalDavaoRuntime\s*\(',
      ).allMatches(screen).length,
      5,
      reason: 'Declaration, identity-gated save and authored destination snapshots.',
    );
    expect(
      screen,
      contains(
        "import '../data/suroy_book1_endgame_runtime_state_repository.dart';",
      ),
    );
    final helper = screen.substring(helperStart, helperEnd);
    expect(helper, contains('// ignore: unused_element'));
    expect(
      screen,
      contains('// M77.36K.10.14: identity-gated normal Story Davao save helper.'),
    );
  });

  test('K.10.9.1 captures every validated encounter runtime owner', () {
    final helper = screen.substring(helperStart, helperEnd);
    const mappings = <String>[
      'objective: _objectiveState',
      'pressure: _pressureState',
      'pveRuntime: _pveState',
      'combatTurn: _combatTurn',
      'pveStatus: _pveStatusState',
      'book1BossSkill: _book1BossSkillState',
      'aswangSkill: _aswangSkillState',
      'tikbalangSkill: _tikbalangSkillState',
      'kapreSkill: _kapreSkillState',
      'playerManananggalSkill: _manananggalSkillState',
      'sirenaSkill: _sirenaSkillState',
      'endgameActionsRemaining: _endgameActionsRemaining',
      'consumedOneShotIds: consumedOneShotIds',
    ];
    for (final mapping in mappings) {
      expect(helper, contains(mapping), reason: 'Missing mapping: $mapping');
    }

    expect(helper, contains('canonicalPhaseId: phase.name'));
    expect(
      helper,
      contains('SuroyBook1EndgamePhaseCatalog().definitionFor(phase).mapId'),
    );
    expect(helper, contains('widget.mapId != canonicalMapId'));
    expect(helper, contains('mapId: canonicalMapId'));
    expect(helper, contains('traySignature: _loadedTraySignature'));
    expect(helper, contains('saveRuntime('));
  });

  test('K.10.9.1 capture admits only supported canonical phase identities', () {
    final helper = screen.substring(helperStart, helperEnd);
    expect(
      helper,
      contains('SuroyBook1EndgamePhase.ch16DavaoArrival'),
    );
    expect(
      helper,
      contains('SuroyBook1EndgamePhase.ch16DavaoHoldGround'),
    );
    expect(helper, contains('widget.isEphemeralQa'));
    expect(helper, contains('_loadedTraySignature.isEmpty'));

    expect(helper, contains('ch16DavaoTiyanakBoss'));
    expect(helper, contains('ch16BiringanArrival'));
    expect(helper, contains('ch16BiringanHoldGround'));
    expect(helper, contains('ch16BiringanManananggalBoss'));
    expect(helper, contains('SuroyBook1EndgamePhase.ch17SiquijorHoldGround'));
    expect(
      RegExp(r'ch17[A-Za-z0-9_]+').allMatches(helper)
          .map((match) => match.group(0)).toSet(),
      equals(<String>{
        'ch17SiquijorHoldGround',
        'ch17SiquijorSirenaBoss',
        'ch17SiquijorSirenaDefeated',
        'ch17KapreDefeatCinematic',
      }),
      reason: 'Capture supports the approved Chapter17 hold, Sirena fight '
          'and resumable post-boss story checkpoints.',
    );
    expect(helper, isNot(contains('ch18')));
    expect(helper, isNot(contains('ch19')));
  });

  test('K.10.9.1 preserves resume ordering and architecture locks', () {
    final projection =
        screen.indexOf('projectCampaignForResume(startup.campaign)');
    final objectiveBinding = screen.indexOf(
      'SuroyStoryObjectiveRuntimeController().begin(',
      projection,
    );
    expect(projection, isNonNegative);
    expect(objectiveBinding, greaterThan(projection));
    expect(screen, isNot(contains('SuroyGabaBeingKind.manananggal')));
    expect(screen, isNot(contains("features/dula")));
  });
}
