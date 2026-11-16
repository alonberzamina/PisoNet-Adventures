import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/ai/baguhan_dula_ai_controller.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action_executor.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_state.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_legal_action_enumerator.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

void main() {
  DulaMatchController pendingVeilMatch() {
    final match = DulaMatchController();
    final aswang = prototypeBeings.firstWhere((being) => being.id == 'aswang');
    final profile = combatProfileFor('aswang');
    match.activeBeings.add(BattleBeingInstance(
      instanceId: 'human_attacker',
      ownerId: 'player_a',
      being: aswang,
      zoneIndex: 3,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    ));
    match.selectBattleBeing(match.activeBeings.single);
    match.selectAttack(
      profile.attacks.firstWhere((attack) => attack.id == 'aswang_pounce'),
    );
    match.selectTargetPlayer('player_b');
    expect(match.attackSelectedPlayer().ok, isTrue);
    expect(match.hasPendingReactiveInterception, isTrue);
    return match;
  }

  test('AI-M3.3 defender receives Guardian Veil choices off turn', () {
    final match = pendingVeilMatch();
    final legal = const DulaLegalActionEnumerator().enumerate(
      match: match,
      playerId: 'player_b',
    );

    expect(match.currentPlayerId, 'player_a');
    expect(
      legal,
      contains(const DulaAiAction(
        kind: DulaAiActionKind.activateReactiveTrap,
        trapId: 'guardian_veil',
      )),
    );
    expect(
      legal,
      contains(const DulaAiAction(kind: DulaAiActionKind.declineTrap)),
    );
  });

  test('AI-M3.3 Baguhan chooses and executes its own Guardian Veil', () async {
    final match = pendingVeilMatch();
    final lifeBefore = match.playerBLife;
    final energyBefore = match.playerBAllanEnergy;
    final state = DulaAiStateView.fromMatch(
      match: match,
      viewerPlayerId: 'player_b',
    );
    final legal = const DulaLegalActionEnumerator().enumerate(
      match: match,
      playerId: 'player_b',
    );
    final decision = await BaguhanDulaAiController(seed: 33).decide(
      state: state,
      legalActions: legal,
    );

    expect(decision, isNotNull);
    expect(decision!.action.kind, DulaAiActionKind.activateReactiveTrap);
    final result = const DulaAiActionExecutor().execute(
      match: match,
      aiPlayerId: 'player_b',
      expectedTurnSequence: decision.turnSequence,
      action: decision.action,
      beingHexByInstance: <String, int>{'human_attacker': 20},
    );

    expect(result.ok, isTrue);
    expect(result.stale, isFalse);
    expect(match.hasPendingReactiveInterception, isFalse);
    expect(match.playerBLife, lifeBefore);
    expect(match.playerBAllanEnergy, energyBefore - 2);
    expect(match.currentPlayerId, 'player_b');
  });
}
