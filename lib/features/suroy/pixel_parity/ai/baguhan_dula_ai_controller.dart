import '../../../../core/enums/affinity_type.dart';
import '../../../../data/prototype_combat_profiles.dart';
import '../../../../data/prototype_beings.dart';
import 'dula_ai_action.dart';
import 'dula_ai_state.dart';
import 'dula_ai_tactical_profile.dart';
import '../domain/hex_engagement_rules.dart';
import '../domain/court16_davao_hex_matrix.dart';

class DulaAiScoredAction {
  const DulaAiScoredAction({required this.action, required this.score});

  final DulaAiAction action;
  final int score;
}

class DulaAiDecision {
  const DulaAiDecision({
    required this.action,
    required this.turnSequence,
    required this.candidates,
  });

  final DulaAiAction action;
  final int turnSequence;
  final List<DulaAiScoredAction> candidates;
}

/// Legal-action controller: Baguhan remains deliberately shallow while later
/// difficulties add public-state planning and action sequencing.
///
/// It never constructs an action: it can only select one of the legal commands
/// supplied by AI-M1. Fixed seeds produce a repeatable sequence. AI-M4 applies
/// opponent personality weights without changing legality or battle state.
Set<AffinityType> _affinitiesAt(DulaAiStateView state, int globalHex) {
  if (state.courtId == Court16DavaoHexMatrix.courtId) {
    return Court16DavaoHexMatrix.affinitiesAtGlobalHex(globalHex);
  }
  return HexEngagementRules.terrainAt(globalHex).affinities;
}
class BaguhanDulaAiController {
  BaguhanDulaAiController({
    required int seed,
    this.profile = DulaAiTacticalProfile.neutral,
    this.difficulty = DulaAiDifficulty.baguhan,
  }) : _random = DulaAiRandom(seed);

  final DulaAiRandom _random;
  final DulaAiTacticalProfile profile;
  final DulaAiDifficulty difficulty;
  String? _focusedEnemyInstanceId;
  String? _plannedFollowUpActorId;

  Future<DulaAiDecision?> decide({
    required DulaAiStateView state,
    required List<DulaAiAction> legalActions,
  }) async {
    // Always yield once before evaluating, allowing Flutter to paint an AI
    // deciding status before this controller returns a command.
    await Future<void>.delayed(Duration.zero);

    final ownsPendingDecision =
        state.pendingReactiveTrap || state.pendingManualTrap;
    if (state.matchOver ||
        (!ownsPendingDecision &&
            state.currentPlayerId != state.viewerPlayerId) ||
        legalActions.isEmpty) {
      return null;
    }

    final ordered = legalActions.toList(growable: false)..sort();
    final reasonable = ordered
        .where((action)=>_isReasonableCandidate(action,state))
        .toList(growable:false);
    final candidates = reasonable.isNotEmpty ? reasonable : ordered;
    if(_focusedEnemyInstanceId!=null && !state.beings.any((being)=>
        being.instanceId==_focusedEnemyInstanceId &&
        being.ownerId!=state.viewerPlayerId)){
      _focusedEnemyInstanceId=null;
    }
    final hasTacticalAction =
        candidates.any((action) => action.kind != DulaAiActionKind.endTurn);
    final scored = <DulaAiScoredAction>[
      for (final action in candidates)
        DulaAiScoredAction(
          action: action,
          score: _baseScore(action, state, hasTacticalAction) +
              _tacticalScore(action, state) +
              _targetQualityScore(action,state) +
              _decisionDepthScore(action,state) +
              _actionOrderScore(action,state,candidates) +
              _random.nextInt(_randomWindow),
        ),
    ];
    scored.sort((left, right) {
      final byScore = right.score.compareTo(left.score);
      return byScore != 0 ? byScore : left.action.compareTo(right.action);
    });

    final selected=scored.first.action;
    _rememberPlan(selected);
    return DulaAiDecision(
      action: selected,
      turnSequence: state.turnSequence,
      candidates: List<DulaAiScoredAction>.unmodifiable(scored),
    );
  }

