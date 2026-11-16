import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_combatant.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_turn_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_state.dart';

void main() {
  test('K.10.6 exact runtime states survive JSON snapshot round trip', () {
    const enemyId = 'gaba_book1.endgame.biringan.wave.3_7';
    const bossId = 'book1_boss_manananggal';

    final snapshot = SuroyBook1EndgameRuntimeStateCodec.capture(
      canonicalPhaseId: 'ch16BiringanManananggalBoss',
      mapId: 'biringan_hex_15',
      traySignature: 'tray-signature-k10.6',
      objective: const SuroyObjectiveState(
        definitionId: 'book1.endgame.biringan.hold',
        status: SuroyObjectiveStatus.active,
        round: 4,
        heldRounds: 2,
        foundItems: <String>{'signal_a'},
        itemHexes: <String, int>{'signal_a': 9},
        eliminations: 3,
        ritualsDisrupted: 1,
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
            hp: 5,
            status: SuroyPveUnitStatus.active,
          ),
        },
        book1Bosses: <String, SuroyBook1BossCombatant>{
          bossId: SuroyBook1BossCombatant(
            runtimeId: bossId,
            boss: SuroyBook1EndgameBoss.manananggal,
            hex: 14,
            maxHp: 30,
            hp: 19,
            status: SuroyBook1BossCombatantStatus.active,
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
        usageByBeingId: <String, SuroyPlayerActionUsage>{
          'party_aswang': SuroyPlayerActionUsage(
            moveUsed: true,
            attackUsed: false,
          ),
        },
      ),
      pveStatus: const SuroyPveStatusState(
        byEnemyId: <String, SuroyPveUnitStatusEffect>{
          enemyId: SuroyPveUnitStatusEffect(
            attackDisabledTurns: 1,
            movementDisabledTurns: 2,
          ),
        },
      ),
      book1BossSkill: const SuroyBook1BossSkillState(
        pagaspasLastUsedRoundByBoss: <String, int>{bossId: 3},
      ),
      aswangSkill: const SuroyAswangSkillState(
        balatKayoActivatedRoundByBeing: <String, int>{'party_aswang': 4},
        balatKayoLastUsedRoundByBeing: <String, int>{'party_aswang': 4},
      ),
      tikbalangSkill: const SuroyTikbalangSkillState(
        paikotIkotAppliedRoundByEnemy: <String, int>{enemyId: 4},
        ikotIkotLastUsedRoundByBeing: <String, int>{'party_tikbalang': 4},
      ),
      kapreSkill: const SuroyKapreSkillState(
        usokCloud: SuroyUsokCloud(
          sourceRuntimeId: 'party_kapre',
          centerHex: 7,
          hexes: <int>{6, 7, 8},
          remainingRoundTransitions: 1,
        ),
      ),
      playerManananggalSkill: const SuroyManananggalSkillState(
        pagaspasLastUsedRoundByBeingId: <String, int>{
          'party_manananggal_legacy': 2,
        },
      ),
      sirenaSkill: const SuroySirenaSkillState(
        flashFloodBySirenaId: <String, SuroyFlashFloodField>{
          'party_sirena': SuroyFlashFloodField(
            sourceRuntimeId: 'party_sirena',
            centerHex: 18,
            hexes: <int>{17, 18, 19},
            remainingRoundTransitions: 2,
          ),
        },
        luringSongLastUsedRoundByBeingId: <String, int>{'party_sirena': 3},
      ),
      endgameActionsRemaining: 4,
      consumedOneShotIds: const <String>{
        'ch16.teleport.siquijor_to_davao',
        'ch16.teleport.davao_to_biringan',
      },
    );

    final persisted = jsonDecode(jsonEncode(snapshot.toJson()));
    final loaded = SuroyBook1EndgameEncounterSnapshot.fromJson(persisted);
    expect(loaded, isNotNull);

    final restored = SuroyBook1EndgameRuntimeStateCodec.restore(loaded!);
    expect(restored, isNotNull);
    expect(restored!.canonicalPhaseId, 'ch16BiringanManananggalBoss');
    expect(restored.mapId, 'biringan_hex_15');
    expect(restored.objective!.heldRounds, 2);
    expect(restored.objective!.foundItems, <String>{'signal_a'});
    expect(restored.pressure!.emittedWaveIds.length, 3);
    expect(restored.pveRuntime!.enemies[enemyId]!.hp, 5);
    expect(
      restored.pveRuntime!.enemies[enemyId]!.modifiers,
      <SuroyGabaModifier>{SuroyGabaModifier.frenzied},
    );
    expect(
      restored.pveRuntime!.book1Bosses[bossId]!.boss,
      SuroyBook1EndgameBoss.manananggal,
    );
    expect(restored.pveRuntime!.book1Bosses[bossId]!.hp, 19);
    expect(restored.pveRuntime!.nextRuntimeOrdinal, 8);
    expect(restored.combatTurn!.usageByBeingId['party_aswang']!.moveUsed, isTrue);
    expect(restored.pveStatus!.byEnemyId[enemyId]!.movementDisabledTurns, 2);
    expect(restored.book1BossSkill!.pagaspasLastUsedRoundByBoss[bossId], 3);
    expect(restored.aswangSkill!.isBalatKayoActive('party_aswang'), isTrue);
    expect(restored.tikbalangSkill!.hasPaikotIkot(enemyId), isTrue);
    expect(restored.kapreSkill!.usokCloud!.hexes, <int>{6, 7, 8});
    expect(
      restored.playerManananggalSkill!
          .pagaspasLastUsedRoundByBeingId['party_manananggal_legacy'],
      2,
    );
    expect(
      restored.sirenaSkill!.flashFloodBySirenaId['party_sirena']!.hexes,
      <int>{17, 18, 19},
    );
    expect(restored.endgameActionsRemaining, 4);
    expect(restored.consumedOneShotIds.length, 2);
  });

  test('K.10.6 rejects generic GABA Manananggal payloads', () {
    final snapshot = SuroyBook1EndgameEncounterSnapshot(
      canonicalPhaseId: 'ch16BiringanManananggalBoss',
      mapId: 'biringan_hex_15',
      traySignature: 'tray-signature-k10.6',
      pveRuntime: <String, Object?>{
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
    );

    expect(SuroyBook1EndgameRuntimeStateCodec.restore(snapshot), isNull);
  });

  test('K.10.6 absent optional owners remain absent', () {
    final snapshot = SuroyBook1EndgameRuntimeStateCodec.capture(
      canonicalPhaseId: 'ch16DavaoArrival',
      mapId: 'davao_hex_15',
      traySignature: 'arrival-tray',
    );
    final restored = SuroyBook1EndgameRuntimeStateCodec.restore(snapshot);

    expect(restored, isNotNull);
    expect(restored!.objective, isNull);
    expect(restored.pveRuntime, isNull);
    expect(restored.sirenaSkill, isNull);
    expect(restored.consumedOneShotIds, isEmpty);
  });
}
