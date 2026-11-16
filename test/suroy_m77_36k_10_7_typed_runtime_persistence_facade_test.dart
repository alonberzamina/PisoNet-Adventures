import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_repository.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_combatant.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_turn_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const repository = SuroyBook1EndgameRuntimeStateRepository();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('K.10.7 saves and restores typed state through the phase repository',
      () async {
    const enemyId = 'gaba_book1.endgame.biringan.wave.3_7';
    const bossId = 'book1_boss_manananggal';

    final saved = await repository.saveRuntime(
      canonicalPhaseId: 'ch16BiringanManananggalBoss',
      mapId: 'biringan_hex_15',
      traySignature: 'k10.7-tray',
      objective: const SuroyObjectiveState(
        definitionId: 'book1.endgame.biringan.hold',
        status: SuroyObjectiveStatus.active,
        round: 4,
        heldRounds: 3,
        foundItems: <String>{},
        itemHexes: <String, int>{},
        eliminations: 2,
        ritualsDisrupted: 0,
        survivalRounds: 3,
        reachedExtraction: false,
        reachedEscape: false,
        defenseIntact: true,
      ),
      pressure: const SuroyObjectivePressureState(
        emittedWaveIds: <String>{
          'book1.endgame.biringan.wave.1',
          'book1.endgame.biringan.wave.2',
          'book1.endgame.biringan.wave.3',
        },
      ),
      pveRuntime: const SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{
          enemyId: SuroyPveEnemy(
            runtimeId: enemyId,
            waveId: 'book1.endgame.biringan.wave.3',
            being: SuroyGabaBeingKind.aswang,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.frenzied},
            hex: 11,
            maxHp: 8,
            hp: 4,
          ),
        },
        book1Bosses: <String, SuroyBook1BossCombatant>{
          bossId: SuroyBook1BossCombatant(
            runtimeId: bossId,
            boss: SuroyBook1EndgameBoss.manananggal,
            hex: 14,
            maxHp: 30,
            hp: 17,
          ),
        },
        waves: <String, SuroyPveWaveState>{
          'book1.endgame.biringan.wave.3': SuroyPveWaveState(
            waveId: 'book1.endgame.biringan.wave.3',
            sequence: 3,
            enemyIds: <String>{enemyId},
          ),
        },
        completedWaveIds: <String>{
          'book1.endgame.biringan.wave.1',
          'book1.endgame.biringan.wave.2',
        },
        nextRuntimeOrdinal: 8,
      ),
      combatTurn: const SuroyPveTurnState(
        round: 4,
        phase: SuroyPveTurnPhase.player,
      ),
      book1BossSkill: const SuroyBook1BossSkillState(
        pagaspasLastUsedRoundByBoss: <String, int>{bossId: 3},
      ),
      endgameActionsRemaining: 4,
      consumedOneShotIds: const <String>{
        'ch16.teleport.siquijor_to_davao',
        'ch16.teleport.davao_to_biringan',
      },
    );

    expect(saved, isTrue);
    final restored = await repository.loadForPhase(
      'ch16BiringanManananggalBoss',
    );

    expect(restored, isNotNull);
    expect(restored!.canonicalPhaseId, 'ch16BiringanManananggalBoss');
    expect(restored.objective!.heldRounds, 3);
    expect(restored.pveRuntime!.enemies[enemyId]!.hp, 4);
    expect(
      restored.pveRuntime!.book1Bosses[bossId]!.boss,
      SuroyBook1EndgameBoss.manananggal,
    );
    expect(restored.pveRuntime!.book1Bosses[bossId]!.hp, 17);
    expect(restored.book1BossSkill!.pagaspasLastUsedRoundByBoss[bossId], 3);
    expect(restored.endgameActionsRemaining, 4);
    expect(restored.consumedOneShotIds.length, 2);
  });

  test('K.10.7 keeps canonical phase snapshots isolated', () async {
    expect(
      await repository.saveRuntime(
        canonicalPhaseId: 'ch16DavaoHoldGround',
        mapId: 'davao_hex_15',
        traySignature: 'davao-tray',
        objective: _objective('davao.hold', heldRounds: 2),
      ),
      isTrue,
    );
    expect(
      await repository.saveRuntime(
        canonicalPhaseId: 'ch16BiringanHoldGround',
        mapId: 'biringan_hex_15',
        traySignature: 'biringan-tray',
        objective: _objective('biringan.hold', heldRounds: 1),
      ),
      isTrue,
    );

    final davao = await repository.loadForPhase('ch16DavaoHoldGround');
    final biringan = await repository.loadForPhase('ch16BiringanHoldGround');

    expect(davao!.mapId, 'davao_hex_15');
    expect(davao.objective!.heldRounds, 2);
    expect(biringan!.mapId, 'biringan_hex_15');
    expect(biringan.objective!.heldRounds, 1);

    expect(await repository.clearForPhase('ch16DavaoHoldGround'), isTrue);
    expect(await repository.loadForPhase('ch16DavaoHoldGround'), isNull);
    expect(
      await repository.loadForPhase('ch16BiringanHoldGround'),
      isNotNull,
    );
  });

  test('K.10.7 rejects corrupt typed payload without cross-phase fallback',
      () async {
    final key = SuroyBook1EndgameEncounterRepository.storageKeyForPhase(
      'ch16BiringanManananggalBoss',
    );
    SharedPreferences.setMockInitialValues(<String, Object>{
      key: jsonEncode(<String, Object?>{
        'version': 1,
        'canonicalPhaseId': 'ch16BiringanManananggalBoss',
        'mapId': 'biringan_hex_15',
        'traySignature': 'corrupt-tray',
        'pveRuntime': <String, Object?>{
          'enemies': <String, Object?>{
            'invalid_generic_boss': <String, Object?>{
              'runtimeId': 'invalid_generic_boss',
              'waveId': 'invalid_wave',
              'being': 'manananggal',
              'modifiers': <String>[],
              'hex': 14,
              'maxHp': 30,
              'hp': 30,
              'status': 'active',
            },
          },
          'book1Bosses': <String, Object?>{},
          'waves': <String, Object?>{},
          'completedWaveIds': <String>[],
          'nextRuntimeOrdinal': 1,
        },
        'consumedOneShotIds': <String>[],
      }),
    });

    expect(
      await repository.loadForPhase('ch16BiringanManananggalBoss'),
      isNull,
    );
    expect(await repository.loadForPhase('ch16DavaoHoldGround'), isNull);
  });

  test('K.10.7 invalid snapshot identity fails safely', () async {
    expect(
      await repository.saveRuntime(
        canonicalPhaseId: '',
        mapId: 'davao_hex_15',
        traySignature: 'tray',
      ),
      isFalse,
    );
  });
}

SuroyObjectiveState _objective(
  String definitionId, {
  required int heldRounds,
}) {
  return SuroyObjectiveState(
    definitionId: definitionId,
    status: SuroyObjectiveStatus.active,
    round: heldRounds + 1,
    heldRounds: heldRounds,
    foundItems: const <String>{},
    itemHexes: const <String, int>{},
    eliminations: 0,
    ritualsDisrupted: 0,
    survivalRounds: heldRounds,
    reachedExtraction: false,
    reachedEscape: false,
    defenseIntact: true,
  );
}
