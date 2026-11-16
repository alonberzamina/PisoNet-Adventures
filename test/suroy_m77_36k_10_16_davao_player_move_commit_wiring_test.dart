import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final screen = File(
    'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
  ).readAsStringSync();

  const eligibilityStart =
      '// M77.36K.10.16: shared canonical Davao save eligibility.';
  const eligibilityEnd =
      '// M77.36K.10.16 END: shared save eligibility.';

  String eligibilityBlock() {
    final start = screen.indexOf(eligibilityStart);
    final end = screen.indexOf(eligibilityEnd, start + 1);
    expect(start, isNonNegative);
    expect(end, greaterThan(start));
    return screen.substring(start, end);
  }

  String movementBlock() {
    const startToken =
        'Future<void> _moveSelectedBeingTo(int targetHex) async {';
    const endToken = 'String? get _selectedActiveGabaEnemyId {';
    final start = screen.indexOf(startToken);
    final end = screen.indexOf(endToken, start + 1);
    expect(start, isNonNegative);
    expect(end, greaterThan(start));
    return screen.substring(start, end);
  }

  test('K.10.16 centralizes exact canonical Davao movement eligibility', () {
    final eligibility = eligibilityBlock();
    expect(
      RegExp(r'bool get _canSaveCanonicalDavaoRuntime\b')
          .allMatches(screen)
          .length,
      1,
    );
    expect(
      eligibility,
      contains('if (!widget.storyFacing || widget.isEphemeralQa)'),
    );
    expect(
      eligibility,
      contains('SuroyBook1EndgameRuntimeReconstructionAdapter()'),
    );
    expect(eligibility, contains('.resolve(_campaign)'));
    expect(eligibility, contains('canonicalRuntimeResolution?.phase'));
    expect(
      eligibility,
      contains('_supportsCanonicalDavaoRuntimePhase(phase)'),
    );
    expect(eligibility, contains('definitionFor(phase).mapId'));
    expect(eligibility, contains('_loadedTraySignature.isNotEmpty'));
    expect(eligibility, contains('widget.mapId == canonicalMapId'));
  });

  test('K.10.16 wires exactly two completed player-move commit paths', () {
    final movement = movementBlock();
    expect(
      RegExp(
        r'await _saveCanonicalDavaoPartyAndRuntime\s*\(\s*\);',
      ).allMatches(movement).length,
      2,
    );
    expect(
      RegExp(r'await _savePlayerParty\s*\(\s*\);')
          .allMatches(movement)
          .length,
      2,
      reason: 'Noncanonical movement retains its existing party-only save.',
    );
    expect(
      RegExp(
        r'if \(_canSaveCanonicalDavaoRuntime\) \{\s*'
        r'await _saveCanonicalDavaoPartyAndRuntime\(\);\s*'
        r'\} else \{\s*await _savePlayerParty\(\);\s*\}',
      ).allMatches(movement).length,
      2,
    );
    expect(
      RegExp(
        r'_saveCanonicalDavaoPartyAndRuntime\s*\(',
      ).allMatches(screen).length,
      12,
      reason:
          'Existing commits plus the lethal Story turn commit before progression.',
    );
  });

  test('K.10.16 saves after movement/action mutation and before discovery', () {
    final movement = movementBlock();
    final firstConsume = movement.indexOf('_consumePlayerMoveAction(selectedId)');
    final firstCommit = movement.indexOf(
      'await _saveCanonicalDavaoPartyAndRuntime();',
      firstConsume,
    );
    final firstDiscovery = movement.indexOf(
      'await _commitEndgameBeingDiscovery(selectedId, targetHex);',
      firstCommit,
    );
    expect(firstConsume, isNonNegative);
    expect(firstCommit, greaterThan(firstConsume));
    expect(firstDiscovery, greaterThan(firstCommit));

    final secondConsume = movement.indexOf(
      '_consumePlayerMoveAction(selectedId)',
      firstConsume + 1,
    );
    final secondCommit = movement.indexOf(
      'await _saveCanonicalDavaoPartyAndRuntime();',
      firstCommit + 1,
    );
    final secondDiscovery = movement.indexOf(
      'await _commitEndgameBeingDiscovery(selectedId, targetHex);',
      firstDiscovery + 1,
    );
    expect(secondConsume, greaterThan(firstConsume));
    expect(secondCommit, greaterThan(secondConsume));
    expect(secondDiscovery, greaterThan(secondCommit));
  });

  test('K.10.16 keeps QA fallback while K.10.18 owns attack wiring', () {
    final movement = movementBlock();
    expect(movement, contains('await _savePlayerParty();'));
    expect(screen, contains('if (widget.isEphemeralQa) return false;'));
    expect(
      RegExp(r'_saveCanonicalDavaoRuntime\s*\(').allMatches(screen).length,
      3,
    );
    expect(
      RegExp(r'_savePlayerParty\s*\(').allMatches(screen).length,
      7,
    );
    expect(screen, isNot(contains('SuroyGabaBeingKind.manananggal')));
    expect(screen, isNot(contains("features/dula")));
  });
}
