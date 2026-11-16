import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final screen = File(
    'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
  ).readAsStringSync();

  const startMarker =
      '// M77.36K.10.10.1: Davao identity-checked load and atomic apply.';
  const endMarker =
      '// M77.36K.10.10.1 END: helpers only; no live restore call site.';
  final helperStart = screen.indexOf(startMarker);
  final helperEnd = screen.indexOf(endMarker, helperStart + 1);

  String helperBlock() {
    expect(helperStart, isNonNegative);
    expect(helperEnd, greaterThan(helperStart));
    return screen.substring(helperStart, helperEnd);
  }

  test('K.10.10.1 helper survives K.10.12 QA atomic apply convergence', () {
    final helper = helperBlock();
    expect(
      RegExp(r'_loadCanonicalDavaoRuntime\s*\(').allMatches(screen).length,
      2,
      reason: 'K.10.11.2 adds exactly one normal Continue load call site.',
    );
    expect(
      RegExp(r'_applyCanonicalDavaoRuntime\s*\(').allMatches(screen).length,
      9,
      reason: 'K58 adds canonical Sirena QA atomic apply to the eight existing sites.',
    );
    expect(
      RegExp(
        r'// ignore: unused_element\r?\n\s*'
        r'Future<SuroyBook1EndgameDecodedRuntimeState\?> '
        r'_loadCanonicalDavaoRuntime\(',
      ).hasMatch(helper),
      isTrue,
      reason: 'The suppression must immediately precede the method-name line.',
    );
    expect(
      screen,
      contains(
        "import '../data/suroy_book1_endgame_runtime_state_codec.dart';",
      ),
    );
    expect(
      screen,
      contains(
        '// M77.36K.10.11.2: normal Continue Story Davao runtime restore.',
      ),
    );
    expect(
      screen,
      contains(
        '// M77.36K.10.12: canonical QA fresh runtime atomic-apply convergence.',
      ),
    );
  });

  test('K48 additional atomic apply belongs to committed Siquijor entry', () {
    final start = screen.indexOf('Future<void> _tryEnterSiquijorSiege()');
    expect(start, isNonNegative);
    final end = screen.indexOf('// K37:', start);
    expect(end, greaterThan(start));
    final entry = screen.substring(start, end);
    expect(RegExp(r'_applyCanonicalDavaoRuntime\s*\(')
        .allMatches(entry).length, 1);
    expect(entry, contains('if (!widget.isEphemeralQa)'));
    final commit = entry.indexOf('await SuroyBook1SiquijorSiegeArrivalService(');
    final apply = entry.indexOf('_applyCanonicalDavaoRuntime(');
    expect(commit, isNonNegative);
    expect(apply, greaterThan(commit));
    expect(entry, contains('phase: SuroyBook1SiquijorSiegeFactory.phase'));
    expect(entry, contains('restored: arrival.runtime'));
  });

  test('K.10.10.1 rejects phase map tray QA and incomplete identities', () {
    final helper = helperBlock();
    expect(helper, contains('SuroyBook1EndgamePhase.ch16DavaoArrival'));
    expect(helper, contains('SuroyBook1EndgamePhase.ch16DavaoHoldGround'));
    expect(helper, contains('restored.canonicalPhaseId == phase.name'));
    expect(helper, contains('restored.mapId == canonicalMapId'));
    expect(helper, contains('restored.traySignature == _loadedTraySignature'));
    expect(helper, contains('widget.mapId == canonicalMapId'));
    expect(helper, contains('widget.isEphemeralQa'));
    expect(helper, contains('_loadedTraySignature.isEmpty'));
    expect(helper, contains('loadForPhase(phase.name)'));
    expect(helper, contains('_hasCompleteCanonicalDavaoRuntime'));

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
      reason: 'Only the approved Chapter17 hold, Sirena fight and resumable '
          'post-boss story checkpoints are supported.',
    );
    // Keep the original Davao/Biringan/Chapter 17 phase gate narrow. Later
    // Chapter 18 and 19 resume branches live in the separate story gate.
    final originalPhaseGate = helper.substring(
      helper.indexOf('bool _supportsCanonicalDavaoRuntimePhase('),
      helper.indexOf('bool _matchesCanonicalDavaoRuntimeIdentity('),
    );
    expect(originalPhaseGate, isNot(contains('ch18')));
    expect(originalPhaseGate, isNot(contains('ch19')));
    expect(helper,
        contains('phase == SuroyBook1EndgamePhase.ch19KaptanTributeCinematic'));
  });

  test('K.10.10.1 atomically applies every encounter owner and one-shot IDs',
      () {
    final helper = helperBlock();
    expect(RegExp(r'setState\s*\(\s*\(\)\s*\{').allMatches(helper).length, 1);
    const assignments = <String>[
      '_objectiveState = restored.objective',
      '_pressureState = restored.pressure!',
      '_pveState = restored.pveRuntime!',
      '_combatTurn = restored.combatTurn!',
      '_pveStatusState = restored.pveStatus!',
      '_book1BossSkillState = restored.book1BossSkill!',
      '_aswangSkillState = restored.aswangSkill!',
      '_tikbalangSkillState = restored.tikbalangSkill!',
      '_kapreSkillState = restored.kapreSkill!',
      '_manananggalSkillState = restored.playerManananggalSkill!',
      '_sirenaSkillState = restored.sirenaSkill!',
      '_endgameActionsRemaining = restored.endgameActionsRemaining!',
      '_consumedCanonicalOneShotIds = Set<String>.unmodifiable(',
    ];
    for (final assignment in assignments) {
      expect(
        helper,
        contains(assignment),
        reason: 'Missing atomic assignment: $assignment',
      );
    }
    expect(helper, isNot(contains('_playerParty =')));
    expect(helper, isNot(contains('saveRuntime(')));
  });

  test('K.10.10.1 retains capture-only and resume architecture locks', () {
    expect(
      RegExp(r'_captureCanonicalDavaoRuntime\s*\(').allMatches(screen).length,
      5,
      reason: 'K58 adds Sirena destination capture before its checkpoint write.',
    );
    expect(
      RegExp(r'_saveCanonicalDavaoRuntime\s*\(').allMatches(screen).length,
      3,
      reason: 'Declaration, K.10.15 delegation and guarded healthy legacy-load migration.',
    );
    expect(
      RegExp(
        r'_saveCanonicalDavaoPartyAndRuntime\s*\(',
      ).allMatches(screen).length,
      12,
      reason:
          'Existing commits plus the lethal Story turn commit before progression.',
    );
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