  bool _isReasonableCandidate(DulaAiAction action,DulaAiStateView state){
    final isAttack=action.kind==DulaAiActionKind.attackBeing ||
        action.kind==DulaAiActionKind.attackZone ||
        action.kind==DulaAiActionKind.attackPlayer;
    if(!isAttack)return true;

    final enemies=state.beings
        .where((being)=>being.ownerId!=state.viewerPlayerId && being.hp>0)
        .toList(growable:false);

    if(action.kind==DulaAiActionKind.attackPlayer){
      return action.targetPlayerId!=null &&
          action.targetPlayerId!=state.viewerPlayerId;
    }

    if(action.kind==DulaAiActionKind.attackBeing){
      final targetId=action.targetInstanceId;
      if(targetId==null)return false;
      return enemies.any((being)=>being.instanceId==targetId);
    }

    final exactHex=action.globalHex;
    if(exactHex!=null && enemies.any((being)=>being.globalHex==exactHex)){
      return true;
    }

    final zone=action.targetZone ?? action.destinationZone;
    if(zone!=null && enemies.any((being)=>being.zoneIndex==zone)){
      return true;
    }

    // Bakho is a support/setup action: it enables allied movement in
    // Tiyanak's zone. It is reasonable when another living ally can benefit.
    if(action.attackId=='tiyanak_cry' && zone!=null){
      return state.beings.any((being)=>
          being.ownerId==state.viewerPlayerId &&
          being.hp>0 &&
          being.instanceId!=action.actorInstanceId &&
          being.zoneIndex==zone);
    }

    // Usok is meaningful terrain control when placed beside a live enemy.
    if(action.attackId=='kapre_smoke_burst' && zone!=null){
      return enemies.any((being)=>(being.zoneIndex-zone).abs()<=1);
    }
    return false;
  }

  int _targetQualityScore(DulaAiAction action,DulaAiStateView state){
    if(action.kind==DulaAiActionKind.attackPlayer)return 80;

    if(action.kind==DulaAiActionKind.attackZone){
      final enemies=state.beings.where((being)=>
          being.ownerId!=state.viewerPlayerId && being.hp>0);
      final zone=action.targetZone ?? action.destinationZone;
      var covered=0;
      for(final enemy in enemies){
        if((action.globalHex!=null && enemy.globalHex==action.globalHex) ||
            (zone!=null && enemy.zoneIndex==zone)){
          covered++;
        }
      }

      if(action.attackId=='tiyanak_cry' && zone!=null){
        final supportingAllies=state.beings.where((being)=>
            being.ownerId==state.viewerPlayerId &&
            being.hp>0 &&
            being.instanceId!=action.actorInstanceId &&
            being.zoneIndex==zone).length;
        return 90+supportingAllies*70;
      }

      return covered*55;
    }

    if(action.kind!=DulaAiActionKind.attackBeing)return 0;

    DulaAiBeingView? actor;
    DulaAiBeingView? target;
    for(final being in state.beings){
      if(being.instanceId==action.actorInstanceId)actor=being;
      if(being.instanceId==action.targetInstanceId)target=being;
    }
    if(actor==null || target==null || action.attackId==null)return -500;

    final attacks=combatProfileFor(actor.beingId)
        .attacks
        .where((attack)=>attack.id==action.attackId)
        .toList(growable:false);
    if(attacks.isEmpty)return -500;

    final attack=attacks.first;
    final effectiveDamage=attack.damage.clamp(0,target.hp).toInt();
    var score=effectiveDamage*3;
    if(attack.damage>=target.hp && attack.damage>0)score+=180;

    final ownHome=state.viewerPlayerId=='player_a'?0:4;
    if(target.zoneIndex==ownHome)score+=70;
    return score;
  }
  void _rememberPlan(DulaAiAction action){
    if(difficulty==DulaAiDifficulty.baguhan)return;
    if(action.kind==DulaAiActionKind.move){
      _plannedFollowUpActorId=action.actorInstanceId;
    }else if(action.kind==DulaAiActionKind.attackBeing ||
        action.kind==DulaAiActionKind.attackZone ||
        action.kind==DulaAiActionKind.attackPlayer){
      if(action.targetInstanceId!=null)_focusedEnemyInstanceId=action.targetInstanceId;
      _plannedFollowUpActorId=action.actorInstanceId;
    }else if(action.kind==DulaAiActionKind.endTurn){
      _plannedFollowUpActorId=null;
    }
  }

