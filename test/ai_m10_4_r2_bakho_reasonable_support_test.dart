
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/features/dula/ai/baguhan_dula_ai_controller.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_state.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_tactical_profile.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

BattleBeingInstance unit(String beingId, String instanceId, int zone) {
  final being = prototypeBeings.firstWhere((item) => item.id == beingId);
  return BattleBeingInstance(
    instanceId: instanceId,
    ownerId: 'player_b',
    being: being,
    zoneIndex: zone,
    hp: 100,
    maxHp: 100,
  );
}

void main() {
  test('AI-M10.4-R3 keeps Bakho when another living ally benefits', () async {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    )
      ..round = 3
      ..currentPlayerId = 'player_b'
      ..playerBActions = 0;

    match.activeBeings.addAll([
      unit('aswang', 'rush', 0),
      unit('tiyanak', 'cry', 0),
    ]);

    final controller = BaguhanDulaAiController(
      seed: 44,
      profile: DulaAiTacticalProfile.diego,
      difficulty: DulaAiDifficulty.dalubhasa,
    );

    final decision = await controller.decide(
      state: DulaAiStateView.fromMatch(
        match: match,
        viewerPlayerId: 'player_b',
      ),
      legalActions: const [
        DulaAiAction(
          kind: DulaAiActionKind.attackZone,
          actorInstanceId: 'cry',
          attackId: 'tiyanak_cry',
          targetZone: 0,
        ),
        DulaAiAction(kind: DulaAiActionKind.endTurn),
      ],
    );

    expect(decision, isNotNull);
    expect(decision!.action.attackId, 'tiyanak_cry');
  });
}
