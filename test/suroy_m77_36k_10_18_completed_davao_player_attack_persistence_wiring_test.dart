import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final screen = File(
    'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
  ).readAsStringSync();
  final lines = screen.split(RegExp(r'\r\n|\n|\r'));

  const helperStart =
      '// M77.36K.10.18: completed canonical Davao player-attack commit.';
  const helperEnd =
      '// M77.36K.10.18 END: completed player-attack commit.';

  String helperBlock() {
    final start = screen.indexOf(helperStart);
    final end = screen.indexOf(helperEnd, start + 1);
    expect(start, isNonNegative);
    expect(end, greaterThan(start));
    return screen.substring(start, end);
  }

  List<int> attackConsumeLines() => <int>[
        for (var index = 0; index < lines.length; index++)
          if (lines[index].contains('_consumePlayerAttackAction(') &&
              !RegExp(
                r'^\s*(?:void|Future<[^>]+>)\s+_consumePlayerAttackAction',
              ).hasMatch(lines[index]))
            index,
      ];

  int enclosingSetStateStart(int callIndex) {
    for (var index = callIndex; index >= 0; index--) {
      if (lines[index].contains('setState(() {')) return index;
    }
    return -1;
  }

  int enclosingSetStateEnd(int callIndex) {
    for (var index = callIndex + 1;
        index < lines.length && index <= callIndex + 40;
        index++) {
      if (RegExp(r'^\s*\}\);\s*$').hasMatch(lines[index])) return index;
    }
    return -1;
  }

  String enclosingMethodName(int callIndex) {
    final declaration = RegExp(
      r'^\s{2}(?:Future<void>|void)\s+(_[A-Za-z0-9_]+)\s*\(',
    );
    for (var index = callIndex; index >= 0; index--) {
      final match = declaration.firstMatch(lines[index]);
      if (match != null) return match.group(1)!;
    }
    return '';
  }

  bool isSeparateBossCall(int callIndex) {
    final setStateStart = enclosingSetStateStart(callIndex);
    if (setStateStart < 0) return false;
    final mutation = lines
        .sublist(setStateStart, callIndex + 1)
        .join('\n');
    return mutation.contains('damageBook1Boss') ||
        mutation.contains('_pveState.book1Bosses[bossTarget.runtimeId]');
  }

  test('K.10.18 delegates only through the existing party-first helper', () {
    final helper = helperBlock();
    expect(
      helper,
      contains(
        'Future<void> _commitCompletedCanonicalDavaoPlayerAttack({',
      ),
    );
    expect(helper, contains('required bool preserveExistingPartySave'));
    expect(
      helper,
      contains('final shouldCommitCanonical = _canSaveCanonicalDavaoRuntime'),
    );
    expect(helper, contains('_canonicalDavaoAttackCommitInProgress = true'));
    expect(helper, contains('try {'));
    expect(helper, contains('finally {'));
    expect(helper, contains('_canonicalDavaoAttackCommitInProgress = false'));
    expect(helper, contains('await _saveCanonicalDavaoPartyAndRuntime();'));
    expect(helper, contains('await _savePlayerParty();'));
    expect(helper, isNot(contains('saveRuntime(')));
    expect(helper, isNot(contains('partyRepository.saveForMap(')));
    expect(helper, isNot(contains('_playerParty =')));
    expect(helper, isNot(contains('setState(')));
  });

  test('K.10.18.3 preserves LF source-contract boundaries', () {
    expect(screen, isNot(contains('\r\n')));
  });

  test('K.10.18 wires every nonboss completed attack after setState', () {
    final calls = attackConsumeLines();
    expect(calls, isNotEmpty);
    var wired = 0;
    var bossExcluded = 0;
    final ownerNames = <String>{};

    for (final callIndex in calls) {
      final setStateEnd = enclosingSetStateEnd(callIndex);
      expect(setStateEnd, isNonNegative, reason: 'Call line ${callIndex + 1}');
      final completionEnd = setStateEnd + 6 < lines.length
          ? setStateEnd + 6
          : lines.length;
      final completionWindow = lines
          .sublist(
            setStateEnd + 1,
            completionEnd,
          )
          .join('\n');
      if (isSeparateBossCall(callIndex)) {
        bossExcluded++;
        final bossEnd = lines.indexWhere(
          (line) => line.contains('final updatedBoss = _pveState.book1Bosses[bossTarget.runtimeId]!'),
          setStateEnd,
        );
        expect(bossEnd, greaterThan(setStateEnd));
        final bossCommit = lines.sublist(setStateEnd + 1, bossEnd).join('\n');
        expect(bossCommit, contains('bossTarget.boss == SuroyBook1EndgameBoss.tiyanak && _usesDavaoBossRound'));
        expect(bossCommit, contains('bossTarget.boss == SuroyBook1EndgameBoss.manananggal && _usesBiringanBossRound'));
        expect(bossCommit, contains('bossTarget.boss == SuroyBook1EndgameBoss.sirena &&'));
        expect(bossCommit, contains('await _commitCompletedCanonicalDavaoPlayerAttack('));
        expect(bossCommit, contains('preserveExistingPartySave: false'));
        // Every authored Book 1 boss route commits through the same owner.
        continue;
      }

      wired++;
      ownerNames.add(enclosingMethodName(callIndex));
      expect(
        completionWindow,
        contains('await _commitCompletedCanonicalDavaoPlayerAttack('),
        reason: 'Missing completed-attack commit after line ${callIndex + 1}.',
      );
    }

    expect(wired, greaterThan(0));
    expect(bossExcluded, 2);
    expect(ownerNames, isNot(contains('')));
    for (final ownerName in ownerNames) {
      final declaration = 'Future<void> $ownerName(';
      final declarationIndex = screen.indexOf(declaration);
      expect(
        declarationIndex,
        isNonNegative,
        reason: '$ownerName must await persistence before returning.',
      );
      final guardIndex = screen.indexOf(
        'if (_canonicalDavaoAttackCommitInProgress)',
        declarationIndex,
      );
      expect(
        guardIndex,
        greaterThan(declarationIndex),
        reason: '$ownerName must reject overlapping attack commits.',
      );
    }
  });

  test('K.10.18 preserves TikTik party save without duplicate writes', () {
    final start = screen.indexOf('Future<void> _useTikTik()');
    final end = screen.indexOf('Future<void> _useBalatKayo()', start + 1);
    expect(start, isNonNegative);
    expect(end, greaterThan(start));
    final attack = screen.substring(start, end);
    expect(
      RegExp(
        r'\}\);\s*await _commitCompletedCanonicalDavaoPlayerAttack\(\s*'
        r'preserveExistingPartySave:\s*true,\s*\);',
      ).hasMatch(attack),
      isTrue,
      reason: 'TikTik must await its party-preserving delegate after setState.',
    );
    expect(attack, isNot(contains('_savePlayerParty(')));
    expect(attack, isNot(contains('_saveCanonicalDavaoPartyAndRuntime(')));

    final helper = helperBlock();
    expect(
      RegExp(
        r'if\s*\(!shouldCommitCanonical\s*&&\s*'
        r'!preserveExistingPartySave\)\s*return;',
      ).hasMatch(helper),
      isTrue,
      reason: 'TikTik must retain party saving outside canonical Davao.',
    );
    expect(
      RegExp(
        r'if\s*\(shouldCommitCanonical\)\s*\{\s*'
        r'await _saveCanonicalDavaoPartyAndRuntime\(\);\s*return;\s*\}\s*'
        r'await _savePlayerParty\(\);',
      ).hasMatch(helper),
      isTrue,
      reason: 'Canonical saves must return before the party-only fallback.',
    );
    expect(
      RegExp(r'preserveExistingPartySave:\s*true')
          .allMatches(screen)
          .length,
      1,
    );
    expect(
      RegExp(r'_savePlayerParty\s*\(').allMatches(screen).length,
      7,
      reason: 'The former TikTik call moves into the shared attack helper.',
    );
    expect(
      RegExp(r'_saveCanonicalDavaoPartyAndRuntime\s*\(')
          .allMatches(screen)
          .length,
      12,
      reason: 'Existing commits plus the lethal Story turn commit before progression.',
    );
  });

  test('K.10.18 keeps QA, boss, presentation, and architecture locks', () {
    final helper = helperBlock();
    expect(helper, isNot(contains('damageBook1Boss')));
    expect(helper, isNot(contains('teleport')));
    expect(helper, isNot(contains('cinematic')));
    expect(helper, isNot(contains('Navigator')));
    expect(screen, contains('if (widget.isEphemeralQa) return false;'));
    expect(screen, isNot(contains('SuroyGabaBeingKind.manananggal')));
    expect(screen, isNot(contains("features/dula")));
  });
}