  int _decisionDepthScore(DulaAiAction action,DulaAiStateView state){
    if(difficulty==DulaAiDifficulty.baguhan)return 0;
    final depth=difficulty.index;
    final ownHome=state.viewerPlayerId=='player_a'?0:4;
    final opponentHome=state.viewerPlayerId=='player_a'?4:0;
    final own=state.beings.where((being)=>being.ownerId==state.viewerPlayerId).toList();
    final enemies=state.beings.where((being)=>being.ownerId!=state.viewerPlayerId).toList();
    var score=0;

    if(action.actorInstanceId!=null && action.actorInstanceId==_plannedFollowUpActorId){
      if(action.kind==DulaAiActionKind.attackBeing ||
          action.kind==DulaAiActionKind.attackZone ||
          action.kind==DulaAiActionKind.attackPlayer){
        score+=35+depth*45;
      }else if(action.kind==DulaAiActionKind.move){
        score+=25+depth*30;
      }
    }

    if(action.kind==DulaAiActionKind.attackBeing && action.targetInstanceId!=null){
      DulaAiBeingView? target;
      for(final being in enemies){if(being.instanceId==action.targetInstanceId){target=being;break;}}
      if(target!=null){
        final missingHp=target.maxHp-target.hp;
        score+=(missingHp*depth)~/8;
        if(target.instanceId==_focusedEnemyInstanceId)score+=20+depth*28;
        final threatDistance=(target.zoneIndex-ownHome).abs();
        if(profile.id==DulaAiTacticalProfile.maya.id){
          score+=(4-threatDistance).clamp(0,4).toInt()*(10+depth*8);
        }
      }
    }

    if(action.kind==DulaAiActionKind.move && action.destinationZone!=null){
      DulaAiBeingView? actor;
      for(final being in own){if(being.instanceId==action.actorInstanceId){actor=being;break;}}
      if(actor!=null){
        final destination=action.destinationZone!;
        if(profile.id==DulaAiTacticalProfile.diego.id){
          final before=(actor.zoneIndex-opponentHome).abs();
          final after=(destination-opponentHome).abs();
          if(after<before)score+=(before-after)*(12+depth*10);
          if(after<=1)score+=depth*24;
        }else if(profile.id==DulaAiTacticalProfile.maya.id){
          final intruder=enemies.any((enemy)=>(enemy.zoneIndex-ownHome).abs()<=1);
          if(intruder){
            final before=(actor.zoneIndex-ownHome).abs();
            final after=(destination-ownHome).abs();
            if(after<before)score+=(before-after)*(18+depth*12);
          }
        }
      }
    }

    if(action.kind==DulaAiActionKind.attackPlayer){
      score+=profile.id==DulaAiTacticalProfile.diego.id?depth*30:depth*8;
    }
    if(action.kind==DulaAiActionKind.activateReactiveTrap &&
        profile.id==DulaAiTacticalProfile.maya.id){
      score+=depth*35;
    }
    if(action.kind==DulaAiActionKind.endTurn &&
        state.currentActionsRemaining>0){
      score-=depth*25;
    }
    score+=_energyConservationScore(action,state,own);
    return score;
  }

