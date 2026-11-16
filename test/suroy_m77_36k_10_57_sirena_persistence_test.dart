import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_boss_pattern.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_boss_combat.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_boss_encounter_state.dart';

SuroySirenaBossPattern warning(SuroyEncounterDifficulty difficulty) =>
  SuroySirenaBossPattern.start(difficulty).warn(markedAreas:[[0,1,2]],
    legalHexes:{0,1,2},hp:170,maxHp:170,completedPlayerTurns:7,round:9,
    balance:SuroySirenaBossProfile.balance);
void main() {
  const repo=SuroyBook1EndgameRuntimeStateRepository();
  const phase=SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss;
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('real phase repository preserves every stage and difficulty without rewrite', () async {
    for(final difficulty in SuroyEncounterDifficulty.values) {
      final pending=warning(difficulty);
      final hunt=pending.afterSuccessfulSurge(8);
      for(final pattern in [SuroySirenaBossPattern.start(difficulty),pending,hunt,
        hunt.afterHunt(round:10,balance:SuroySirenaBossProfile.balance)]) {
        final encounter=SuroySirenaBossEncounterState(pattern:pattern,
          completedPlayerTurns:pattern.stage==SuroySirenaBossStage.surge ? 7 : 8);
        final owner=const SuroyBook1BossSkillState().withSirenaEncounter('sirena',encounter);
        expect(await repo.saveRuntime(canonicalPhaseId:phase.name,
          mapId:const SuroyBook1EndgamePhaseCatalog().definitionFor(phase).mapId,
          traySignature:'reached-tray',book1BossSkill:owner),isTrue);
        final prefs=await SharedPreferences.getInstance();
        final key=SuroyBook1EndgameEncounterRepository.storageKeyForPhase(phase.name);
        final before=prefs.getString(key);
        final loaded=await repo.loadForPhase(phase.name);
        final restored=loaded!.book1BossSkill!.sirenaEncounterByBoss['sirena']!;
        expect(restored.toJson(),encounter.toJson());
        expect(prefs.getString(key),before);
        expect(await repo.loadForPhase(SuroyBook1EndgamePhase.ch17SiquijorHoldGround.name),isNull);
        if(pattern.stage==SuroySirenaBossStage.surge) {
          expect(restored.pattern.canSurge(restored.completedPlayerTurns),isFalse);
          expect(restored.pattern.canSurge(restored.completedPlayerTurns+1),isTrue);
        }
      }
    }
  });
  test('old owner JSON remains byte shaped and does not seed Sirena', () {
    final old=<String,Object?>{'tiyanakBakhoUsedBossIds':['t'],
      'pagaspasLastUsedRoundByBoss':{'m':4}};
    final decoded=SuroyBook1EndgameRuntimeStateCodec.book1BossSkillFromJson(old);
    expect(decoded.sirenaEncounterByBoss,isEmpty);
    expect(SuroyBook1EndgameRuntimeStateCodec.book1BossSkillToJson(decoded),old);
  });
  test('Bakho and Pagaspas updates retain reached Sirena state', () {
    final reached=SuroySirenaBossEncounterState(
      pattern:warning(SuroyEncounterDifficulty.hard),completedPlayerTurns:7);
    final owner=const SuroyBook1BossSkillState().withSirenaEncounter('s',reached)
      .useTiyanakBakho('t').usePagaspas(runtimeId:'m',round:11);
    expect(identical(owner.sirenaEncounterByBoss['s'],reached),isTrue);
    expect(owner.tiyanakBakhoUsedBossIds,contains('t'));
    expect(owner.pagaspasLastUsedRoundByBoss['m'],11);
    expect(() => owner.sirenaEncounterByBoss.clear(),throwsUnsupportedError);
  });
  test('partial fields, future revisions, bad counters and shapes rejected', () {
    final good=SuroySirenaBossEncounterState(
      pattern:warning(SuroyEncounterDifficulty.normal),completedPlayerTurns:7).toJson();
    for(final patch in <Map<String,Object?>>[
      {'version':2},{'balanceRevision':2},{'completedPlayerTurns':6},
      {'completedPlayerTurns':-1},{'completedPlayerTurns':7.5},
      {'pattern':null},{'unknown':true},
      {'pattern':{...warning(SuroyEncounterDifficulty.normal).toJson(),'areas':[[0,15,29]]}},
      {'pattern':{...warning(SuroyEncounterDifficulty.normal).toJson(),'areas':[[0,1]]}},
    ]) {
      expect(() => SuroySirenaBossEncounterState.fromJson({...good,...patch}),throwsFormatException);
    }
    expect(() => SuroySirenaBossEncounterState.fromJson({}),throwsFormatException);
  });
  test('malformed optional owner fails rather than silently discarding', () {
    for(final bad in [null,[],{'s':null},{'':{}}]) {
      expect(() => SuroyBook1EndgameRuntimeStateCodec.book1BossSkillFromJson({
        'pagaspasLastUsedRoundByBoss':{},'sirenaEncounterByBoss':bad}),throwsFormatException);
    }
  });
  test('corrupt saved Sirena owner returns null and preserves bytes', () async {
    final encounter=SuroySirenaBossEncounterState(
      pattern:warning(SuroyEncounterDifficulty.normal),completedPlayerTurns:7);
    expect(await repo.saveRuntime(canonicalPhaseId:phase.name,
      mapId:const SuroyBook1EndgamePhaseCatalog().definitionFor(phase).mapId,
      traySignature:'tray',book1BossSkill:const SuroyBook1BossSkillState()
        .withSirenaEncounter('s',encounter)),isTrue);
    final prefs=await SharedPreferences.getInstance();
    final key=SuroyBook1EndgameEncounterRepository.storageKeyForPhase(phase.name);
    final raw=prefs.getString(key)!;
    // Mutate only the new inner revision; outer snapshot remains well-formed.
    expect(raw,contains('"balanceRevision":1'));
    final corrupt=raw.replaceFirst('"balanceRevision":1','"balanceRevision":999');
    expect(jsonDecode(corrupt),isA<Map>());
    await prefs.setString(key,corrupt);
    expect(await repo.loadForPhase(phase.name),isNull);
    expect(prefs.getString(key),corrupt);
  });
}
