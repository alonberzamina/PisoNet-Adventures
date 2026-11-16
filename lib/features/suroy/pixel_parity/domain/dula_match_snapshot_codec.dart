import '../../../../core/models/battle_being_instance.dart';
import '../../../../core/models/trap_coin.dart';
import '../../../../data/prototype_beings.dart';
import '../../../../data/prototype_traps.dart';
import 'affinity_effect_type.dart';
import 'dula_engine.dart';
import 'dula_match_controller.dart';
import 'dula_runtime_rules.dart';
import 'pisonet_court_services.dart';
import 'personalized_combat_foundation.dart';

class DulaMatchSnapshotCodec {
  const DulaMatchSnapshotCodec._();

  static Map<String,dynamic> encode(DulaMatchController m)=>{
    'ruleset':m.ruleset.name,'courtId':m.courtDefinition.id,
    if(m.runtimeRules!=null)'runtimeRules':m.runtimeRules!.toJson(),
    'affinity':m.affinityEffectType.name,
    'beingTray':m.beingTrayQuantities,'trapTray':m.trapTrayQuantities,'powerTray':m.powerTrayQuantities,
    'playerABeingTray':m.playerABeingTrayQuantities,'playerBBeingTray':m.playerBBeingTrayQuantities,
    'playerATrapTray':m.playerATrapTrayQuantities,'playerBTrapTray':m.playerBTrapTrayQuantities,
    'playerAPowerTray':m.playerAPowerTrayQuantities,'playerBPowerTray':m.playerBPowerTrayQuantities,
    'beingEliminationVictoryEnabled':m.beingEliminationVictoryEnabled,
    'temporaryTerrainEffects':[
      for(final effect in m.temporaryTerrainEffects)effect.toJson(),
    ],
    'manananggalSplitBodies':[
      for(final state in m.manananggalSplitBodies.values)state.toJson(),
    ],
    'personalizedCombatStatuses':[
      for(final status in m.personalizedCombatStatuses)status.toJson(),
    ],
    'round':m.round,'currentPlayerId':m.currentPlayerId,'turnSequence':m.turnSequence,
    'playerACharge':m.playerACharge,'playerBCharge':m.playerBCharge,
    'playerAActions':m.playerAActions,'playerBActions':m.playerBActions,
    'playerALife':m.playerALife,'playerBLife':m.playerBLife,
    'playerAAllanEnergy':m.playerAAllanEnergy,'playerBAllanEnergy':m.playerBAllanEnergy,
    'matchOver':m.matchOver,'winnerPlayerId':m.winnerPlayerId,
    'activeBeings':[for(final b in m.activeBeings){'instanceId':b.instanceId,'ownerId':b.ownerId,'beingId':b.being.id,'zoneIndex':b.zoneIndex,'hp':b.hp,'maxHp':b.maxHp}],
    'exactHexByBeingInstance':m.exactHexByBeingInstance,
    'deployedTraps':[for(final t in m.deployedTraps){'instanceId':t.instanceId,'ownerId':t.ownerId,'trapId':t.trap.id,'zoneIndex':t.zoneIndex,'globalHex':t.globalHex}],
    'disabledTrapInstanceIds':m.disabledTrapInstanceIds.toList(),
    'playerABeingCopiesUsed':m.playerABeingCopiesUsed,'playerBBeingCopiesUsed':m.playerBBeingCopiesUsed,
    'playerATrapCopiesUsed':m.playerATrapCopiesUsed,'playerBTrapCopiesUsed':m.playerBTrapCopiesUsed,
    'playerAPowerCopiesUsed':m.playerAPowerCopiesUsed,'playerBPowerCopiesUsed':m.playerBPowerCopiesUsed,
    'summonedOnTurn':m.summonedOnTurn,'lastZoneAffinityHeals':m.lastZoneAffinityHeals,
    'affinityHealingRoundByBeing':m.affinityHealingRoundByBeing,
    'lastMovedRoundByBeing':m.lastMovedRoundByBeing,'lastAttackedRoundByBeing':m.lastAttackedRoundByBeing,
    'luringSongLastUsedRoundByBeing':m.luringSongLastUsedRoundByBeing,
    'ikotIkotLastUsedRoundByBeing':m.ikotIkotLastUsedRoundByBeing,
    'pagaspasLastUsedRoundByBeing':m.pagaspasLastUsedRoundByBeing,
    'punsoLastUsedRoundByBeing':m.punsoLastUsedRoundByBeing,
    'tabiTabiLastUsedRoundByBeing':m.tabiTabiLastUsedRoundByBeing,
    'balatKayoLastUsedRoundByBeing':m.balatKayoLastUsedRoundByBeing,
    'tabiTabiShieldByBeing':m.tabiTabiShieldByBeing,
    'movementDisabledThroughRoundByBeing':m.movementDisabledThroughRoundByBeing,
    'attackDisabledThroughRoundByBeing':m.attackDisabledThroughRoundByBeing,
    'tiyanakCryZoneByPlayer':m.tiyanakCryZoneByPlayer,'tiyanakCryTurnByPlayer':m.tiyanakCryTurnByPlayer,
    'playerAUsedBeingIds':m.playerAUsedBeingIds.toList(),'playerBUsedBeingIds':m.playerBUsedBeingIds.toList(),
    'pendingTriggeredTrapInstanceId':m.pendingTriggeredTrapInstanceId,
    'pendingTriggeredByBeingInstanceId':m.pendingTriggeredByBeingInstanceId,
    'pendingReactiveTrapId':m.pendingReactiveTrapId,'selectedTrapId':m.selectedTrapId,
    'pendingDirectAttackTargetPlayerId':m.pendingDirectAttackTargetPlayerId,
    'pendingDirectAttackAttackerInstanceId':m.pendingDirectAttackAttackerInstanceId,
    'pendingDirectAttackAttackId':m.pendingDirectAttackAttackId,
    'selectedBeingInstanceId':m.selectedBeingInstanceId,'selectedCoinBeingId':m.selectedCoinBeingId,
    'selectedTargetInstanceId':m.selectedTargetInstanceId,'selectedAttackId':m.selectedAttackId,
    'selectedTargetHexIndex':m.selectedTargetHexIndex,
    'selectedTargetZoneIndex':m.selectedTargetZoneIndex,'selectedTargetPlayerId':m.selectedTargetPlayerId,
    'lastSuccessfulAttackerA':m.lastSuccessfulAttackerA,'lastSuccessfulAttackerB':m.lastSuccessfulAttackerB,
    'battleLog':m.battleLog,
  };