  int _actionOrderScore(
    DulaAiAction action,
    DulaAiStateView state,
    List<DulaAiAction> legalActions,
  ){
    if(difficulty.index<2)return 0;
    final depth=difficulty.index;
    final aiHome=state.viewerPlayerId=='player_a'?0:4;
    final aiHearts=state.viewerPlayerId=='player_a'
        ?state.playerAHearts
        :state.playerBHearts;
    final enemiesInsideHome=state.beings.where((being)=>
        being.ownerId!=state.viewerPlayerId && being.zoneIndex==aiHome).length;
    final homeGuards=state.beings.where((being)=>
        being.ownerId==state.viewerPlayerId && being.zoneIndex==aiHome).length;
    final ipoEmergency=aiHearts<=2 && enemiesInsideHome>=2 && homeGuards==0;
    if(ipoEmergency){
      final safePreparationExists=legalActions.any((candidate)=>
          candidate.kind==DulaAiActionKind.attackBeing ||
          candidate.kind==DulaAiActionKind.attackZone ||
          candidate.kind==DulaAiActionKind.attackPlayer ||
          candidate.kind==DulaAiActionKind.move);
      if(action.kind==DulaAiActionKind.activatePower && action.powerId=='ipo_ipo'){
        if(aiHearts<=1)return 220;
        if(state.currentActionsRemaining>1 && safePreparationExists)return -650;
        return 170;
      }
      if(action.kind==DulaAiActionKind.summon && state.viewerAln<=4)return -500;
    }
    final actorId=action.actorInstanceId;
    if(actorId==null)return 0;
    final attacks=legalActions.where((candidate)=>
        candidate.actorInstanceId==actorId &&
        (candidate.kind==DulaAiActionKind.attackBeing ||
         candidate.kind==DulaAiActionKind.attackZone ||
         candidate.kind==DulaAiActionKind.attackPlayer)).toList();
    final moves=legalActions.where((candidate)=>
        candidate.actorInstanceId==actorId &&
        candidate.kind==DulaAiActionKind.move).toList();
    if(action.kind==DulaAiActionKind.attackPlayer)return moves.isEmpty?0:70+depth*25;
    if(action.kind==DulaAiActionKind.attackBeing && action.targetInstanceId!=null){
      DulaAiBeingView? actor;
      DulaAiBeingView? target;
      for(final being in state.beings){
        if(being.instanceId==actorId)actor=being;
        if(being.instanceId==action.targetInstanceId)target=being;
      }
      if(actor!=null && target!=null && action.attackId!=null){
        final attack=combatProfileFor(actor.beingId).attacks.firstWhere((item)=>item.id==action.attackId);
        if(attack.damage>=target.hp)return moves.isEmpty?0:85+depth*30;
      }
    }
    if(action.kind==DulaAiActionKind.move){
      if(attacks.any((candidate)=>candidate.kind==DulaAiActionKind.attackPlayer))return -80-depth*25;
      final opponentHome=state.viewerPlayerId=='player_a'?4:0;
      final destination=action.destinationZone;
      if(destination!=null && (destination-opponentHome).abs()<=1 && attacks.isEmpty){
        return 45+depth*25;
      }
    }
    return 0;
  }

  int _energyConservationScore(
    DulaAiAction action,
    DulaAiStateView state,
    List<DulaAiBeingView> ownBeings,
  ){
    if(difficulty==DulaAiDifficulty.baguhan)return 0;
    int remaining(String id)=>state.remainingBeingCopies[id]??0;
    String? desired;
    if(profile.id==DulaAiTacticalProfile.diego.id){
      final hasRusher=ownBeings.any((being)=>being.beingId=='aswang'||being.beingId=='tikbalang');
      final hasTiyanak=ownBeings.any((being)=>being.beingId=='tiyanak');
      final hasKapre=ownBeings.any((being)=>being.beingId=='kapre');
      if(!hasRusher){desired=remaining('aswang')>0?'aswang':remaining('tikbalang')>0?'tikbalang':null;}
      else if(!hasTiyanak && remaining('tiyanak')>0){desired='tiyanak';}
      else if(!hasKapre && remaining('kapre')>0){desired='kapre';}
    }else{
      final candidates=prototypeBeings.where((being)=>(state.remainingBeingCopies[being.id]??0)>0).toList();
      if(candidates.isNotEmpty){
        candidates.sort((a,b)=>b.chargeCost.compareTo(a.chargeCost));
        desired=candidates.first.id;
      }
    }
    if(desired==null)return 0;
    final desiredBeing=prototypeBeings.firstWhere((being)=>being.id==desired);
    if(state.viewerAln>=desiredBeing.chargeCost)return 0;
    if(action.kind==DulaAiActionKind.summon && action.beingId!=desired){
      return -(90+difficulty.index*55);
    }
    if(action.kind==DulaAiActionKind.endTurn)return 35+difficulty.index*25;
    return 0;
  }

