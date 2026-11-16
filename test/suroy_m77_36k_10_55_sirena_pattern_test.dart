import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_boss_pattern.dart';

// Test-only tuning; these numbers are not production boss balance.
SuroySirenaBossBalance balance() => SuroySirenaBossBalance(surgeDamage: 20,
  normalAreaSize: 3, enragedAreaSize: 1, recoveryRounds: 2,
  majorSkillCooldownRounds: 4);
SuroySirenaBossPattern warning({int hp = 50, List<List<int>>? areas}) =>
  SuroySirenaBossPattern.start(SuroyEncounterDifficulty.normal).warn(
    markedAreas: areas ?? [[1, 2, 3]], legalHexes: {1, 2, 3, 4},
    hp: hp, maxHp: 100, completedPlayerTurns: 7, round: 8, balance: balance());
SuroySirenaBossPattern reopen(SuroySirenaBossPattern s) =>
  SuroySirenaBossPattern.fromJson(Map<String, Object?>.from(
    jsonDecode(jsonEncode(s.toJson())) as Map));
void main() {
  test('all current difficulties share explicit balance', () {
    final b = balance(); final profiles = SuroySirenaBossDifficultyProfiles(b);
    for (final d in SuroyEncounterDifficulty.values) {
      expect(identical(profiles.forDifficulty(d), b), isTrue);
      expect(reopen(SuroySirenaBossPattern.start(d)).difficulty, d);
    }
  });
  test('warning persists exact hexes and waits a full player turn', () {
    final s = reopen(warning());
    expect(s.areas, [[1, 2, 3]]);
    expect(s.canSurge(7), isFalse);
    expect(() => s.afterSuccessfulSurge(7), throwsStateError);
    expect(s.canSurge(8), isTrue);
    expect(s.afterSuccessfulSurge(8).stage, SuroySirenaBossStage.hunt);
  });
  test('strictly below half HP marks two smaller areas', () {
    expect(warning().areas.length, 1);
    expect(warning(hp: 49, areas: [[1], [4]]).areas, [[1], [4]]);
    expect(() => warning(hp: 49), throwsArgumentError);
    expect(() => warning(areas: [[1], [4]]), throwsArgumentError);
  });
  test('immutable marks cannot retarget or overlap', () {
    final input = [[1, 2, 3]]; final s = warning(areas: input);
    input.first[0] = 4;
    expect(s.areas.first.first, 1);
    expect(() => s.areas.first.add(4), throwsUnsupportedError);
    expect(() => warning(areas: [[1, 1, 3]]), throwsArgumentError);
    expect(() => warning(areas: [[1, 2, 29]]), throwsArgumentError);
  });
  test('hunt recovery and cooldown survive reopen; early rounds do nothing', () {
    final hunt = reopen(warning().afterSuccessfulSurge(8));
    final recovery = reopen(hunt.afterHunt(round: 9, balance: balance()));
    expect(recovery.readyRound, 12);
    expect(recovery.afterRound(11).stage, SuroySirenaBossStage.recovery);
    expect(recovery.afterRound(12).stage, SuroySirenaBossStage.song);
    expect(() => warning().afterHunt(round: 9, balance: balance()), throwsStateError);
  });
  test('malformed or partial snapshots fail closed', () {
    final good = warning().toJson();
    for (final patch in <Map<String, Object?>>[
      {'version': 2}, {'difficulty': 'unknown'}, {'stage': 'unknown'},
      {'warningPlayerTurns': null}, {'readyRound': -1},
      {'areas': [[1, 1]]}, {'areas': [[30]]}, {'areas': [[1.5]]},
      {'areas': []}, {'stage': 'song'}, {'extra': true},
    ]) {
      expect(() => SuroySirenaBossPattern.fromJson({...good, ...patch}),
        throwsFormatException);
    }
    expect(() => SuroySirenaBossPattern.fromJson({}), throwsFormatException);
  });
}