  static DulaMatchController decode(Map<String,dynamic> j){
    final m=DulaMatchController(
      engine:DulaEngine(),
      ruleset:DulaRuleset.values.byName(j['ruleset'] as String),
      courtDefinition:BibayCourtManifest.byId(j['courtId'] as String),
      affinityEffectType:AffinityEffectType.values.byName(j['affinity'] as String),
      beingTrayQuantities:_ints(j['beingTray']),trapTrayQuantities:_ints(j['trapTray']),powerTrayQuantities:_ints(j['powerTray']),
      playerABeingTrayQuantities:_optionalInts(j['playerABeingTray']),playerBBeingTrayQuantities:_optionalInts(j['playerBBeingTray']),
      playerATrapTrayQuantities:_optionalInts(j['playerATrapTray']),playerBTrapTrayQuantities:_optionalInts(j['playerBTrapTray']),
      playerAPowerTrayQuantities:_optionalInts(j['playerAPowerTray']),playerBPowerTrayQuantities:_optionalInts(j['playerBPowerTray']),
      beingEliminationVictoryEnabled:j['beingEliminationVictoryEnabled'] as bool? ?? true,
      runtimeRules:DulaRuntimeRules.tryFromJson(j['runtimeRules']),
    );
    m.round=_int(j,'round');m.currentPlayerId=j['currentPlayerId'] as String;m.turnSequence=_int(j,'turnSequence');
    m.playerACharge=_int(j,'playerACharge');m.playerBCharge=_int(j,'playerBCharge');
    final temporaryTerrain=j['temporaryTerrainEffects'];
    if(temporaryTerrain is List){
      m.temporaryTerrainEffects.addAll(temporaryTerrain.map((raw)=>
        TemporaryTerrainEffect.fromJson(
          Map<String,Object?>.from(raw as Map),
        ),
      ));
    }
    final splitBodies=j['manananggalSplitBodies'];
    if(splitBodies is List){
      for(final raw in splitBodies){
        final state=ManananggalSplitBodyState.fromJson(
          Map<String,Object?>.from(raw as Map),
        );
        m.manananggalSplitBodies[state.linkId]=state;
      }
    }
    final personalizedStatuses=j['personalizedCombatStatuses'];
    if(personalizedStatuses is List){
      m.personalizedCombatStatuses.addAll(personalizedStatuses.map((raw)=>
        PersonalizedCombatStatus.fromJson(
          Map<String,Object?>.from(raw as Map),
        ),
      ));
    }
    m.playerAActions=_int(j,'playerAActions');m.playerBActions=_int(j,'playerBActions');
    m.playerALife=_int(j,'playerALife');m.playerBLife=_int(j,'playerBLife');
    m.playerAAllanEnergy=_int(j,'playerAAllanEnergy');m.playerBAllanEnergy=_int(j,'playerBAllanEnergy');
    m.matchOver=j['matchOver'] as bool;m.winnerPlayerId=j['winnerPlayerId'] as String?;
    for(final raw in (j['activeBeings'] as List)){final b=Map<String,dynamic>.from(raw as Map);m.activeBeings.add(BattleBeingInstance(instanceId:b['instanceId'] as String,ownerId:b['ownerId'] as String,being:prototypeBeings.firstWhere((v)=>v.id==b['beingId']),zoneIndex:b['zoneIndex'] as int,hp:b['hp'] as int,maxHp:b['maxHp'] as int));}
    final exactHexes=j['exactHexByBeingInstance'];
    if(exactHexes is Map)_map(m.exactHexByBeingInstance,exactHexes);
    // Migrate old/local peer snapshots that still contain a defeated Being's
    // former hex. A decoded match must never reintroduce ghost occupancy.
    m.releaseDefeatedBeingHexes();
    for(final raw in (j['deployedTraps'] as List)){final t=Map<String,dynamic>.from(raw as Map);m.deployedTraps.add(DeployedTrapInstance(instanceId:t['instanceId'] as String,ownerId:t['ownerId'] as String,trap:prototypeTraps.firstWhere((v)=>v.id==t['trapId']),zoneIndex:t['zoneIndex'] as int,globalHex:t['globalHex'] as int?));}
    _set(m.disabledTrapInstanceIds,j['disabledTrapInstanceIds']);
    _map(m.playerABeingCopiesUsed,j['playerABeingCopiesUsed']);_map(m.playerBBeingCopiesUsed,j['playerBBeingCopiesUsed']);
    _map(m.playerATrapCopiesUsed,j['playerATrapCopiesUsed']);_map(m.playerBTrapCopiesUsed,j['playerBTrapCopiesUsed']);
    _map(m.playerAPowerCopiesUsed,j['playerAPowerCopiesUsed']);_map(m.playerBPowerCopiesUsed,j['playerBPowerCopiesUsed']);
    _map(m.summonedOnTurn,j['summonedOnTurn']);_map(m.lastZoneAffinityHeals,j['lastZoneAffinityHeals']);
    _map(m.affinityHealingRoundByBeing,j['affinityHealingRoundByBeing']);_map(m.lastMovedRoundByBeing,j['lastMovedRoundByBeing']);
    _map(m.lastAttackedRoundByBeing,j['lastAttackedRoundByBeing']);_map(m.movementDisabledThroughRoundByBeing,j['movementDisabledThroughRoundByBeing']);
    if(j['luringSongLastUsedRoundByBeing'] is Map){
      _map(m.luringSongLastUsedRoundByBeing,j['luringSongLastUsedRoundByBeing']);
    }
    if(j['ikotIkotLastUsedRoundByBeing'] is Map){
      _map(m.ikotIkotLastUsedRoundByBeing,j['ikotIkotLastUsedRoundByBeing']);
    }
    if(j['pagaspasLastUsedRoundByBeing'] is Map){
      _map(m.pagaspasLastUsedRoundByBeing,j['pagaspasLastUsedRoundByBeing']);
    }
    if(j['punsoLastUsedRoundByBeing'] is Map){
      _map(m.punsoLastUsedRoundByBeing,j['punsoLastUsedRoundByBeing']);
    }
    if(j['tabiTabiLastUsedRoundByBeing'] is Map){
      _map(m.tabiTabiLastUsedRoundByBeing,j['tabiTabiLastUsedRoundByBeing']);
    }
    if(j['balatKayoLastUsedRoundByBeing'] is Map){
      _map(m.balatKayoLastUsedRoundByBeing,j['balatKayoLastUsedRoundByBeing']);
    }
    if(j['tabiTabiShieldByBeing'] is Map){
      _map(m.tabiTabiShieldByBeing,j['tabiTabiShieldByBeing']);
    }
    _map(m.attackDisabledThroughRoundByBeing,j['attackDisabledThroughRoundByBeing']);_map(m.tiyanakCryZoneByPlayer,j['tiyanakCryZoneByPlayer']);_map(m.tiyanakCryTurnByPlayer,j['tiyanakCryTurnByPlayer']);
    _set(m.playerAUsedBeingIds,j['playerAUsedBeingIds']);_set(m.playerBUsedBeingIds,j['playerBUsedBeingIds']);
    m.pendingTriggeredTrapInstanceId=j['pendingTriggeredTrapInstanceId'] as String?;m.pendingTriggeredByBeingInstanceId=j['pendingTriggeredByBeingInstanceId'] as String?;
    m.pendingReactiveTrapId=j['pendingReactiveTrapId'] as String?;m.selectedTrapId=j['selectedTrapId'] as String?;
    m.pendingDirectAttackTargetPlayerId=j['pendingDirectAttackTargetPlayerId'] as String?;m.pendingDirectAttackAttackerInstanceId=j['pendingDirectAttackAttackerInstanceId'] as String?;m.pendingDirectAttackAttackId=j['pendingDirectAttackAttackId'] as String?;
    m.selectedBeingInstanceId=j['selectedBeingInstanceId'] as String?;m.selectedCoinBeingId=j['selectedCoinBeingId'] as String?;m.selectedTargetInstanceId=j['selectedTargetInstanceId'] as String?;m.selectedAttackId=j['selectedAttackId'] as String?;m.selectedTargetHexIndex=j['selectedTargetHexIndex'] as int?;m.selectedTargetZoneIndex=j['selectedTargetZoneIndex'] as int?;m.selectedTargetPlayerId=j['selectedTargetPlayerId'] as String?;
    m.lastSuccessfulAttackerA=j['lastSuccessfulAttackerA'] as String?;m.lastSuccessfulAttackerB=j['lastSuccessfulAttackerB'] as String?;
    m.battleLog..clear()..addAll((j['battleLog'] as List).cast<String>());
    return m;
  }

  static int _int(Map<String,dynamic> j,String key)=>j[key] as int;
  static Map<String,int> _ints(Object? raw)=>Map<String,dynamic>.from(raw! as Map).map((k,v)=>MapEntry(k,v as int));
  static Map<String,int>? _optionalInts(Object? raw)=>raw is Map?_ints(raw):null;
  static void _map(Map<String,int> target,Object? raw)=>target.addAll(_ints(raw));
  static void _set(Set<String> target,Object? raw)=>target.addAll((raw as List).cast<String>());
}