  int get _randomWindow => switch(difficulty) {
    DulaAiDifficulty.baguhan => 31,
    DulaAiDifficulty.sanay => 21,
    DulaAiDifficulty.bihasa => 11,
    DulaAiDifficulty.dalubhasa => 1,
  };

  int _baseScore(
      DulaAiAction action, DulaAiStateView state, bool hasTacticalAction) {
    return switch (action.kind) {
      DulaAiActionKind.attackPlayer => 90,
      DulaAiActionKind.activateReactiveTrap => 84,
      DulaAiActionKind.attackBeing => 72,
      DulaAiActionKind.acceptTrap => 68,
      DulaAiActionKind.attackZone => 60,
      DulaAiActionKind.summon => 54,
      DulaAiActionKind.activatePower => 48,
      DulaAiActionKind.deployTrap => 43,
      DulaAiActionKind.move => 34 + _forwardProgress(action, state),
      DulaAiActionKind.declineTrap => 25,
      DulaAiActionKind.endTurn => hasTacticalAction ? -100 : 0,
    };
  }

  int _forwardProgress(DulaAiAction action, DulaAiStateView state) {
    final destination = action.destinationZone;
    final actorId = action.actorInstanceId;
    if (destination == null || actorId == null) return 0;
    DulaAiBeingView? actor;
    for (final being in state.beings) {
      if (being.instanceId == actorId) {
        actor = being;
        break;
      }
    }
    if (actor == null) return 0;
    final delta = destination - actor.zoneIndex;
    return state.viewerPlayerId == 'player_a' ? delta * 4 : -delta * 4;
  }

