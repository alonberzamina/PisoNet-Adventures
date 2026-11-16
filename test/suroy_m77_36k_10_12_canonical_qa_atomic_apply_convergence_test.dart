import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final screen = File(
    'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
  ).readAsStringSync();

  const startMarker =
      '// M77.36K.10.12: canonical QA fresh runtime atomic-apply convergence.';
  const endMarker =
      '// M77.36K.10.12 END: fresh QA only; no storage load or save.';
  final qaLoaderStart = screen.indexOf('void _loadCanonicalPhaseQaPreset(');
  final qaLoaderEnd = screen.indexOf('\n  void ', qaLoaderStart + 1);
  final convergenceStart = screen.indexOf(startMarker, qaLoaderStart);
  final convergenceEnd = screen.indexOf(endMarker, convergenceStart + 1);

  String convergenceBlock() {
    expect(qaLoaderStart, isNonNegative);
    expect(qaLoaderEnd, greaterThan(qaLoaderStart));
    expect(convergenceStart, greaterThan(qaLoaderStart));
    expect(convergenceEnd, greaterThan(convergenceStart));
    expect(convergenceEnd, lessThan(qaLoaderEnd));
    return screen.substring(convergenceStart, convergenceEnd);
  }

  test('K.10.12.1 applies after the multiline authored QA adapter', () {
    final qaLoader = screen.substring(qaLoaderStart, qaLoaderEnd);
    final reconstruction = qaLoader.indexOf(
      '_reconstructAuthoredEndgameRuntime(',
    );
    final decoded = qaLoader.indexOf(
      'SuroyBook1EndgameDecodedRuntimeState(',
      reconstruction,
    );
    final apply = qaLoader.indexOf(
      '_applyCanonicalDavaoRuntime(',
      decoded,
    );

    expect(
      RegExp(
        r'SuroyBook1EndgameRuntimeReconstructionAdapter\(\)\s*'
        r'\.resolve\s*\(_campaign\)',
      ).hasMatch(qaLoader),
      isTrue,
      reason: 'Adapter resolution may wrap before .resolve on Windows.',
    );
    expect(qaLoader, contains('canonicalRuntimeResolution.authoredRuntimeSeed'));
    expect(reconstruction, isNonNegative);
    expect(decoded, greaterThan(reconstruction));
    expect(apply, greaterThan(decoded));
    expect(
      qaLoader,
      contains('_supportsCanonicalDavaoRuntimePhase(phase)'),
    );
  });

  test('K.10.12 maps every current encounter owner into the atomic apply', () {
    final convergence = convergenceBlock();
    const mappings = <String>[
      'canonicalPhaseId: phase.name',
      'mapId: definition.mapId',
      'traySignature: _loadedTraySignature',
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
      'consumedOneShotIds: const <String>{}',
    ];
    for (final mapping in mappings) {
      expect(
        convergence,
        contains(mapping),
        reason: 'Missing fresh QA runtime mapping: $mapping',
      );
    }
    expect(convergence, contains('if (!appliedCanonicalDavaoQaRuntime)'));
    expect(convergence, contains('throw StateError('));
  });

  test('K.10.12 canonical QA never reads or writes player runtime storage', () {
    final convergence = convergenceBlock();
    expect(convergence, isNot(contains('_loadCanonicalDavaoRuntime')));
    expect(convergence, isNot(contains('loadForPhase(')));
    expect(convergence, isNot(contains('saveRuntime(')));
    expect(convergence, isNot(contains('_captureCanonicalDavaoRuntime')));
    expect(convergence, isNot(contains('_playerParty =')));
    expect(convergence, isNot(contains('teleport')));
    expect(convergence, isNot(contains('cinematic')));

    expect(
      RegExp(r'_loadCanonicalDavaoRuntime\s*\(').allMatches(screen).length,
      2,
      reason: 'QA must not add a stored-player-runtime load call.',
    );
    expect(
      RegExp(r'_applyCanonicalDavaoRuntime\s*\(').allMatches(screen).length,
      9,
      reason: 'K58 adds canonical Sirena QA atomic apply.',
    );
    expect(
      RegExp(r'_captureCanonicalDavaoRuntime\s*\(').allMatches(screen).length,
      5,
      reason: 'K58 adds the Sirena destination capture.',
    );
    expect(
      RegExp(r'_saveCanonicalDavaoRuntime\s*\(').allMatches(screen).length,
      3,
      reason: 'K.10.15 commit and guarded healthy legacy-load migration delegate to save.',
    );
    expect(
      RegExp(
        r'_saveCanonicalDavaoPartyAndRuntime\s*\(',
      ).allMatches(screen).length,
      12,
      reason:
          'Canonical QA remains isolated from movement, attack and round persistence calls.',
    );
  });

  test('K.10.12 remains Davao-only and preserves architecture locks', () {
    final convergence = convergenceBlock();
    expect(
      convergence,
      contains('_supportsCanonicalDavaoRuntimePhase(phase)'),
    );
    expect(convergence, isNot(contains('ch16DavaoTiyanakBoss')));
    expect(convergence, isNot(contains('ch16Biringan')));
    expect(convergence, isNot(contains('ch17')));
    expect(convergence, isNot(contains('ch18')));
    expect(convergence, isNot(contains('ch19')));
    expect(screen, isNot(contains('SuroyGabaBeingKind.manananggal')));
    expect(screen, isNot(contains("features/dula")));
  });
}
