import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/ai/baguhan_dula_ai_controller.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_state.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_tactical_profile.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

void main() {
  BattleBeingInstance aswang({
    required String instanceId,
    required String ownerId,
    required int zoneIndex,
  }) {
    final being = prototypeBeings.firstWhere((item) => item.id == 'aswang');
    final hp = combatProfileFor('aswang').maxHp;
    return BattleBeingInstance(
      instanceId: instanceId,
      ownerId: ownerId,
      being: being,
      zoneIndex: zoneIndex,
      hp: hp,
      maxHp: hp,
    );
  }

  test('AI-M4 Maya preserves her sole Home Guard', () async {
    final match = DulaMatchController()
      ..activeBeings.add(aswang(
        instanceId: 'maya_guard',
        ownerId: 'player_a',
        zoneIndex: 0,
      ));
    final state = DulaAiStateView.fromMatch(
      match: match,
      viewerPlayerId: 'player_a',
    );
    final decision = await BaguhanDulaAiController(
      seed: 40,
      profile: DulaAiTacticalProfile.maya,
    ).decide(
      state: state,
      legalActions: const <DulaAiAction>[
        DulaAiAction(
          kind: DulaAiActionKind.move,
          actorInstanceId: 'maya_guard',
          destinationZone: 1,
          globalHex: 6,
        ),
        DulaAiAction(kind: DulaAiActionKind.endTurn),
      ],
    );

    expect(decision!.action.kind, DulaAiActionKind.endTurn);
  });

  test('AI-M4 Maya strongly prefers rebuilding a missing Home Guard', () async {
    final match = DulaMatchController()
      ..activeBeings.add(aswang(
        instanceId: 'maya_returner',
        ownerId: 'player_a',
        zoneIndex: 1,
      ));
    final state = DulaAiStateView.fromMatch(
      match: match,
      viewerPlayerId: 'player_a',
    );
    final decision = await BaguhanDulaAiController(
      seed: 41,
      profile: DulaAiTacticalProfile.maya,
    ).decide(
      state: state,
      legalActions: const <DulaAiAction>[
        DulaAiAction(
          kind: DulaAiActionKind.move,
          actorInstanceId: 'maya_returner',
          destinationZone: 0,
          globalHex: 0,
        ),
        DulaAiAction(
          kind: DulaAiActionKind.move,
          actorInstanceId: 'maya_returner',
          destinationZone: 2,
          globalHex: 12,
        ),
      ],
    );

    expect(decision!.action.destinationZone, 0);
  });

  test('AI-M4 Diego recognizes Home Guard but accepts calculated pressure', () async {
    final match = DulaMatchController()
      ..currentPlayerId = 'player_b'
      ..activeBeings.add(aswang(
        instanceId: 'diego_guard',
        ownerId: 'player_b',
        zoneIndex: 4,
      ));
    final state = DulaAiStateView.fromMatch(
      match: match,
      viewerPlayerId: 'player_b',
    );
    final decision = await BaguhanDulaAiController(
      seed: 42,
      profile: DulaAiTacticalProfile.diego,
    ).decide(
      state: state,
      legalActions: const <DulaAiAction>[
        DulaAiAction(
          kind: DulaAiActionKind.move,
          actorInstanceId: 'diego_guard',
          destinationZone: 3,
          globalHex: 18,
        ),
        DulaAiAction(kind: DulaAiActionKind.endTurn),
      ],
    );

    expect(decision!.action.kind, DulaAiActionKind.move);
    expect(
      DulaAiTacticalProfile.diego.homeGuardHoldWeight,
      greaterThan(0),
    );
    expect(
      DulaAiTacticalProfile.maya.homeGuardHoldWeight,
      greaterThan(DulaAiTacticalProfile.diego.homeGuardHoldWeight),
    );
  });

  test('AI-M4 profiles change scoring only, never battle state', () async {
    final match = DulaMatchController();
    final state = DulaAiStateView.fromMatch(
      match: match,
      viewerPlayerId: 'player_a',
    );
    final beforeAln = match.playerAAllanEnergy;
    final beforeHearts = match.playerALife;
    final beforeTurn = match.turnSequence;

    await BaguhanDulaAiController(
      seed: 43,
      profile: DulaAiTacticalProfile.maya,
    ).decide(
      state: state,
      legalActions: const <DulaAiAction>[
        DulaAiAction(kind: DulaAiActionKind.endTurn),
      ],
    );

    expect(match.playerAAllanEnergy, beforeAln);
    expect(match.playerALife, beforeHearts);
    expect(match.turnSequence, beforeTurn);
  });
}