  int _tacticalScore(DulaAiAction action, DulaAiStateView state) {
    final ownBeings = state.beings
        .where((being) => being.ownerId == state.viewerPlayerId)
        .toList(growable: false);
    final homeZone = state.viewerPlayerId == 'player_a' ? 0 : 4;
    final homeGuards = ownBeings
        .where((being) => being.zoneIndex == homeZone)
        .toList(growable: false);
    var score = switch (action.kind) {
      DulaAiActionKind.attackBeing || DulaAiActionKind.attackZone =>
        profile.attackPressureWeight,
      DulaAiActionKind.attackPlayer => profile.directAttackWeight,
      DulaAiActionKind.deployTrap => profile.trapWeight,
      _ => 0,
    };

    final destinationHex=action.globalHex;
    if(destinationHex!=null &&
        (action.kind==DulaAiActionKind.summon ||
            action.kind==DulaAiActionKind.move) &&
        state.visibleTraps.any((trap)=>
            !trap.disabled && trap.globalHex==destinationHex)){
      // Only own or previously revealed enemy Traps exist in visibleTraps.
      score-=500;
    }

    if(action.attackId!=null && action.actorInstanceId!=null){
      DulaAiBeingView? actor;
      for(final being in ownBeings){
        if(being.instanceId==action.actorInstanceId){actor=being;break;}
      }
      if(actor!=null){
        final attack=combatProfileFor(actor.beingId).attacks
            .firstWhere((item)=>item.id==action.attackId);
        final damageWeight=switch(difficulty){
          DulaAiDifficulty.baguhan=>1,
          DulaAiDifficulty.sanay=>2,
          DulaAiDifficulty.bihasa=>3,
          DulaAiDifficulty.dalubhasa=>4,
        };
        score+=(attack.damage*damageWeight)~/4;
        if (attack.id == 'aswang_pounce') {
          final missingHp = actor.maxHp - actor.hp;
          final recoverableHp = missingHp <= 0
              ? 0
              : (missingHp < 8 ? missingHp : 8);
          // Higher difficulties intentionally recognize Tik-tik's sustain;
          // no difficulty receives extra HP or altered gameplay rules.
          score += recoverableHp * (difficulty.index + 1);
        }
        if (actor.beingId == 'aswang' &&
            actor.globalHex != null &&
            (_affinitiesAt(state, actor.globalHex!)
                    .contains(AffinityType.village) ||
                _affinitiesAt(state, actor.globalHex!)
                    .contains(AffinityType.forest)) &&
            action.targetInstanceId != null) {
          for (final target in state.beings) {
            if (target.instanceId == action.targetInstanceId &&
                target.hp > 0 &&
                target.hp < target.maxHp) {
              score += 8 * (difficulty.index + 1);
              break;
            }
          }
        }
        if(action.targetInstanceId!=null){
          for(final target in state.beings){
            if(target.instanceId==action.targetInstanceId &&
                attack.damage>=target.hp){
              score+=20+difficulty.index*12;
              break;
            }
          }
        }
        if(action.kind==DulaAiActionKind.attackPlayer && attack.damage>=20){
          score+=10+difficulty.index*8;
        }
        if(action.kind==DulaAiActionKind.attackZone &&
            action.targetZone!=null){
          final targets=action.globalHex==null
              ?state.beings.where((being)=>being.ownerId!=state.viewerPlayerId && being.zoneIndex==action.targetZone).length
              :state.beings.where((being)=>being.ownerId!=state.viewerPlayerId && being.globalHex!=null &&
                  HexEngagementRules.affectedHexes(primaryHex:action.globalHex!,area:attack.area).contains(being.globalHex)).length;
          score+=targets*attack.damage*difficulty.index~/5;
        }
      }
    }

    if (action.kind == DulaAiActionKind.summon && homeGuards.isEmpty) {
      score += profile.summonGuardWeight;
    }
    if (action.kind == DulaAiActionKind.move) {
      DulaAiBeingView? actor;
      for (final being in ownBeings) {
        if (being.instanceId == action.actorInstanceId) {
          actor = being;
          break;
        }
      }
      final destination = action.destinationZone;
      if (actor != null && destination != null) {
        final leavesSoleGuard = actor.zoneIndex == homeZone &&
            destination != homeZone &&
            homeGuards.length == 1;
        if (leavesSoleGuard) {
          score -= profile.homeGuardHoldWeight;
        }
        if (homeGuards.isEmpty && destination == homeZone) {
          score += profile.homeGuardRecoveryWeight;
        }
        final forward = state.viewerPlayerId == 'player_a'
            ? destination > actor.zoneIndex
            : destination < actor.zoneIndex;
        if (forward) score += profile.forwardPressureWeight;
        final opponentHome=state.viewerPlayerId=='player_a'?4:0;
        final beforeDistance=(actor.zoneIndex-opponentHome).abs();
        final afterDistance=(destination-opponentHome).abs();
        if(afterDistance<beforeDistance){
          score+=(beforeDistance-afterDistance)*(4+difficulty.index*5);
        }
      }
    }
    if(action.kind==DulaAiActionKind.activatePower &&
        action.powerId=='ipo_ipo'){
      if(difficulty==DulaAiDifficulty.baguhan)return -1000;
      final aiHome=homeZone;
      final enemyIntruders=state.beings.where((being)=>
          being.ownerId!=state.viewerPlayerId &&
          (being.zoneIndex-aiHome).abs()<=1).length;
      final enemiesInsideHome=state.beings.where((being)=>
          being.ownerId!=state.viewerPlayerId &&
          being.zoneIndex==aiHome).length;
      final homeGuards=ownBeings.where((being)=>being.zoneIndex==aiHome).length;
      final aiHearts=state.viewerPlayerId=='player_a'
          ?state.playerAHearts
          :state.playerBHearts;
      final ownAdvanced=ownBeings.where((being)=>being.zoneIndex!=aiHome).length;
      final activeKnownTraps=state.visibleTraps.where((trap)=>!trap.disabled).length;
      score+=enemyIntruders*(22+difficulty.index*8);
      score+=ownAdvanced*(8+difficulty.index*5);
      score-=activeKnownTraps*12;
      if(aiHearts<=2 && enemiesInsideHome>=2 && homeGuards==0){
        score+=380+(2-aiHearts)*90+difficulty.index*35;
      }
      if(enemyIntruders==0 && ownAdvanced==0)score-=90;
    }
    score+=_diegoFormationScore(action,state,ownBeings);
    return score;
  }

