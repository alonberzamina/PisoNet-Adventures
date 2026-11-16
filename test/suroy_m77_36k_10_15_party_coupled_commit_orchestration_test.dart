import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final screen = File(
    'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
  ).readAsStringSync();

  const startMarker =
      '// M77.36K.10.15: party-authoritative Davao commit orchestration.';
  const endMarker =
      '// M77.36K.10.15 END: helper only; committed call sites remain deferred.';
  final helperStart = screen.indexOf(startMarker);
  final helperEnd = screen.indexOf(endMarker, helperStart + 1);

  String helperBlock() {
    expect(helperStart, isNonNegative);
    expect(helperEnd, greaterThan(helperStart));
    return screen.substring(helperStart, helperEnd);
  }

  test('K.10.15 orchestration has movement and attack delegations', () {
    expect(
      RegExp(
        r'_saveCanonicalDavaoPartyAndRuntime\s*\(',
      ).allMatches(screen).length,
      12,
      reason:
          'Existing commits plus the lethal Story turn commit before progression.',
    );
    expect(
      RegExp(r'_saveCanonicalDavaoRuntime\s*\(').allMatches(screen).length,
      3,
      reason: 'Declaration, orchestration and guarded healthy legacy-load migration.',
    );
    expect(
      RegExp(r'_savePlayerParty\s*\(').allMatches(screen).length,
      7,
      reason: 'Existing declaration/call sites plus one orchestration call.',
    );
  });

  test('K.10.15 preserves the existing party contract and returns success', () {
    expect(screen, contains('Future<bool> _savePlayerParty() async'));
    const partyStart = 'Future<bool> _savePlayerParty() async {';
    const partyEnd = 'Future<void> _moveSelectedBeingTo(int targetHex) async {';
    final start = screen.indexOf(partyStart);
    final end = screen.indexOf(partyEnd, start + 1);
    expect(start, isNonNegative);
    expect(end, greaterThan(start));
    final partyHelper = screen.substring(start, end);
    expect(partyHelper, contains('widget.partyRepository.saveForMap('));
    expect(partyHelper, contains('mapId: widget.mapId'));
    expect(partyHelper, contains('traySignature: _loadedTraySignature'));
    expect(partyHelper, contains('party: _playerParty'));
    expect(
      partyHelper,
      contains("_blocked('Allied Being state could not be saved.')"),
    );
    expect(partyHelper, contains('return saved;'));
  });

  test('K.10.15 still rejects wrong identity before saving either owner', () {
    final helper = helperBlock();
    expect(
      helper,
      contains('if (!_canSaveCanonicalDavaoRuntime) return false;'),
    );

    final identityCheck = helper.indexOf('_canSaveCanonicalDavaoRuntime');
    final partySave = helper.indexOf('await _savePlayerParty()');
    final encounterSave = helper.indexOf('_saveCanonicalDavaoRuntime()');
    expect(identityCheck, isNonNegative);
    expect(partySave, greaterThan(identityCheck));
    expect(encounterSave, greaterThan(partySave));
  });

  test('K.10.15 saves party first and stops when party persistence fails', () {
    final helper = helperBlock();
    expect(helper, contains('final partySaved = await _savePlayerParty();'));
    expect(helper, contains('if (!partySaved) return false;'));
    expect(helper, contains('final saved = await _saveCanonicalDavaoRuntime();'));
    expect(helper, contains('if (!saved) return false;'));
    expect(helper.indexOf('if (!await _tryEnterDavaoTiyanak()) return false;'),
        greaterThan(helper.indexOf('if (!saved) return false;')));
    expect(helper, isNot(contains('partyRepository.saveForMap(')));
    expect(helper, isNot(contains('saveRuntime(')));
    expect(helper, isNot(contains('_playerParty =')));
    expect(helper, contains('if (mounted) setState(() {});'));
    expect(helper, contains('_canonicalDavaoPendingCommits--;'));
  });

  test('K.10.15 preserves architecture and presentation boundaries', () {
    final helper = helperBlock();
    expect(helper, isNot(contains('teleport')));
    expect(helper, isNot(contains('cinematic')));
    expect(helper, isNot(contains('Navigator')));
    expect(screen, isNot(contains('SuroyGabaBeingKind.manananggal')));
    expect(screen, isNot(contains("features/dula")));
  });
}
