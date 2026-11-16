import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final screen = File(
    'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
  ).readAsStringSync();

  const startMarker =
      '// M77.36K.10.14: identity-gated normal Story Davao save helper.';
  const endMarker =
      '// M77.36K.10.14 END: helper only; committed call sites remain deferred.';
  final helperStart = screen.indexOf(startMarker);
  final helperEnd = screen.indexOf(endMarker, helperStart + 1);

  String helperBlock() {
    expect(helperStart, isNonNegative);
    expect(helperEnd, greaterThan(helperStart));
    return screen.substring(helperStart, helperEnd);
  }

  test('K.10.14 save delegates cover commits and guarded healthy legacy load', () {
    expect(
      RegExp(r'_saveCanonicalDavaoRuntime\s*\(').allMatches(screen).length,
      3,
      reason: 'Declaration, K.10.15 delegation and guarded healthy legacy-load migration.',
    );
    expect(
      RegExp(r'_captureCanonicalDavaoRuntime\s*\(').allMatches(screen).length,
      5,
      reason: 'Capture declaration, save-helper delegation and authored destinations.',
    );
    expect(
      RegExp(r'_loadCanonicalDavaoRuntime\s*\(').allMatches(screen).length,
      2,
    );
    expect(
      RegExp(r'_applyCanonicalDavaoRuntime\s*\(').allMatches(screen).length,
      9,
    );
    expect(
      RegExp(
        r'_saveCanonicalDavaoPartyAndRuntime\s*\(',
      ).allMatches(screen).length,
      12,
      reason:
          'Existing commits plus the lethal Story turn commit before progression.',
    );
    expect(
      screen,
      contains(
        '// M77.36K.10.15: party-authoritative Davao commit orchestration.',
      ),
    );
    expect(
      screen,
      contains('// M77.36K.10.16: shared canonical Davao save eligibility.'),
    );
  });

  test('K.10.14 derives current canonical phase and rejects wrong identity', () {
    final helper = helperBlock();
    expect(helper, contains('if (!widget.storyFacing || widget.isEphemeralQa)'));
    expect(
      helper,
      contains('SuroyBook1EndgameRuntimeReconstructionAdapter()'),
    );
    expect(helper, contains('.resolve(_campaign)'));
    expect(helper, contains('canonicalRuntimeResolution?.phase'));
    expect(helper, contains('_supportsCanonicalDavaoRuntimePhase(phase)'));
    expect(helper, contains('definitionFor(phase).mapId'));
    expect(helper, contains('widget.mapId != canonicalMapId'));
    expect(helper, contains('_loadedTraySignature.isEmpty'));
  });

  test('K.10.14 reuses capture bridge and preserves consumed one-shots', () {
    final helper = helperBlock();
    expect(helper, contains('await _captureCanonicalDavaoRuntime('));
    expect(helper, contains('phase: phase'));
    expect(
      helper,
      contains('consumedOneShotIds: _consumedCanonicalOneShotIds'),
    );
    expect(helper, isNot(contains('saveRuntime(')));
    expect(helper, isNot(contains('_savePlayerParty(')));
    expect(helper, isNot(contains('_playerParty =')));
  });

  test('K.10.14 surfaces failed writes without adding gameplay behavior', () {
    final helper = helperBlock();
    expect(helper, contains('if (!saved && mounted)'));
    expect(helper, contains('_persistenceWarning ='));
    expect(helper, contains('return saved;'));
    expect(helper, isNot(contains('teleport')));
    expect(helper, isNot(contains('cinematic')));
    expect(helper, isNot(contains('Navigator')));
    expect(helper, isNot(contains('SuroyGabaBeingKind.manananggal')));
    expect(screen, isNot(contains("features/dula")));
  });
}
