import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/core/models/trap_coin.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/data/prototype_traps.dart';
import 'package:pisonet_adventures/features/dula/ai/baguhan_dula_ai_controller.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action_executor.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_state.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

void main() {
  BattleBeingInstance being({
    required String id,
    required String owner,
    required int zone,
    String beingId='aswang',
  }) {
    final definition=prototypeBeings.firstWhere((item)=>item.id==beingId);
    final hp=combatProfileFor(beingId).maxHp;
    return BattleBeingInstance(
      instanceId:id,
      ownerId:owner,
      being:definition,
      zoneIndex:zone,
      hp:hp,
      maxHp:hp,
    );
  }

  test('AI-M4.2 AI avoids every Trap hex it is allowed to know', () async {
    final match=DulaMatchController();
    final snare=prototypeTraps.firstWhere((trap)=>trap.id=='snare_wire');
    match.deployedTraps.add(DeployedTrapInstance(
      instanceId:'known_ai_snare',
      ownerId:'player_a',
      trap:snare,
      zoneIndex:0,
      globalHex:0,
    ));
    final state=DulaAiStateView.fromMatch(
      match:match,
      viewerPlayerId:'player_a',
    );
    final decision=await BaguhanDulaAiController(seed:52).decide(
      state:state,
      legalActions:const <DulaAiAction>[
        DulaAiAction(
          kind:DulaAiActionKind.summon,
          beingId:'aswang',
          destinationZone:0,
          globalHex:0,
        ),
        DulaAiAction(
          kind:DulaAiActionKind.summon,
          beingId:'aswang',
          destinationZone:0,
          globalHex:1,
        ),
      ],
    );

    expect(decision!.action.globalHex,1);
  });

  test('AI-M4.2 Dalubhasa chooses the larger legal damage attack', () async {
    final match=DulaMatchController()
      ..round=2
      ..activeBeings.addAll(<BattleBeingInstance>[
        being(id:'ai_aswang',owner:'player_a',zone:2),
        being(id:'target',owner:'player_b',zone:2,beingId:'kapre'),
      ]);
    final state=DulaAiStateView.fromMatch(
      match:match,
      viewerPlayerId:'player_a',
    );
    final decision=await BaguhanDulaAiController(
      seed:53,
      difficulty:DulaAiDifficulty.dalubhasa,
    ).decide(
      state:state,
      legalActions:const <DulaAiAction>[
        DulaAiAction(
          kind:DulaAiActionKind.attackBeing,
          actorInstanceId:'ai_aswang',
          attackId:'aswang_pounce',
          targetInstanceId:'target',
        ),
        DulaAiAction(
          kind:DulaAiActionKind.attackBeing,
          actorInstanceId:'ai_aswang',
          attackId:'aswang_claw',
          targetInstanceId:'target',
        ),
      ],
    );

    expect(decision!.action.attackId,'aswang_claw');
  });

  test('AI-M4.2 higher difficulty may use Ipo-ipo tactically', () async {
    final match=DulaMatchController(
      ruleset:DulaRuleset.allanDeployment,
      powerTrayQuantities:const {'ipo_ipo':1},
    )
      ..round=2
      ..playerAAllanEnergy=5
      ..activeBeings.addAll(<BattleBeingInstance>[
        being(id:'ai_advanced',owner:'player_a',zone:3),
        being(id:'enemy_intruder',owner:'player_b',zone:0),
      ]);
    final state=DulaAiStateView.fromMatch(
      match:match,
      viewerPlayerId:'player_a',
    );
    const actions=<DulaAiAction>[
      DulaAiAction(
        kind:DulaAiActionKind.activatePower,
        powerId:'ipo_ipo',
      ),
      DulaAiAction(kind:DulaAiActionKind.endTurn),
    ];
    final baguhan=await BaguhanDulaAiController(
      seed:54,
      difficulty:DulaAiDifficulty.baguhan,
    ).decide(state:state,legalActions:actions);
    final dalubhasa=await BaguhanDulaAiController(
      seed:54,
      difficulty:DulaAiDifficulty.dalubhasa,
    ).decide(state:state,legalActions:actions);

    expect(baguhan!.action.kind,DulaAiActionKind.endTurn);
    expect(dalubhasa!.action.kind,DulaAiActionKind.activatePower);

    final hexes=<String,int>{'ai_advanced':20,'enemy_intruder':1};
    final result=const DulaAiActionExecutor().execute(
      match:match,
      aiPlayerId:'player_a',
      expectedTurnSequence:match.turnSequence,
      action:dalubhasa.action,
      beingHexByInstance:hexes,
    );
    expect(result.ok,isTrue);
    expect(match.playerAAllanEnergy,1);
    expect(match.activeBeings.firstWhere((item)=>item.ownerId=='player_a').zoneIndex,0);
    expect(match.activeBeings.firstWhere((item)=>item.ownerId=='player_b').zoneIndex,4);
    expect(hexes['ai_advanced']!~/6,0);
    expect(hexes['enemy_intruder']!~/6,4);
  });

  test('AI-M4.2 difficulty changes judgment only', () async {
    final match=DulaMatchController();
    final state=DulaAiStateView.fromMatch(
      match:match,
      viewerPlayerId:'player_a',
    );
    final beforeAln=match.playerAAllanEnergy;
    final beforeHeart=match.playerALife;
    final beforeTurn=match.turnSequence;
    await BaguhanDulaAiController(
      seed:55,
      difficulty:DulaAiDifficulty.dalubhasa,
    ).decide(
      state:state,
      legalActions:const <DulaAiAction>[
        DulaAiAction(kind:DulaAiActionKind.endTurn),
      ],
    );
    expect(match.playerAAllanEnergy,beforeAln);
    expect(match.playerALife,beforeHeart);
    expect(match.turnSequence,beforeTurn);
  });
}
