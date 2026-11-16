import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final screen = File(
    'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
  ).readAsStringSync();

  const startMarker =
      '// M77.36K.10.11.2: normal Continue Story Davao runtime restore.';
  const endMarker =
      '// M77.36K.10.11.2 END: normal resume only; save triggers remain deferred.';
  final wiringStart = screen.indexOf(startMarker);
  final wiringEnd = screen.indexOf(endMarker, wiringStart + 1);

  String wiringBlock() {
    expect(wiringStart, isNonNegative);
    expect(wiringEnd, greaterThan(wiringStart));
    return screen.substring(wiringStart, wiringEnd);
  }

  test('K.10.11.2 loads after projection and tray identity', () {
    final projection =
        screen.indexOf('projectCampaignForResume(startup.campaign)');
    final trayIdentity =
        screen.indexOf('_loadedTraySignature = suroyTray.signature;');
    final loader = screen.indexOf(
      'await _loadCanonicalDavaoRuntime(canonicalPhase)',
    );
    final objectiveBinding = screen.indexOf(
      'SuroyBook1StoryObjectiveRegistry().resolve(_campaign)',
      loader,
    );
    final apply = screen.indexOf(
      '_applyCanonicalDavaoRuntime(',
      objectiveBinding,
    );

    expect(projection, isNonNegative);
    expect(trayIdentity, greaterThan(projection));
    expect(loader, greaterThan(trayIdentity));
    expect(objectiveBinding, greaterThan(loader));
    expect(apply, greaterThan(objectiveBinding));
  });

  test('K.10.11.2 retains one normal load and permits QA atomic apply', () {
    expect(
      RegExp(r'_loadCanonicalDavaoRuntime\s*\(').allMatches(screen).length,
      2,
      reason: 'Exactly one declaration and one normal Continue call are allowed.',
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
          'Two movement calls, attack commit and automatic round commit share the helper.',
    );
    expect(screen, contains('if (widget.isEphemeralQa ||'));
    expect(
      screen,
      contains(
        '// M77.36K.10.12: canonical QA fresh runtime atomic-apply convergence.',
      ),
    );
  });

  test('K.10.11.2 binds objective without advancing restored state', () {
    final wiring = wiringBlock();
    final load = wiring.indexOf(
      'await _loadCanonicalDavaoRuntime(canonicalPhase)',
    );
    final bind = wiring.indexOf(
      'SuroyBook1StoryObjectiveRegistry().resolve(_campaign)',
    );
    final apply = wiring.indexOf('_applyCanonicalDavaoRuntime(');
    final fallback = wiring.indexOf(
      'if (!appliedCanonicalDavaoRuntime && !_isSiquijorSiege)',
    );
    expect(fallback, greaterThan(apply),
        reason: 'Missing siege snapshots must not begin a fresh objective.');
    final begin = wiring.indexOf(
      'SuroyStoryObjectiveRuntimeController().begin(',
      fallback,
    );
    final freshTurn = wiring.indexOf('SuroyPveTurnState.begin(', fallback);

    expect(load, isNonNegative);
    expect(bind, greaterThan(load));
    expect(apply, greaterThan(bind));
    expect(fallback, greaterThan(apply));
    expect(begin, greaterThan(fallback));
    expect(freshTurn, greaterThan(begin));
    expect(wiring, contains('authoredBinding?.objective'));
    expect(wiring, isNot(contains('authoredBinding?.definition')));
    expect(
      wiring.substring(0, fallback),
      isNot(contains('SuroyStoryObjectiveRuntimeController().begin(')),
      reason: 'A restored objective must never be freshly begun first.',
    );
  });

  test('K.10.11.2 preserves fallback and architecture locks', () {
    final wiring = wiringBlock();
    expect(wiring, contains('canonicalRuntimeResolution?.phase'));
    expect(wiring, contains('restoredCanonicalDavaoRuntime != null'));
    expect(wiring, contains('if (!mounted) return;'));
    expect(wiring, isNot(contains('_loadCanonicalPhaseQaPreset')));
    expect(wiring, isNot(contains('_captureCanonicalDavaoRuntime')));
    expect(wiring, isNot(contains('saveRuntime(')));
    expect(wiring, isNot(contains('teleport')));
    expect(wiring, isNot(contains('cinematic')));
    expect(screen, isNot(contains('SuroyGabaBeingKind.manananggal')));
    expect(screen, isNot(contains("features/dula")));
  });
}