  int _diegoFormationScore(
    DulaAiAction action,
    DulaAiStateView state,
    List<DulaAiBeingView> ownBeings,
  ){
    if(profile.id!=DulaAiTacticalProfile.diego.id)return 0;
    final opponentHome=state.viewerPlayerId=='player_a'?4:0;
    final rushers=ownBeings.where((being)=>
        being.beingId=='aswang'||being.beingId=='tikbalang').toList();
    final tiyanaks=ownBeings.where((being)=>being.beingId=='tiyanak').toList();
    final kapres=ownBeings.where((being)=>being.beingId=='kapre').toList();

    if(action.kind==DulaAiActionKind.summon){
      if(rushers.isEmpty){
        if(action.beingId=='aswang')return 240;
        if(action.beingId=='tikbalang')return 220;
        return -90;
      }
      if(tiyanaks.isEmpty){
        if(action.beingId=='tiyanak')return 250;
        return -65;
      }
      if(kapres.isEmpty && action.beingId=='kapre')return 225;
    }

    if(action.kind==DulaAiActionKind.move && action.destinationZone!=null){
      DulaAiBeingView? actor;
      for(final being in ownBeings){
        if(being.instanceId==action.actorInstanceId){actor=being;break;}
      }
      if(actor==null)return 0;
      final destination=action.destinationZone!;
      if(actor.beingId=='aswang'||actor.beingId=='tikbalang'){
        final before=(actor.zoneIndex-opponentHome).abs();
        final after=(destination-opponentHome).abs();
        return (after<before?110:0)+(destination==opponentHome?190:0);
      }
      if(actor.beingId=='tiyanak' && rushers.isNotEmpty){
        final rushZone=rushers.reduce((a,b)=>(a.zoneIndex-opponentHome).abs()<=(b.zoneIndex-opponentHome).abs()?a:b).zoneIndex;
        return destination==rushZone?(rushZone==opponentHome?280:190):0;
      }
      if(actor.beingId=='kapre' && tiyanaks.isNotEmpty){
        final tiyanakZone=tiyanaks.first.zoneIndex;
        if(state.activeTiyanakCryZone==tiyanakZone && destination==tiyanakZone)return 300;
        final before=(actor.zoneIndex-tiyanakZone).abs();
        final after=(destination-tiyanakZone).abs();
        if(after<before)return 85;
      }
    }

    if(action.kind==DulaAiActionKind.attackZone &&
        action.attackId=='tiyanak_cry' && tiyanaks.isNotEmpty){
      final zone=tiyanaks.first.zoneIndex;
      final rusherThere=rushers.any((being)=>being.zoneIndex==zone);
      return (rusherThere?230:40)+(zone==opponentHome?170:0)+(kapres.isNotEmpty?80:0);
    }
    return 0;
  }
}
