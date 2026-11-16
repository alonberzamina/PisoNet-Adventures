import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_snapshot.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('K.10.4 repository saves and isolates canonical phase snapshots', () async {
    const repository = SuroyBook1EndgameEncounterRepository();
    final snapshot = SuroyBook1EndgameEncounterSnapshot(
      canonicalPhaseId: 'ch16DavaoTiyanakBoss',
      mapId: 'davao',
      traySignature: 'sig',
      pveRuntime: <String, Object?>{
        'book1Bosses': <Object?>[
          <String, Object?>{'runtimeId': 'boss_tiyanak_1', 'hp': 20},
        ],
      },
      endgameActionsRemaining: 1,
      consumedOneShotIds: const <String>{
        'ch16.teleport.siquijor_to_davao',
      },
    );

    expect(await repository.save(snapshot), isTrue);
    final restored = await repository.loadForPhase(
      'ch16DavaoTiyanakBoss',
    );

    expect(restored, isNotNull);
    expect(restored!.mapId, 'davao');
    expect(restored.endgameActionsRemaining, 1);
    expect(
      await repository.loadForPhase('ch16BiringanArrival'),
      isNull,
    );
    expect(
      await repository.clearForPhase('ch16DavaoTiyanakBoss'),
      isTrue,
    );
    expect(
      await repository.loadForPhase('ch16DavaoTiyanakBoss'),
      isNull,
    );
  });
}