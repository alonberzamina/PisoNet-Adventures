import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_snapshot.dart';

void main() {
  test('K.10.4 canonical encounter snapshot round-trips every boundary', () {
    final snapshot = SuroyBook1EndgameEncounterSnapshot(
      canonicalPhaseId: 'ch16BiringanManananggalBoss',
      mapId: 'biringan',
      traySignature: 'being:aswang=1|being:kapre=1',
      objective: <String, Object?>{
        'heldRounds': 2,
        'completed': false,
      },
      pressure: <String, Object?>{
        'triggeredWaveIds': <Object?>['wave_1', 'wave_2'],
      },
      pveRuntime: <String, Object?>{
        'book1Bosses': <Object?>[
          <String, Object?>{
            'runtimeId': 'boss_manananggal_1',
            'hp': 35,
            'hex': 14,
          },
        ],
      },
      combatTurn: <String, Object?>{'round': 4, 'actor': 'boss'},
      pveStatus: <String, Object?>{'disabledUntilRound': 5},
      book1BossSkill: <String, Object?>{
        'pagaspasLastUsedRoundByBoss': <String, Object?>{
          'boss_manananggal_1': 3,
        },
      },
      aswangSkill: <String, Object?>{'lastUsedRound': 2},
      tikbalangSkill: <String, Object?>{'lastUsedRound': 1},
      kapreSkill: <String, Object?>{'lastUsedRound': 2},
      playerManananggalSkill: <String, Object?>{'lastUsedRound': 1},
      sirenaSkill: <String, Object?>{'lastUsedRound': 0},
      endgameActionsRemaining: 1,
      consumedOneShotIds: const <String>{
        'ch16.teleport.siquijor_to_davao',
        'ch16.teleport.davao_to_biringan',
      },
    );

    final restored = SuroyBook1EndgameEncounterSnapshot.fromJson(
      snapshot.toJson(),
    );

    expect(restored, isNotNull);
    expect(restored!.canonicalPhaseId, snapshot.canonicalPhaseId);
    expect(restored.mapId, 'biringan');
    expect(restored.objective!['heldRounds'], 2);
    expect(restored.pveRuntime!['book1Bosses'], isA<List<Object?>>());
    expect(
      restored.book1BossSkill!['pagaspasLastUsedRoundByBoss'],
      isA<Map<String, Object?>>(),
    );
    expect(restored.endgameActionsRemaining, 1);
    expect(restored.consumedOneShotIds, snapshot.consumedOneShotIds);
  });

  test('K.10.4 snapshot rejects malformed and unknown state', () {
    expect(
      SuroyBook1EndgameEncounterSnapshot.fromJson(<String, Object?>{
        'version': 1,
        'canonicalPhaseId': 'ch16DavaoHoldGround',
        'mapId': 'davao',
        'traySignature': 'sig',
        'objective': 'not-a-map',
        'consumedOneShotIds': <Object?>[],
      }),
      isNull,
    );
    expect(
      SuroyBook1EndgameEncounterSnapshot.fromJson(<String, Object?>{
        'version': 1,
        'canonicalPhaseId': 'ch16DavaoHoldGround',
        'mapId': 'davao',
        'traySignature': 'sig',
        'consumedOneShotIds': <Object?>['invented.event'],
      }),
      isNull,
    );
    expect(
      SuroyBook1EndgameEncounterSnapshot.fromJson(<String, Object?>{
        'version': 2,
        'canonicalPhaseId': 'ch16DavaoHoldGround',
        'mapId': 'davao',
        'traySignature': 'sig',
        'consumedOneShotIds': <Object?>[],
      }),
      isNull,
    );
  });
}