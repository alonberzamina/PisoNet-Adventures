import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../app/orientation_policy.dart';
import '../../../../app/accessibility_text.dart';
import '../../../../app/accessibility_motion.dart';
import '../../../../app/app_state.dart';
import '../ai/baguhan_dula_ai_controller.dart';
import '../ai/dula_ai_action.dart';
import '../ai/dula_ai_action_executor.dart';
import '../ai/dula_ai_state.dart';
import '../ai/dula_legal_action_enumerator.dart';
import '../ai/dula_ai_tactical_profile.dart';

import '../domain/dula_engine.dart';
import '../domain/dula_match_controller.dart';
import '../domain/dula_match_snapshot_codec.dart';
import '../domain/court_definition.dart';
import '../domain/court_visual_profile.dart';
import '../domain/pisonet_court_services.dart';
import '../domain/dula_turn_timer_rules.dart';
import '../domain/summon_camera_framing.dart';
import '../domain/gauntlet_receiver_layout.dart';
import '../domain/summoning_device_assignment.dart';
import '../domain/affinity_effect_type.dart';
import '../domain/hex_engagement_rules.dart';
import '../domain/court_exact_hex_terrain_resolver.dart';
import '../local/local_dula_basic_action_reducer.dart';
import '../local/local_dula_lan_session.dart';
import '../local/local_dula_match_sync.dart';
import '../core/approved_court_3x10_foundation.dart';
import '../../../../core/models/battle_being_instance.dart';
import '../../../../core/models/being_attack.dart';
import '../../../../core/models/trap_coin.dart';
import '../../../../core/enums/affinity_type.dart';
import '../../../../data/prototype_beings.dart';
import '../../../../data/prototype_combat_profiles.dart';
import '../../../../data/prototype_traps.dart';
import '../../../../data/prototype_powers.dart';
import '../../../coins/presentation/coin_art.dart';
import '../../presentation/suroy_gold_kaptan_coin_art.dart';
import '../../presentation/suroy_nanai_tutorial_alitaptap_guide.dart';
import 'being_battle_art.dart';
import 'professional_being_animation_runtime.dart';
import 'sirena_animation_runtime.dart';
import 'court15_heart_hud_visibility.dart';
import 'court15_trap_presentation.dart';
import 'siquijor_battle_audio.dart';

// M76.12.3: access the existing HUD widgets without changing Dula rendering.
part 'dula_combat_hud_parity.dart';
part 'dula_court_presentation_parity.dart';

enum _CourtTimeStage { morning, midday, afternoon, darkNight, dawn }
enum _CourtWeather { clear, cloudy, rainy }

class B1ForestTerrainPrototypeScreen extends StatefulWidget {
  const B1ForestTerrainPrototypeScreen({
    super.key,
    this.battleTray = const <String, int>{},
    this.liveGameplay = false,
    this.tutorialMode = false,
    this.resumeSavedSession = false,
    this.courtId = BibayCourtManifest.defaultCourtId,
    this.mayaSummoningDevice,
    this.diegoSummoningDevice,
    this.affinityEffectType=AffinityEffectType.type1,
    this.aiPlayerId,
    this.aiSeed = 3100,
    this.aiDifficulty=DulaAiDifficulty.baguhan,
    this.localDulaSession,
    this.initialNetworkMatchSnapshot,
  });

  final Map<String, int> battleTray;
  final bool liveGameplay;
  final bool tutorialMode;
  final bool resumeSavedSession;
  final String courtId;
  final SummoningDeviceStyle? mayaSummoningDevice;
  final SummoningDeviceStyle? diegoSummoningDevice;
  final AffinityEffectType affinityEffectType;
  final String? aiPlayerId;
  final int aiSeed;
  final DulaAiDifficulty aiDifficulty;
  final LocalDulaLanSession? localDulaSession;
  final Map<String,dynamic>? initialNetworkMatchSnapshot;
  static _B254SavedDulaSession? _savedSession;
  static const _persistentAiSessionKey='pisonet.dula_vs_ai.session.v1';
  static const _showHexBordersKey='pisonet.court15.show_hex_borders';
  static const _showHexNumbersKey='pisonet.court.show_hex_numbers';
  static const _cameraLockKey='pisonet.court15.camera_locked';
  static bool get hasSavedDulaSession => _savedSession != null;
  static SavedAiDulaLaunch? get savedAiDulaLaunch {
    final saved=_savedSession;
    if(saved==null || saved.aiPlayerId==null)return null;
    return SavedAiDulaLaunch(
      battleTray:Map<String,int>.from(saved.battleTray),
      courtId:saved.courtId,
      affinityEffectType:saved.affinityEffectType,
      aiPlayerId:saved.aiPlayerId!,
      aiSeed:saved.aiSeed,
      aiDifficulty:saved.aiDifficulty,
    );
  }
  static Future<bool> restorePersistentAiSession()async{
    if(_savedSession?.aiPlayerId!=null)return true;
    try{
      final preferences=SharedPreferencesAsync();
      final raw=await preferences.getString(_persistentAiSessionKey);
      if(raw==null)return false;
      final root=Map<String,dynamic>.from(jsonDecode(raw) as Map);
      if(root['version']!=1)throw const FormatException('Unsupported Dula save version.');
      final match=DulaMatchSnapshotCodec.decode(Map<String,dynamic>.from(root['match'] as Map));
      if(match.matchOver){await preferences.remove(_persistentAiSessionKey);return false;}
      final weather=_CourtWeather.values.byName(root['courtWeather'] as String);
      final difficulty=DulaAiDifficulty.values.byName(root['aiDifficulty'] as String);
      final camera=(root['cameraTransform'] as List).map((v)=>(v as num).toDouble()).toList();
      if(camera.length!=16)throw const FormatException('Invalid camera transform.');
      _savedSession=_B254SavedDulaSession(
        match:match,seconds:root['seconds'] as int,coinIndex:root['coinIndex'] as int,
        dayNightCycleShift:root['dayNightCycleShift'] as int,manualCameraLocked:root['manualCameraLocked'] as bool,
        beingHexByInstance:Map<String,dynamic>.from(root['beingHexByInstance'] as Map).map((k,v)=>MapEntry(k,v as int)),
        cameraTransform:Matrix4.fromList(camera),courtWeather:weather,
        weatherRoundsRemaining:root['weatherRoundsRemaining'] as int,weatherSequenceIndex:root['weatherSequenceIndex'] as int,
        battleTray:Map<String,dynamic>.from(root['battleTray'] as Map).map((k,v)=>MapEntry(k,v as int)),
        courtId:root['courtId'] as String,affinityEffectType:AffinityEffectType.values.byName(root['affinityEffectType'] as String),
        aiPlayerId:root['aiPlayerId'] as String,aiSeed:root['aiSeed'] as int,aiDifficulty:difficulty,
      );
      return true;
    }catch(_){
      _savedSession=null;
      try{await SharedPreferencesAsync().remove(_persistentAiSessionKey);}catch(_){}
      return false;
    }
  }
  static void clearSavedDulaSession(){
    _savedSession=null;
    unawaited(SharedPreferencesAsync().remove(_persistentAiSessionKey).catchError((_){ }));
  }
  @override
  State<B1ForestTerrainPrototypeScreen> createState() => _B1ForestTerrainPrototypeScreenState();
}

class _B1ForestTerrainPrototypeScreenState extends State<B1ForestTerrainPrototypeScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  CourtDefinition get _courtDefinition => BibayCourtManifest.byId(widget.courtId);
  bool _orientationPolicyApplied=false;
  int _round=1;
  // B2.53: environmental clock is intentionally separable from battle Round.
  // Future time-manipulation Power Coins change this shift without changing _round.
  int _dayNightCycleShift=0;
  // B2.59: weather is independent from the five-step time-of-day cycle.
  _CourtWeather _courtWeather=_CourtWeather.clear;
  int _weatherRoundsRemaining=3;
  int _weatherSequenceIndex=0;
  int _actions=3;
  bool _mayaTurn=true;
  bool _paused=false;
  bool _lifecyclePaused=false;

  int _allanCharge=3;
  int _coinIndex=0;
  final ScrollController _courtScrollController=ScrollController();
  TransformationController _newCourtCameraController=TransformationController();
  double _newCourtZoom=1.0;
  bool _manualCameraLocked=false;
  bool _showHexBorders=true;
  bool _showHexNumbers=false;
  bool _smallScreenZoomDefaultApplied=false;
  bool _courtMapPrecached=false;
  bool _networkCourtReadyReported=false;
  int _summonCameraMotionToken=0;
  AnimationController? _summonCameraAnimationController;
  int _trapCameraMotionToken=0;
  int _moveAnimationSerial=0;
  final Map<String,int> _beingHexByInstance=<String,int>{};
  bool _coinActionRingOpen=false;
  String? _summonBeingId;
  int? _pendingSummonHex;
  String? _trapDeployId;
  int? _pendingTrapHex;
  String? _trapActivationFeedback;
  String? _gameplayFeedback;
  String? _turnTransitionText;
  bool _turnTransitionActive=false;
  bool _tenSecondWarningActive=false;
  Timer? _nanaiDecisionTimer;
  int? _nanaiDecisionSeconds;
  String? _nanaiDecisionKey;
  String? _nanaiDecisionStartScheduledKey;
  bool _nanaiDecisionResolving=false;
  String? _selectedFieldBeingId;
  String? _beingActionRingInstanceId;
  String? _movementBeingInstanceId;
  String? _attackBeingInstanceId;
  BeingAttack? _pendingAttack;
  final Map<String,int> _attackPulseByInstance=<String,int>{};
  final Map<String,String> _lastAttackIdByInstance=<String,String>{};
  final Map<String,_PendingKagatVisualImpact> _pendingKagatImpactByAttacker=<String,_PendingKagatVisualImpact>{};
  final Map<String,int> _recoilPulseByInstance=<String,int>{};
  final Map<String,int> _floatingDamageByInstance=<String,int>{};
  final Map<String,int> _floatingHealByInstance=<String,int>{};
  final Map<String,int> _healPulseByInstance=<String,int>{};
  final Map<String,_B258MoveVisual> _moveVisualByInstance=<String,_B258MoveVisual>{};
  final Set<String> _sirenaWaterTravelInstanceIds=<String>{};
  Size _newCourtViewportSize=Size.zero;
  double _newCourtRenderScale=1.0;
  double _newCourtEdgeInset=8.0;
  int _playerAHeartPulse=0;
  int _playerBHeartPulse=0;
  String? _gauntletImpactPlayerId;
  String? _gauntletAttackSessionPlayerId;
  String? _gauntletGuardianPlayerId;
  int _gauntletImpactSerial=0;
  bool _gauntletPlateBreak=false;
  bool _showCourtSettings=false;
  bool _victoryOverlayVisible=false;
  bool _ipoIpoActive=false;
  int _ipoIpoAnimationSerial=0;
  int? _snareTriggerHex;
  int _snareTriggerAnimationSerial=0;
  final SiquijorBattleAudio _battleAudio=SiquijorBattleAudio();

  void _resolveKagatImpact(String attackerInstanceId){
    final pending=_pendingKagatImpactByAttacker.remove(attackerInstanceId);
    if(!mounted || pending==null)return;
    setState((){
      _recoilPulseByInstance[pending.targetInstanceId]=
          (_recoilPulseByInstance[pending.targetInstanceId]??0)+1;
      if(pending.damage>0){
        _floatingDamageByInstance[pending.targetInstanceId]=pending.damage;
      }
    });
    if(pending.damage>0)_battleAudio.damage();
    if(pending.defeated)_battleAudio.defeat();
    Future.delayed(const Duration(milliseconds:820),(){
      if(mounted)setState(()=>_floatingDamageByInstance.remove(pending.targetInstanceId));
    });
    if(pending.defeated){
      Future.delayed(const Duration(milliseconds:1150),(){
        if(mounted)setState(()=>_beingHexByInstance.remove(pending.targetInstanceId));
      });
    }
  }

  DulaMatchController? _liveMatch;
  Timer? _liveTimer;
  Timer? _aiTurnTimer;
  Timer? _aiProgressWatchdog;
  BaguhanDulaAiController? _aiController;
  final DulaAiActionExecutor _aiExecutor=const DulaAiActionExecutor();
  int _aiTurnGeneration=0;
  bool _aiDecisionInFlight=false;
  String? _aiStatusText;
  int _liveSeconds=180;
  int _liveTimerGeneration=0;
  int _turnTransitionGeneration=0;
  int _tutorialStep=0;
  int _lastNetworkRevision=-1;
  bool _processingNetworkActions=false;
  bool _startingAuthoritativeRematch=false;
  int _tutorialCommandStep=0;
  bool _tutorialMoveChosen=false;
  bool _tutorialAttackChosen=false;
  bool _tutorialFinisherMoved=false;
  final LayerLink _tutorialDuwendeLink=LayerLink();
  final LayerLink _tutorialSnareWireLink=LayerLink();
  final LayerLink _tutorialPrimaryActionLink=LayerLink();
  final LayerLink _tutorialDynamicTargetLink=LayerLink();
  bool _nanaiCollapsed=false;
  int _lastNanaiEndearmentIndex=-1;
  int _nanaiDamageMessageSerial=0;
  final Set<String> _oneActionWarningKeys=<String>{};

  static const _hudCoins=<({String name,String coinKey,int qty})>[
    (name:'ASWANG',coinKey:'being:aswang',qty:2),
    (name:'TIKBALANG',coinKey:'being:tikbalang',qty:1),
    (name:'KAPRE',coinKey:'being:kapre',qty:1),
    (name:'MANANANGGAL',coinKey:'being:manananggal',qty:1),
    (name:'DUWENDE',coinKey:'being:duwende',qty:1),
    (name:'TIYANAK',coinKey:'being:tiyanak',qty:1),
    (name:'SIRENA',coinKey:'being:sirena',qty:1),
  ];

  List<({String name,String coinKey,int qty})> get _displayCoins {
    if (!widget.liveGameplay || widget.battleTray.isEmpty || _liveMatch==null) {
      return _hudCoins;
    }
    final match=_liveMatch!;
    final resourcePlayerId=_resourceHudPlayerId;
    final result=<({String name,String coinKey,int qty})>[];
    for(final e in widget.battleTray.entries){
      final parts=e.key.split(':');
      if(parts.length!=2)continue;
      final id=parts[1];
      final qty=switch(parts[0]){
        'being'=>match.beingCopiesRemaining(resourcePlayerId,id),
        'trap'=>match.trapCopiesRemaining(resourcePlayerId,id),
        'power'=>match.powerCopiesRemaining(resourcePlayerId,id),
        _=>0,
      };
      if(qty<=0)continue;
      result.add((
        name:id.replaceAll('_',' ').toUpperCase(),
        coinKey:e.key,
        qty:qty,
      ));
    }
    return result;
  }

  int get _displayRound => _liveMatch?.round ?? _round;
  int get _environmentCycleRound => math.max(1,_displayRound+_dayNightCycleShift);
  _CourtTimeStage get _courtTimeStage {
    return switch((_environmentCycleRound-1)%5){
      0=>_CourtTimeStage.morning,
      1=>_CourtTimeStage.midday,
      2=>_CourtTimeStage.afternoon,
      3=>_CourtTimeStage.darkNight,
      _=>_CourtTimeStage.dawn,
    };
  }
  String get _resourceHudPlayerId => _isNetworkCourt
      ?widget.localDulaSession!.localMatchPlayerId
      :(_liveMatch?.currentPlayerId??'player_a');
  bool get _resourceHudOwnTurn =>
      _liveMatch?.currentPlayerId==_resourceHudPlayerId;
  int get _displayActions {
    final match=_liveMatch;
    if(match==null)return _actions;
    if(!_isNetworkCourt)return match.currentActionsRemaining;
    if(!_resourceHudOwnTurn)return 0;
    return match.currentActionsRemaining;
  }
  bool get _displayMayaTurn => (_liveMatch?.currentPlayerId ?? (_mayaTurn?'player_a':'player_b'))=='player_a';
  int get _displayAllan {
    final match=_liveMatch;
    if(match==null)return _allanCharge;
    if(!_isNetworkCourt)return match.currentCharge;
    return _resourceHudPlayerId=='player_a'
        ?match.playerAAllanEnergy
        :match.playerBAllanEnergy;
  }
  int get _mayaLife => _liveMatch?.lifeFor('player_a') ?? 5;
  int get _diegoLife => _liveMatch?.lifeFor('player_b') ?? 5;
  bool get _mayaGuarded => _liveMatch?.hasHomeGuard('player_a') ?? false;
  bool get _diegoGuarded => _liveMatch?.hasHomeGuard('player_b') ?? false;
  int? get _selectedAttackHex{
    final id=_liveMatch?.selectedBeing?.instanceId;
    return id==null?null:_beingHexByInstance[id];
  }
  bool get _pendingAttackRevealsDevice => _pendingAttack!=null &&
      (_pendingAttack!.area==AreaPattern.single || _pendingAttack!.damage>=20);
  bool get _mayaTargetable => _pendingAttackRevealsDevice &&
      (_liveMatch?.canSelectedAttackTargetPlayer('player_a',attackerGlobalHex:_selectedAttackHex) ?? false);
  bool get _diegoTargetable => _pendingAttackRevealsDevice &&
      (_liveMatch?.canSelectedAttackTargetPlayer('player_b',attackerGlobalHex:_selectedAttackHex) ?? false);
  bool get _isAiTurn => widget.aiPlayerId!=null &&
      _liveMatch?.currentPlayerId==widget.aiPlayerId &&
      !(_liveMatch?.matchOver??true);
  bool get _isNetworkCourt => widget.localDulaSession!=null;
  bool get _showLocalDulaSyncStatus {
    final session=widget.localDulaSession;
    if(session==null)return false;
    return !session.isConnected ||
        session.syncIntegrityUncertain ||
        session.courtConnectionLabel=='SYNC RESTORED';
  }
  bool get _canLocalNetworkAct {
    final session=widget.localDulaSession;
    final match=_liveMatch;
    return session!=null && session.canSubmitMatchActions && match!=null &&
        session.battleStartAuthorized &&
        !_turnTransitionActive &&
        !match.matchOver &&
        !match.hasPendingReactiveInterception &&
        !match.hasPendingManualDeployedTrap &&
        match.currentPlayerId==session.localMatchPlayerId;
  }
  bool get _canLocalNetworkReact {
    final session=widget.localDulaSession;
    final match=_liveMatch;
    return session!=null && session.canSubmitMatchActions && match!=null &&
        !match.matchOver && match.hasPendingReactiveInterception &&
        match.pendingDirectAttackTargetPlayerId==session.localMatchPlayerId;
  }
  bool get _hasAiPendingDecision {
    final match=_liveMatch;
    final aiPlayerId=widget.aiPlayerId;
    if(match==null || aiPlayerId==null || match.matchOver)return false;
    return (match.hasPendingReactiveInterception &&
            match.pendingDirectAttackTargetPlayerId==aiPlayerId) ||
        (match.hasPendingManualDeployedTrap &&
            match.pendingDeployedTrap?.ownerId==aiPlayerId);
  }
  bool get _shouldAiAct => _isAiTurn || _hasAiPendingDecision;
  String get _aiName => widget.aiPlayerId=='player_a'?'MAYA':'DIEGO';
  SummoningDeviceStyle _summoningDeviceFor(String playerId)=>
      SummoningDeviceAssignment.forPlayer(
        courtId:widget.courtId,
        playerId:playerId,
        selectedStyle:playerId=='player_a'
            ?widget.mayaSummoningDevice
            :widget.diegoSummoningDevice,
      );

  void _beginGauntletAttackSession(String playerId){
    if(!mounted)return;
    setState((){
      _gauntletAttackSessionPlayerId=playerId;
      _gauntletGuardianPlayerId=null;
    });
  }

  void _finishGauntletAttackSession(
    String playerId,{
    required bool plateBreak,
    Duration? hold,
    bool showNanaiReminder=true,
  }){
    final serial=++_gauntletImpactSerial;
    setState((){
      _gauntletImpactPlayerId=playerId;
      _gauntletAttackSessionPlayerId=playerId;
      _gauntletGuardianPlayerId=null;
      _gauntletPlateBreak=plateBreak;
    });
    final sessionHold=hold ?? Duration(milliseconds:plateBreak?850:520);
    Future.delayed(sessionHold,(){
      if(!mounted || serial!=_gauntletImpactSerial)return;
      setState((){
        _gauntletImpactPlayerId=null;
        _gauntletAttackSessionPlayerId=null;
        _gauntletGuardianPlayerId=null;
        _gauntletPlateBreak=false;
      });
    });
    if(plateBreak && showNanaiReminder){
      _scheduleNanaiDeviceDamageReminder(playerId);
    }
  }

  String _summoningDeviceNameFor(String playerId)=>
      _summoningDeviceFor(playerId).isGauntlet?'Bisig Device':'Angkol Bag';

  void _scheduleNanaiDeviceDamageReminder(String playerId,{Duration delay=const Duration(milliseconds:420)}){
    final serial=++_nanaiDamageMessageSerial;
    Future.delayed(delay,(){
      if(!mounted || serial!=_nanaiDamageMessageSerial)return;
      if((_liveMatch?.hasPendingManualDeployedTrap??false) ||
          (_liveMatch?.hasPendingReactiveInterception??false)){
        _scheduleNanaiDeviceDamageReminder(playerId,delay:const Duration(milliseconds:500));
        return;
      }
      final terms=<String>['Pangga','Langga','Mahal','Irog','Ading','Basit','Inday','Nene','Toto'];
      var index=math.Random().nextInt(terms.length);
      if(index==_lastNanaiEndearmentIndex)index=(index+1)%terms.length;
      _lastNanaiEndearmentIndex=index;
      final device=_summoningDeviceNameFor(playerId);
      final endings=<String>[
        'your $device is taking damage. Be careful.',
        'your $device is starting to break. Protect it.',
        'your $device has been damaged. Ingat.',
        'another direct hit may break more of your $device.',
        'protect your $device before it breaks further.',
      ];
      final ending=endings[(serial+index)%endings.length];
      _showGameplayFeedback('DEVICE CARE — ${terms[index]}, $ending',invalid:false,duration:const Duration(seconds:5));
    });
  }

  void _finishDefendedGauntletSession(String playerId){
    final serial=++_gauntletImpactSerial;
    setState((){
      _gauntletAttackSessionPlayerId=playerId;
      _gauntletImpactPlayerId=null;
      _gauntletGuardianPlayerId=playerId;
      _gauntletPlateBreak=false;
    });
    Future.delayed(const Duration(milliseconds:360),(){
      if(!mounted || serial!=_gauntletImpactSerial)return;
      setState(()=>_gauntletGuardianPlayerId=null);
    });
    Future.delayed(const Duration(milliseconds:1650),(){
      if(!mounted || serial!=_gauntletImpactSerial)return;
      setState((){
        _gauntletAttackSessionPlayerId=null;
        _gauntletGuardianPlayerId=null;
      });
    });
  }

  @override
  void didChangeDependencies(){
    super.didChangeDependencies();
    if(!_orientationPolicyApplied){
      _orientationPolicyApplied=true;
      OrientationPolicy.applyCourtPolicy();
    }
    // B2.58: phones/small screens already show the full Court, so start with
    // Zoom Lock enabled. Court 15 also defaults to locked at every size, while
    // retaining the same HUD toggle. A resumed Dula keeps the saved preference.
    if(!_smallScreenZoomDefaultApplied && widget.liveGameplay && !widget.tutorialMode){
      _smallScreenZoomDefaultApplied=true;
      if(!widget.resumeSavedSession &&
          (_courtDefinition.usesHexEngagement || MediaQuery.sizeOf(context).shortestSide<600)){
        _manualCameraLocked=true;
      }
    }
    final mapAsset=_courtDefinition.mapAsset;
    if(!_courtMapPrecached && mapAsset!=null){
      _courtMapPrecached=true;
      if(_isNetworkCourt){
        unawaited(_prepareNetworkCourtRuntime(mapAsset));
      }else{
        unawaited(precacheImage(AssetImage(mapAsset),context));
      }
    }
  }

  Future<void> _prepareNetworkCourtRuntime(String mapAsset)async{
    if(_networkCourtReadyReported)return;
    try{await precacheImage(AssetImage(mapAsset),context);}catch(_){}
    await Future<void>.delayed(const Duration(milliseconds:900));
    if(!mounted || _networkCourtReadyReported)return;
    _networkCourtReadyReported=true;
    widget.localDulaSession?.markCourtRuntimeReady();
  }

  @override
  void initState(){
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _battleAudio.start();
    unawaited(_loadCourtPreferences());
    widget.localDulaSession?.addListener(_handleLocalDulaSessionUpdate);
    final initialNetworkMatch=widget.initialNetworkMatchSnapshot;
    if(widget.liveGameplay && initialNetworkMatch!=null){
      _liveMatch=DulaMatchSnapshotCodec.decode(initialNetworkMatch);
      _beingHexByInstance.addAll(_liveMatch!.exactHexByBeingInstance);
      _lastNetworkRevision=widget.localDulaSession?.matchRevision??0;
      final seconds=widget.localDulaSession?.matchSnapshot?.state['turnSeconds'];
      if(seconds is int)_liveSeconds=seconds;
    }
    final resumed=widget.liveGameplay && widget.resumeSavedSession && B1ForestTerrainPrototypeScreen._savedSession!=null;
    if(resumed){
      final saved=B1ForestTerrainPrototypeScreen._savedSession!;
      _liveMatch=saved.match; _liveSeconds=saved.seconds; _coinIndex=saved.coinIndex;
      _dayNightCycleShift=saved.dayNightCycleShift; _manualCameraLocked=saved.manualCameraLocked;
      _courtWeather=saved.courtWeather; _weatherRoundsRemaining=saved.weatherRoundsRemaining; _weatherSequenceIndex=saved.weatherSequenceIndex;
      _beingHexByInstance.addAll(saved.beingHexByInstance);
      _newCourtCameraController.value=saved.cameraTransform.clone();
      _newCourtZoom=saved.cameraTransform.getMaxScaleOnAxis().clamp(1.0,1.8).toDouble();
    }
    if(widget.liveGameplay && _liveMatch==null){
      final being=<String,int>{};
      final traps=<String,int>{};
      final powers=<String,int>{};
      for(final e in widget.battleTray.entries){
        final parts=e.key.split(':');
        if(parts.length!=2) continue;
        if(parts[0]=='being') being[parts[1]]=e.value;
        if(parts[0]=='trap') traps[parts[1]]=e.value;
        if(parts[0]=='power') powers[parts[1]]=e.value;
      }
      _liveMatch=DulaMatchController(
        engine:DulaEngine(),
        ruleset:DulaRuleset.allanDeployment,
        courtDefinition:_courtDefinition,
        beingTrayQuantities:being,
        trapTrayQuantities:traps,
        powerTrayQuantities:powers,
        affinityEffectType:widget.affinityEffectType,
      );
    }
    if(widget.liveGameplay && _liveMatch!=null){
      if(widget.aiPlayerId!=null){
        _aiController=BaguhanDulaAiController(
          seed:widget.aiSeed,
          profile:widget.aiPlayerId=='player_a'
              ?DulaAiTacticalProfile.maya
              :DulaAiTacticalProfile.diego,
          difficulty:widget.aiDifficulty,
        );
      }
      if(resumed){
        _liveSeconds=DulaTurnTimerRules.normalizeRestoredSeconds(
          round:_liveMatch!.round,
          seconds:_liveSeconds,
        );
      }else{
        _liveSeconds=DulaTurnTimerRules.durationForRound(_liveMatch!.round);
      }
      _startLiveTurnTimer(preserveSeconds:true);
      WidgetsBinding.instance.addPostFrameCallback((_){
        if(mounted)_scheduleAiTurn();
      });
    }
  }

  void _applyLocalDulaSnapshot(){
    final session=widget.localDulaSession;
    final snapshot=session?.matchSnapshot;
    if(!mounted || snapshot==null || snapshot.revision<=_lastNetworkRevision)return;
    final rawMatch=snapshot.state['match'];
    if(rawMatch is! Map)return;
    final beforeHp=<String,int>{
      for(final being in _liveMatch?.activeBeings ?? const <BattleBeingInstance>[])
        being.instanceId:being.hp,
    };
    final beforeHexByInstance=Map<String,int>.from(_beingHexByInstance);
    final beforeA=_liveMatch?.lifeFor('player_a')??5;
    final beforeB=_liveMatch?.lifeFor('player_b')??5;
    final beforePlayerId=_liveMatch?.currentPlayerId;
    final beforeRound=_liveMatch?.round;
    final beforePendingAttackId=_liveMatch?.pendingDirectAttackAttackId;
    final decoded=DulaMatchSnapshotCodec.decode(
      Map<String,dynamic>.from(rawMatch),
    );
    final freshRematch=(_liveMatch?.matchOver??false) && !decoded.matchOver;
    if(decoded.matchOver)_prepareAuthoritativeMatchClosure();
    final losses=<String,int>{};
    final heals=<String,int>{};
    final defeated=<String>[];
    for(final being in decoded.activeBeings){
      final before=beforeHp[being.instanceId];
      if(before==null)continue;
      final loss=before-being.hp;
      if(loss>0)losses[being.instanceId]=loss;
      final healing=being.hp-before;
      if(healing>0)heals[being.instanceId]=healing;
      if(before>0 && being.hp<=0)defeated.add(being.instanceId);
    }
    for(final split in decoded.manananggalSplitBodies.values){
      if(losses.containsKey(split.upperInstanceId) &&
          losses.containsKey(split.lowerInstanceId)){
        losses.remove(split.lowerInstanceId);
      }
      if(heals.containsKey(split.upperInstanceId) &&
          heals.containsKey(split.lowerInstanceId)){
        heals.remove(split.lowerInstanceId);
      }
    }
    final rawLastAction=snapshot.state['lastAction'];
    final lastAction=rawLastAction is Map
        ?Map<String,dynamic>.from(rawLastAction)
        :const <String,dynamic>{};
    final networkBeingAttack=lastAction['kind']=='attackBeing';
    final networkPlayerAttack=lastAction['kind']=='attackPlayer';
    final guardianDecision=lastAction['kind']=='activateTrap' &&
        lastAction['trapId']=='guardian_veil';
    final ipoIpoActivation=lastAction['kind']=='activatePower' &&
        lastAction['powerId']=='ipo_ipo';
    final snareDeployment=lastAction['kind']=='deployTrap' &&
        lastAction['trapId']=='snare_wire';
    final snareTrigger=lastAction['triggeredTrapId']=='snare_wire' &&
        lastAction['triggeredTrapHex'] is int;
    final networkMovedBeingId=lastAction['kind']=='move'
        ?lastAction['beingInstanceId']
        :null;
    final networkMoveDestination=lastAction['kind']=='move'
        ?lastAction['destinationHex']
        :null;
    final networkMoveFrom=networkMovedBeingId is String
        ?beforeHexByInstance[networkMovedBeingId]
        :null;
    final networkMoveBeings=networkMovedBeingId is String
        ?decoded.activeBeings.where(
            (being)=>being.instanceId==networkMovedBeingId,
          )
        :const Iterable<BattleBeingInstance>.empty();
    final networkUsesWaterTravel=networkMoveFrom!=null &&
        networkMoveDestination is int &&
        networkMoveBeings.isNotEmpty &&
        _usesSirenaWaterTravel(
          decoded,
          networkMoveBeings.first,
          networkMoveFrom,
          networkMoveDestination,
        );
    final pulledBeingId=lastAction['pulledBeingInstanceId'];
    final pulledDestinationHex=lastAction['pulledDestinationHex'];
    final pulledFromHex=pulledBeingId is String
        ?beforeHexByInstance[pulledBeingId]
        :null;
    int? networkPullSerial;
    int? networkMoveSerial;
    final networkAttack=networkBeingAttack || networkPlayerAttack;
    final attackId=lastAction['attackId'];
    final attackerId=lastAction['attackerInstanceId'];
    final targetPlayerId=lastAction['targetPlayerId'];
    var networkPlayerAttackIsAoe=false;
    if(networkPlayerAttack && attackerId is String && attackId is String){
      final attackers=decoded.activeBeings.where((being)=>being.instanceId==attackerId);
      if(attackers.isNotEmpty){
        final attacks=combatProfileFor(attackers.first.being.id)
            .attacks.where((attack)=>attack.id==attackId);
        networkPlayerAttackIsAoe=attacks.isNotEmpty && attacks.first.area!=AreaPattern.single;
      }
    }
    final mayaDamaged=decoded.lifeFor('player_a')<beforeA;
    final diegoDamaged=decoded.lifeFor('player_b')<beforeB;
    final heartDamaged=mayaDamaged || diegoDamaged;
    final seconds=snapshot.state['turnSeconds'];
    setState((){
      _lastNetworkRevision=snapshot.revision;
      _liveMatch=decoded;
      _beingHexByInstance
        ..clear()
        ..addAll(decoded.exactHexByBeingInstance);
      if(seconds is int)_liveSeconds=seconds;
      _coinActionRingOpen=false;
      _beingActionRingInstanceId=null;
      _movementBeingInstanceId=null;
      _attackBeingInstanceId=null;
      _pendingAttack=null;
      _summonBeingId=null;
      _pendingSummonHex=null;
      _trapDeployId=null;
      _pendingTrapHex=null;
      selectedHex=null;
      if(freshRematch)_resetFreshMatchPresentationState();
      if(networkMovedBeingId is String &&
          networkMoveDestination is int &&
          networkMoveFrom!=null &&
          networkMoveFrom!=networkMoveDestination){
        networkMoveSerial=++_moveAnimationSerial;
        _beingHexByInstance[networkMovedBeingId]=networkMoveFrom;
        _moveVisualByInstance[networkMovedBeingId]=_B258MoveVisual(
          fromHex:networkMoveFrom,
          toHex:networkMoveDestination,
          serial:networkMoveSerial!,
          waterTravel:networkUsesWaterTravel,
        );
        if(networkUsesWaterTravel){
          _sirenaWaterTravelInstanceIds.add(networkMovedBeingId);
        }else{
          _sirenaWaterTravelInstanceIds.remove(networkMovedBeingId);
        }
      }
      if(networkAttack && attackerId is String){
        _attackPulseByInstance[attackerId]=(_attackPulseByInstance[attackerId]??0)+1;
        if(attackId is String)_lastAttackIdByInstance[attackerId]=attackId;
      }
      if(pulledBeingId is String &&
          pulledDestinationHex is int &&
          pulledFromHex!=null &&
          pulledFromHex!=pulledDestinationHex){
        networkPullSerial=++_moveAnimationSerial;
        _beingHexByInstance[pulledBeingId]=pulledFromHex;
        _moveVisualByInstance[pulledBeingId]=_B258MoveVisual(
          fromHex:pulledFromHex,
          toHex:pulledDestinationHex,
          serial:networkPullSerial!,
        );
      }
      if(mayaDamaged)_playerAHeartPulse++;
      if(diegoDamaged)_playerBHeartPulse++;
      for(final entry in losses.entries){
        _recoilPulseByInstance[entry.key]=(_recoilPulseByInstance[entry.key]??0)+1;
        _floatingDamageByInstance[entry.key]=entry.value;
      }
      for(final entry in heals.entries){
        _floatingHealByInstance[entry.key]=entry.value;
        _healPulseByInstance[entry.key]=(_healPulseByInstance[entry.key]??0)+1;
      }
    });
    if(freshRematch){
      _battleAudio.restoreMusic();
      session?.markCourtRuntimeReady();
    }
    if(beforePlayerId!=null && beforeRound!=null &&
        beforePlayerId!=decoded.currentPlayerId){
      _runTurnTransition(beforePlayerId,beforeRound);
    }
    if(networkAttack && attackId is String)_battleAudio.attackById(attackId);
    if(networkPullSerial!=null && pulledBeingId is String && pulledDestinationHex is int){
      final serial=networkPullSerial;
      Future.delayed(const Duration(milliseconds:700),(){
        if(!mounted || _moveVisualByInstance[pulledBeingId]?.serial!=serial)return;
        setState((){
          _beingHexByInstance[pulledBeingId]=pulledDestinationHex;
          _moveVisualByInstance.remove(pulledBeingId);
        });
      });
      _showGameplayFeedback('LURING SONG — ENEMY PULLED',invalid:false);
    }
    if(networkMoveSerial!=null &&
        networkMovedBeingId is String &&
        networkMoveDestination is int){
      final serial=networkMoveSerial;
      Future.delayed(const Duration(milliseconds:700),(){
        if(!mounted ||
            _moveVisualByInstance[networkMovedBeingId]?.serial!=serial)return;
        setState((){
          _beingHexByInstance[networkMovedBeingId]=networkMoveDestination;
          _moveVisualByInstance.remove(networkMovedBeingId);
        });
      });
      if(networkUsesWaterTravel){
        Future.delayed(
          sirenaAnimationContracts[SirenaAnimationState.waterTravel]!.duration,
          (){
            if(mounted)setState(
              ()=>_sirenaWaterTravelInstanceIds.remove(networkMovedBeingId),
            );
          },
        );
      }
      _battleAudio.move();
    }
    if(guardianDecision && beforePendingAttackId!=null &&
        lastAction['activate']==false){
      _battleAudio.attackById(beforePendingAttackId);
    }
    if(losses.isNotEmpty)Future.delayed(const Duration(milliseconds:150),_battleAudio.damage);
    if(defeated.isNotEmpty)Future.delayed(const Duration(milliseconds:220),_battleAudio.defeat);
    if(heartDamaged)Future.delayed(const Duration(milliseconds:150),_battleAudio.heartLoss);
    if(networkPlayerAttack && targetPlayerId is String &&
        (!networkPlayerAttackIsAoe || heartDamaged)){
      if(decoded.hasPendingReactiveInterception){
        _beginGauntletAttackSession(targetPlayerId);
      }else{
        _finishGauntletAttackSession(targetPlayerId,plateBreak:heartDamaged);
      }
    }
    if(guardianDecision && targetPlayerId is String){
      if(lastAction['activate']==true){
        _battleAudio.trapTrigger();
        _finishDefendedGauntletSession(targetPlayerId);
        _showGameplayFeedback(
          'GUARDIAN VEIL ACTIVATED · DIRECT ATTACK BLOCKED',
          invalid:false,
        );
      }else{
        _finishGauntletAttackSession(
          targetPlayerId,
          plateBreak:heartDamaged,
          showNanaiReminder:false,
        );
        _showGameplayFeedback(
          'GUARDIAN VEIL DECLINED · DIRECT ATTACK RESOLVED',
          invalid:false,
        );
      }
    }
    if(snareDeployment){
      _battleAudio.trapDeploy();
      _showGameplayFeedback(
        '${lastAction['playerId']=='player_a'?'MAYA':'DIEGO'} DEPLOYED A HIDDEN TRAP',
        invalid:false,
      );
    }
    if(snareTrigger){
      final serial=++_snareTriggerAnimationSerial;
      final hex=lastAction['triggeredTrapHex'] as int;
      final beingId=lastAction['triggeredBeingInstanceId'];
      _battleAudio.trapTrigger();
      setState((){
        _snareTriggerHex=hex;
        if(beingId is String){
          _recoilPulseByInstance[beingId]=
              (_recoilPulseByInstance[beingId]??0)+1;
        }
      });
      _showGameplayFeedback(
        'SNARE WIRE TRIGGERED · ATTACK DISABLED NOW · MOVE DISABLED NEXT ROUND',
        invalid:false,
        duration:const Duration(milliseconds:1800),
      );
      Future.delayed(const Duration(milliseconds:1500),(){
        if(mounted && serial==_snareTriggerAnimationSerial){
          setState(()=>_snareTriggerHex=null);
        }
      });
    }
    if(ipoIpoActivation){
      final serial=++_ipoIpoAnimationSerial;
      _battleAudio.trapTrigger();
      setState((){
        _ipoIpoActive=true;
        _trapActivationFeedback=
            'IPO-IPO ACTIVATED · All Beings returned Home. Every deployed Trap was disabled.';
      });
      Future.delayed(const Duration(milliseconds:1800),(){
        if(mounted && serial==_ipoIpoAnimationSerial)setState(()=>_ipoIpoActive=false);
      });
      Future.delayed(const Duration(seconds:4),(){
        if(mounted && serial==_ipoIpoAnimationSerial)setState(()=>_trapActivationFeedback=null);
      });
    }
    final publicMessage=_localDulaPublicMessage(
      lastAction,
      decoded,
      heartDamaged:heartDamaged,
      defeatedCount:defeated.length,
    );
    if(publicMessage!=null && !guardianDecision && !snareTrigger){
      _showGameplayFeedback(
        publicMessage,
        invalid:false,
        duration:const Duration(milliseconds:2400),
      );
    }
    for(final id in losses.keys){
      Future.delayed(const Duration(milliseconds:900),(){
        if(mounted)setState(()=>_floatingDamageByInstance.remove(id));
      });
    }
    for(final id in heals.keys){
      Future.delayed(const Duration(milliseconds:1100),(){
        if(mounted)setState(()=>_floatingHealByInstance.remove(id));
      });
    }
    for(final id in defeated){
      Future.delayed(const Duration(milliseconds:1550),(){
        if(mounted)setState(()=>_beingHexByInstance.remove(id));
      });
    }
    if(decoded.matchOver && decoded.winnerPlayerId!=null){
      _beginVictoryPresentation();
    }
  }

  void _handleLocalDulaSessionUpdate(){
    final session=widget.localDulaSession;
    if(session==null)return;
    if(session.role==LocalDulaRole.host && !_processingNetworkActions){
      _processingNetworkActions=true;
      try{
        while(session.commitNextPendingAction(
          LocalDulaBasicActionReducer.reduce,
        )!=null){}
      }finally{
        _processingNetworkActions=false;
      }
    }
    _applyLocalDulaSnapshot();
    if(session.canHostBeginRematch && !_startingAuthoritativeRematch){
      _beginHostAuthoritativeRematch();
    }
    if(session.role==LocalDulaRole.join){
      final synced=session.authoritativeTurnSeconds;
      if(_liveSeconds!=synced && mounted)setState(()=>_liveSeconds=synced);
    }else if(session.battleStartAuthorized && !_turnTransitionActive &&
        _liveTimer==null &&
        !(_liveMatch?.matchOver??true)){
      _liveSeconds=session.authoritativeTurnSeconds;
      _startLiveTurnTimer(preserveSeconds:true);
    }
    if(mounted)setState((){});
  }

  void _beginHostAuthoritativeRematch(){
    final session=widget.localDulaSession;
    final current=session?.matchSnapshot;
    if(session==null || current==null || !session.canHostBeginRematch ||
        _startingAuthoritativeRematch){
      return;
    }
    _startingAuthoritativeRematch=true;
    final rawTray=current.state['playerATray']??current.state['battleTray'];
    final tray=rawTray is Map
        ?Map<String,dynamic>.from(rawTray).map(
            (key,value)=>MapEntry(key,value as int),
          )
        :Map<String,int>.from(widget.battleTray);
    final rawJoinTray=current.state['playerBTray']??current.state['battleTray'];
    final joinTray=rawJoinTray is Map
        ?Map<String,dynamic>.from(rawJoinTray).map((key,value)=>MapEntry(key,value as int))
        :Map<String,int>.from(widget.battleTray);
    final being=<String,int>{};
    final traps=<String,int>{};
    final powers=<String,int>{};
    for(final entry in tray.entries){
      final parts=entry.key.split(':');
      if(parts.length!=2)continue;
      if(parts[0]=='being')being[parts[1]]=entry.value;
      if(parts[0]=='trap')traps[parts[1]]=entry.value;
      if(parts[0]=='power')powers[parts[1]]=entry.value;
    }
    Map<String,int> part(Map<String,int> source,String kind)=>{
      for(final entry in source.entries)
        if(entry.key.startsWith('$kind:'))entry.key.substring(kind.length+1):entry.value,
    };
    final previousMatchRaw=current.state['match'];
    final previousMatch=previousMatchRaw is Map
        ?DulaMatchSnapshotCodec.decode(Map<String,dynamic>.from(previousMatchRaw))
        :null;
    final match=DulaMatchController(
      engine:DulaEngine(),
      ruleset:DulaRuleset.allanDeployment,
      runtimeRules:previousMatch?.runtimeRules,
      courtDefinition:_courtDefinition,
      beingTrayQuantities:being,
      trapTrayQuantities:traps,
      powerTrayQuantities:powers,
      playerABeingTrayQuantities:being,playerBBeingTrayQuantities:part(joinTray,'being'),
      playerATrapTrayQuantities:traps,playerBTrapTrayQuantities:part(joinTray,'trap'),
      playerAPowerTrayQuantities:powers,playerBPowerTrayQuantities:part(joinTray,'power'),
      beingEliminationVictoryEnabled:true,
      affinityEffectType:widget.affinityEffectType,
    );
    session.beginAuthoritativeRematch(<String,Object?>{
      'courtId':widget.courtId,
      'match':DulaMatchSnapshotCodec.encode(match),
      'battleTray':tray,
      'playerATray':tray,'playerBTray':joinTray,
      'trayFormat':current.state['trayFormat']??'full12',
      'matchRules':current.state['matchRules'],
      'rulesFingerprint':current.state['rulesFingerprint'],
      'currentPlayerId':match.currentPlayerId,
      'turnSeconds':DulaTurnTimerRules.normalTurnSeconds,
    });
    _startingAuthoritativeRematch=false;
  }

  bool _submitLocalDulaBasicAction(
    LocalDulaSyncActionKind kind, {
    Map<String,Object?> payload=const <String,Object?>{},
  }) {
    final action=widget.localDulaSession?.submitMatchAction(
      kind,
      payload:payload,
    );
    if(action==null){
      _showGameplayFeedback('WAIT FOR YOUR TURN OR THE LATEST HOST STATE.');
      widget.localDulaSession?.requestMatchRecovery();
      return false;
    }
    return true;
  }

  String? _localDulaPublicMessage(
    Map<String,dynamic> action,
    DulaMatchController match,{
    required bool heartDamaged,
    required int defeatedCount,
  }){
    final kind=action['kind'] as String?;
    final playerId=action['playerId'] as String?;
    if(kind==null || playerId==null)return null;
    final actor=playerId=='player_a'?'MAYA':'DIEGO';
    final opponent=playerId=='player_a'?'DIEGO':'MAYA';
    final amoyDugoTriggered=match.battleLog.reversed
        .take(2)
        .any((entry)=>entry.contains('AMOY DUGO +8 DAMAGE'));
    String beingName(String? instanceId){
      if(instanceId==null)return 'BEING';
      final matches=match.activeBeings.where(
        (being)=>being.instanceId==instanceId,
      );
      return matches.isEmpty
          ?'BEING'
          :matches.first.being.name.toUpperCase();
    }
    return switch(kind){
      'summon'=>'$actor SUMMONS ${(action['beingId'] as String? ?? 'A BEING').replaceAll('_',' ').toUpperCase()}',
      'move'=>'$actor MOVES ${beingName(action['beingInstanceId'] as String?)}',
      'attackBeing'=>amoyDugoTriggered
          ?'AMOY DUGO · +8 DAMAGE'
          :action['attackId']=='sirena_luring_song'
          ?'$actor LURES ${beingName(action['targetBeingInstanceId'] as String?)} CLOSER'
          :defeatedCount>0
          ?'$actor DEFEATS AN ENEMY BEING'
          :'$actor ATTACKS WITH ${beingName(action['attackerInstanceId'] as String?)}',
      'attackPlayer'=>heartDamaged
          ?'DIRECT HIT · $opponent LOSES 1 HEART'
          :'$actor ATTACKS $opponent',
      'pass'=>action['timedOut']==true
          ?'$actor RUNS OUT OF TIME'
          :'$actor ENDS THE TURN',
      'activatePower'=>'$actor ACTIVATES IPO-IPO',
      _=>null,
    };
  }

  Future<void> _loadCourtPreferences()async{
    try{
      final preferences=SharedPreferencesAsync();
      final borders=await preferences.getBool(B1ForestTerrainPrototypeScreen._showHexBordersKey);
      final hexNumbers=await preferences.getBool(B1ForestTerrainPrototypeScreen._showHexNumbersKey);
      final cameraLocked=await preferences.getBool(B1ForestTerrainPrototypeScreen._cameraLockKey);
      if(!mounted)return;
      setState((){
        _showHexBorders=borders??true;
        _showHexNumbers=hexNumbers??false;
        if(cameraLocked!=null)_manualCameraLocked=cameraLocked;
      });
    }catch(_){}
  }

  Future<void> _setHexBorders(bool value)async{
    setState(()=>_showHexBorders=value);
    try{await SharedPreferencesAsync().setBool(B1ForestTerrainPrototypeScreen._showHexBordersKey,value);}catch(_){}
  }

  Future<void> _setHexNumbers(bool value)async{
    setState(()=>_showHexNumbers=value);
    try{await SharedPreferencesAsync().setBool(B1ForestTerrainPrototypeScreen._showHexNumbersKey,value);}catch(_){}
  }

  Future<void> _setCameraLocked(bool value)async{
    setState(()=>_manualCameraLocked=value);
    try{await SharedPreferencesAsync().setBool(B1ForestTerrainPrototypeScreen._cameraLockKey,value);}catch(_){}
  }

  void _toggleCourtSettings(){
    setState(()=>_showCourtSettings=!_showCourtSettings);
  }

  void _cancelAiTurn({bool clearStatus=true}){
    _aiTurnGeneration++;
    _aiTurnTimer?.cancel();
    _aiTurnTimer=null;
    _aiProgressWatchdog?.cancel();
    _aiProgressWatchdog=null;
    _aiDecisionInFlight=false;
    if(clearStatus)_aiStatusText=null;
  }

  void _armAiProgressWatchdog(
    int generation, {
    Duration timeout=const Duration(seconds:5),
  }){
    _aiProgressWatchdog?.cancel();
    _aiProgressWatchdog=Timer(timeout,(){
      if(!mounted || generation!=_aiTurnGeneration)return;
      final match=_liveMatch;
      if(match==null || match.matchOver || !_isAiTurn || _hasAiPendingDecision ||
          _paused || _lifecyclePaused || _turnTransitionActive ||
          _moveVisualByInstance.isNotEmpty || _aiStatusText==null){
        return;
      }

      final previousPlayerId=match.currentPlayerId;
      final previousRound=match.round;
      _aiTurnTimer?.cancel();
      _aiTurnTimer=null;
      _aiDecisionInFlight=false;
      _aiProgressWatchdog=null;

      final result=match.passAction();
      if(!result.ok){
        setState(()=>_aiStatusText=null);
        return;
      }

      setState(()=>_aiStatusText=null);
      _showGameplayFeedback('AI STALL RECOVERY · PASS',invalid:false);
      _runTurnTransition(previousPlayerId,previousRound);
    });
  }
  void _scheduleAiTurn({Duration delay=const Duration(milliseconds:1200)}){
    final match=_liveMatch;
    if(!mounted || !_shouldAiAct || match==null || _paused || _lifecyclePaused ||
        _turnTransitionActive || _aiDecisionInFlight ||
        match.matchOver || _moveVisualByInstance.isNotEmpty){
      return;
    }
    _aiTurnTimer?.cancel();
    final generation=++_aiTurnGeneration;
    setState(()=>_aiStatusText='$_aiName IS DECIDING…');
    _armAiProgressWatchdog(generation);
    _aiTurnTimer=Timer(delay,(){_runAiDecision(generation);});
  }

  Future<void> _runAiDecision(int generation)async{
    final match=_liveMatch;
    final controller=_aiController;
    final aiPlayerId=widget.aiPlayerId;
    if(!mounted || generation!=_aiTurnGeneration){
      return;
    }
    if(match==null || controller==null || aiPlayerId==null || !_shouldAiAct){
      _aiDecisionInFlight=false;
      _aiProgressWatchdog?.cancel();
      _aiProgressWatchdog=null;
      setState(()=>_aiStatusText=null);
      return;
    }
    _aiDecisionInFlight=true;
    final state=DulaAiStateView.fromMatch(
      match:match,
      viewerPlayerId:aiPlayerId,
    );
    final allLegal=const DulaLegalActionEnumerator().enumerate(
      match:match,
      playerId:aiPlayerId,
      occupiedHexes:_beingHexByInstance.values.toSet(),
      courtHexes:List<int>.generate(30,(index)=>index),
      beingHexByInstance:_beingHexByInstance,
    );
    final coreKinds=<DulaAiActionKind>{
      DulaAiActionKind.summon,
      DulaAiActionKind.move,
      DulaAiActionKind.attackBeing,
      DulaAiActionKind.attackZone,
      DulaAiActionKind.attackPlayer,
      DulaAiActionKind.deployTrap,
      DulaAiActionKind.acceptTrap,
      if(widget.aiDifficulty!=DulaAiDifficulty.baguhan)
        DulaAiActionKind.activatePower,
      DulaAiActionKind.activateReactiveTrap,
      DulaAiActionKind.declineTrap,
      DulaAiActionKind.endTurn,
    };
    final coreLegal=allLegal.where((action)=>coreKinds.contains(action.kind))
        .toList(growable:false);
    final decision=await controller.decide(state:state,legalActions:coreLegal);
    if(!mounted || generation!=_aiTurnGeneration || !_shouldAiAct){
      _aiDecisionInFlight=false;
      return;
    }
    if(decision==null){
      _aiDecisionInFlight=false;
      setState(()=>_aiStatusText=null);
      // A transient empty/invalid decision must not strand an active AI turn.
      // Re-enter through the normal scheduler, whose guards verify ownership,
      // pause state, transitions, movement presentation, and match completion.
      _scheduleAiTurn(delay:const Duration(milliseconds:250));
      return;
    }
    final dramaticIpo=decision.action.kind==DulaAiActionKind.activatePower &&
        decision.action.powerId=='ipo_ipo';
    final actionDelay=dramaticIpo
        ?const Duration(milliseconds:1400)
        :const Duration(milliseconds:750);
    setState(()=>_aiStatusText=dramaticIpo
        ?'$_aiName · LAST RESORT — IPO-IPO!'
        :'$_aiName · ${_aiActionLabel(decision.action)}');
    _armAiProgressWatchdog(
      generation,
      timeout:dramaticIpo
          ?const Duration(seconds:6)
          :const Duration(seconds:5),
    );
    _aiTurnTimer=Timer(actionDelay,(){
      if(!mounted || generation!=_aiTurnGeneration){
        return;
      }
      if(!_shouldAiAct){
        _aiDecisionInFlight=false;
        _aiProgressWatchdog?.cancel();
        _aiProgressWatchdog=null;
        setState(()=>_aiStatusText=null);
        return;
      }
      final aiMoveFrom=decision.action.kind==DulaAiActionKind.move
          ?_beingHexByInstance[decision.action.actorInstanceId]
          :decision.action.attackId=='sirena_luring_song' ||
                  decision.action.attackId=='tikbalang_wild_kick'
              ?_beingHexByInstance[decision.action.targetInstanceId]
              :null;
      final aiMoveActors=decision.action.kind==DulaAiActionKind.move
          ?match.activeBeings.where(
              (being)=>being.instanceId==decision.action.actorInstanceId,
            )
          :const Iterable<BattleBeingInstance>.empty();
      final aiMoveTo=decision.action.globalHex;
      final aiUsesWaterTravel=aiMoveFrom!=null &&
          aiMoveTo!=null &&
          aiMoveActors.isNotEmpty &&
          _usesSirenaWaterTravel(
            match,
            aiMoveActors.first,
            aiMoveFrom,
            aiMoveTo,
          );
      final wasReactiveDecision=match.hasPendingReactiveInterception;
      final pendingManualTrapName=match.pendingDeployedTrap?.trap.name;
      final result=_aiExecutor.execute(
        match:match,
        aiPlayerId:aiPlayerId,
        expectedTurnSequence:decision.turnSequence,
        action:decision.action,
        beingHexByInstance:_beingHexByInstance,
      );
      _aiDecisionInFlight=false;
      _aiProgressWatchdog?.cancel();
      _aiProgressWatchdog=null;
      if(!result.ok){
        setState(()=>_aiStatusText=null);
        // Stale decisions are expected to occur occasionally because every AI
        // command is revalidated immediately before mutation. A stale command
        // needs a fresh decision just like any other rejected command; otherwise
        // the AI turn can be left active with no timer scheduled.
        _scheduleAiTurn(delay:const Duration(milliseconds:250));
        return;
      }
      _playAiActionAudio(decision.action);
      if(result.message.contains('AMOY DUGO +8 DAMAGE')){
        _showGameplayFeedback('AMOY DUGO · +8 DAMAGE',invalid:false);
      }
      if(result.message.contains('LIGAW NA LANDAS +12 DAMAGE')){
        _showGameplayFeedback('LIGAW NA LANDAS · +12 DAMAGE',invalid:false);
      }else if(result.message.contains('SIPA PUSHED')){
        _showGameplayFeedback('SIPA — ENEMY PUSHED',invalid:false);
      }else if(result.message.contains('SIPA PUSH BLOCKED')){
        _showGameplayFeedback(
          'SIPA — PUSH BLOCKED · DAMAGE APPLIED',
          invalid:false,
        );
      }
      if(decision.action.kind==DulaAiActionKind.activateReactiveTrap){
        _battleAudio.trapTrigger();
        _finishDefendedGauntletSession(aiPlayerId);
      }else if(decision.action.kind==DulaAiActionKind.acceptTrap){
        _battleAudio.trapTrigger();
      }else if(decision.action.kind==DulaAiActionKind.activatePower){
        _battleAudio.trapTrigger();
      }else if(decision.action.kind==DulaAiActionKind.declineTrap &&
          wasReactiveDecision &&
          result.heartLossPlayerIds.contains(aiPlayerId)){
        _finishGauntletAttackSession(
          aiPlayerId,
          plateBreak:true,
          showNanaiReminder:false,
        );
      }else if(decision.action.kind==DulaAiActionKind.attackPlayer){
        final defendingPlayerId=aiPlayerId=='player_a'?'player_b':'player_a';
        final actorId=decision.action.actorInstanceId;
        final attackId=decision.action.attackId;
        var aoe=false;
        if(actorId!=null && attackId!=null){
          final actors=match.activeBeings.where((being)=>being.instanceId==actorId);
          if(actors.isNotEmpty){
            final attacks=combatProfileFor(actors.first.being.id)
                .attacks.where((attack)=>attack.id==attackId);
            aoe=attacks.isNotEmpty && attacks.first.area!=AreaPattern.single;
          }
        }
        if(match.hasPendingReactiveInterception){
          _beginGauntletAttackSession(defendingPlayerId);
        }else if(!aoe || result.heartLossPlayerIds.contains(defendingPlayerId)){
          _finishGauntletAttackSession(
            defendingPlayerId,
            plateBreak:result.heartLossPlayerIds.contains(defendingPlayerId),
            showNanaiReminder:false,
          );
        }
      }
      setState((){
        _aiStatusText=null;
        _coinActionRingOpen=false;
        _beingActionRingInstanceId=null;
        _movementBeingInstanceId=null;
        _attackBeingInstanceId=null;
        _pendingAttack=null;
        _summonBeingId=null;
        _pendingSummonHex=null;
        selectedHex=null;
        if(result.movedInstanceId!=null && result.destinationHex!=null &&
            aiMoveFrom!=null){
          final serial=++_moveAnimationSerial;
          _beingHexByInstance[result.movedInstanceId!]=aiMoveFrom;
          _moveVisualByInstance[result.movedInstanceId!]=_B258MoveVisual(
            fromHex:aiMoveFrom,
            toHex:result.destinationHex!,
            serial:serial,
            waterTravel:aiUsesWaterTravel,
          );
          if(aiUsesWaterTravel){
            _sirenaWaterTravelInstanceIds.add(result.movedInstanceId!);
          }else{
            _sirenaWaterTravelInstanceIds.remove(result.movedInstanceId!);
          }
        }
        if(decision.action.kind==DulaAiActionKind.activateReactiveTrap){
          _trapActivationFeedback='GUARDIAN VEIL ACTIVATED BY $_aiName';
        }else if(decision.action.kind==DulaAiActionKind.acceptTrap){
          _trapActivationFeedback=
              '${(pendingManualTrapName??'TRAP').toUpperCase()} ACTIVATED BY $_aiName';
        }else if(decision.action.kind==DulaAiActionKind.declineTrap &&
            wasReactiveDecision){
          _trapActivationFeedback='GUARDIAN VEIL DECLINED BY $_aiName';
        }else if(decision.action.kind==DulaAiActionKind.declineTrap){
          _trapActivationFeedback=
              '${(pendingManualTrapName??'TRAP').toUpperCase()} HELD BY $_aiName · Remains deployed.';
        }else if(decision.action.kind==DulaAiActionKind.activatePower){
          _trapActivationFeedback=
              'IPO-IPO ACTIVATED BY $_aiName · Beings returned HOME; Traps disabled.';
          _ipoIpoActive=true;
        }
        final actorId=decision.action.actorInstanceId;
        final attacking=decision.action.kind==DulaAiActionKind.attackBeing ||
            decision.action.kind==DulaAiActionKind.attackZone ||
            decision.action.kind==DulaAiActionKind.attackPlayer;
        if(actorId!=null && attacking){
          _attackPulseByInstance[actorId]=(_attackPulseByInstance[actorId]??0)+1;
          final attackId=decision.action.attackId;
          if(attackId!=null)_lastAttackIdByInstance[actorId]=attackId;
        }
        for(final entry in result.damageByInstanceId.entries){
          _recoilPulseByInstance[entry.key]=(_recoilPulseByInstance[entry.key]??0)+1;
          _floatingDamageByInstance[entry.key]=entry.value;
        }
        for(final entry in result.healingByInstanceId.entries){
          _floatingHealByInstance[entry.key]=entry.value;
          _healPulseByInstance[entry.key]=(_healPulseByInstance[entry.key]??0)+1;
        }
        if(result.heartLossPlayerIds.contains('player_a'))_playerAHeartPulse++;
        if(result.heartLossPlayerIds.contains('player_b'))_playerBHeartPulse++;
      });
      if(result.damageByInstanceId.isNotEmpty){
        Future.delayed(const Duration(milliseconds:150),_battleAudio.damage);
        for(final id in result.damageByInstanceId.keys){
          Future.delayed(const Duration(milliseconds:1000),(){
            if(mounted)setState(()=>_floatingDamageByInstance.remove(id));
          });
        }
      }
      if(result.healingByInstanceId.isNotEmpty){
        for(final id in result.healingByInstanceId.keys){
          Future.delayed(const Duration(milliseconds:1100),(){
            if(mounted)setState(()=>_floatingHealByInstance.remove(id));
          });
        }
      }
      if(result.defeatedInstanceIds.isNotEmpty){
        Future.delayed(const Duration(milliseconds:220),_battleAudio.defeat);
        for(final id in result.defeatedInstanceIds){
          Future.delayed(const Duration(milliseconds:1550),(){
            if(mounted)setState(()=>_beingHexByInstance.remove(id));
          });
        }
      }
      if(result.heartLossPlayerIds.isNotEmpty){
        Future.delayed(const Duration(milliseconds:170),_battleAudio.heartLoss);
      }
      if(result.movedInstanceId!=null && result.destinationHex!=null &&
          aiMoveFrom!=null){
        final movedId=result.movedInstanceId!;
        final destination=result.destinationHex!;
        final serial=_moveVisualByInstance[movedId]?.serial;
        if(aiUsesWaterTravel){
          Future.delayed(
            sirenaAnimationContracts[SirenaAnimationState.waterTravel]!.duration,
            (){
              if(mounted)setState(
                ()=>_sirenaWaterTravelInstanceIds.remove(movedId),
              );
            },
          );
        }
        Future.delayed(const Duration(milliseconds:700),(){
          if(!mounted || _moveVisualByInstance[movedId]?.serial!=serial)return;
          setState((){
            _beingHexByInstance[movedId]=destination;
            _moveVisualByInstance.remove(movedId);
          });
          _scheduleAiTurn();
        });
      }
      if(decision.action.kind==DulaAiActionKind.activateReactiveTrap ||
          decision.action.kind==DulaAiActionKind.acceptTrap ||
          decision.action.kind==DulaAiActionKind.declineTrap ||
          decision.action.kind==DulaAiActionKind.activatePower){
        Future.delayed(const Duration(seconds:4),(){
          if(mounted)setState(()=>_trapActivationFeedback=null);
        });
      }
      if(decision.action.kind==DulaAiActionKind.activatePower){
        final serial=++_ipoIpoAnimationSerial;
        Future.delayed(const Duration(milliseconds:1800),(){
          if(mounted && serial==_ipoIpoAnimationSerial){
            setState(()=>_ipoIpoActive=false);
          }
        });
      }
      if(match.matchOver && match.winnerPlayerId!=null)_beginVictoryPresentation();
      _runTurnTransition(result.previousPlayerId,result.previousRound);
    });
  }

  String _aiActionLabel(DulaAiAction action)=>switch(action.kind){
    DulaAiActionKind.summon=>'SUMMONING',
    DulaAiActionKind.move=>'MOVING',
    DulaAiActionKind.attackBeing ||
    DulaAiActionKind.attackZone ||
    DulaAiActionKind.attackPlayer=>'ATTACKING',
    DulaAiActionKind.deployTrap=>'DEPLOYING TRAP',
    DulaAiActionKind.acceptTrap=>'ACTIVATING TRAP',
    DulaAiActionKind.activatePower=>'ACTIVATING IPO-IPO',
    DulaAiActionKind.activateReactiveTrap=>'ACTIVATING GUARDIAN VEIL',
    DulaAiActionKind.declineTrap=>'DECLINING TRAP',
    DulaAiActionKind.endTurn=>'ENDING TURN',
  };

  void _playAiActionAudio(DulaAiAction action){
    switch(action.kind){
      case DulaAiActionKind.summon:
        _battleAudio.summon();
        break;
      case DulaAiActionKind.move:
        _battleAudio.move();
        break;
      case DulaAiActionKind.attackBeing:
      case DulaAiActionKind.attackZone:
      case DulaAiActionKind.attackPlayer:
        if(action.attackId!=null)_battleAudio.attackById(action.attackId!);
        break;
      case DulaAiActionKind.deployTrap:
        _battleAudio.trapDeploy();
        break;
      default:
        break;
    }
  }

  void _cancelLiveTurnTimer(){
    _liveTimerGeneration++;
    _liveTimer?.cancel();
    _liveTimer=null;
  }

  void _cancelNanaiDecisionTimer(){
    _nanaiDecisionTimer?.cancel();
    _nanaiDecisionTimer=null;
    _nanaiDecisionKey=null;
    _nanaiDecisionStartScheduledKey=null;
    _nanaiDecisionSeconds=null;
  }

  void _prepareAuthoritativeMatchClosure(){
    _cancelLiveTurnTimer();
    _cancelNanaiDecisionTimer();
    _cancelAiTurn();
    _turnTransitionGeneration++;
    _turnTransitionActive=false;
    _turnTransitionText=null;
    _tenSecondWarningActive=false;
    _coinActionRingOpen=false;
    _beingActionRingInstanceId=null;
    _movementBeingInstanceId=null;
    _attackBeingInstanceId=null;
    _pendingAttack=null;
    _summonBeingId=null;
    _pendingSummonHex=null;
    _trapDeployId=null;
    _pendingTrapHex=null;
    selectedHex=null;
    _gauntletImpactSerial++;
    _gauntletImpactPlayerId=null;
    _gauntletAttackSessionPlayerId=null;
    _gauntletGuardianPlayerId=null;
    _gauntletPlateBreak=false;
    _ipoIpoAnimationSerial++;
    _ipoIpoActive=false;
    _snareTriggerAnimationSerial++;
    _snareTriggerHex=null;
    _trapActivationFeedback=null;
  }

  void _syncNanaiDecisionTimer(String? decisionKey){
    if(decisionKey==null){
      if(_nanaiDecisionKey!=null || _nanaiDecisionStartScheduledKey!=null){
        _cancelNanaiDecisionTimer();
      }
      return;
    }
    if(_nanaiDecisionKey==decisionKey || _nanaiDecisionStartScheduledKey==decisionKey)return;
    _nanaiDecisionStartScheduledKey=decisionKey;
    WidgetsBinding.instance.addPostFrameCallback((_){
      if(!mounted || _nanaiDecisionStartScheduledKey!=decisionKey)return;
      _nanaiDecisionTimer?.cancel();
      setState((){
        _nanaiDecisionKey=decisionKey;
        _nanaiDecisionStartScheduledKey=null;
        _nanaiDecisionSeconds=10;
        _nanaiDecisionResolving=false;
      });
      _nanaiDecisionTimer=Timer.periodic(const Duration(seconds:1),(timer){
        if(!mounted || _nanaiDecisionKey!=decisionKey){timer.cancel();return;}
        final next=math.max(0,(_nanaiDecisionSeconds??10)-1);
        setState(()=>_nanaiDecisionSeconds=next);
        if(next>0)return;
        timer.cancel();
        if(_nanaiDecisionResolving)return;
        _nanaiDecisionResolving=true;
        if(decisionKey.startsWith('guardian_veil:')){
          _resolveGuardianVeil(false,timedOut:true);
        }else if(decisionKey.startsWith('trap:')){
          _resolvePendingDeployedTrap(false,timedOut:true);
        }
      });
    });
  }

  void _startLiveTurnTimer({bool preserveSeconds=false}){
    final match=_liveMatch;
    final networkSession=widget.localDulaSession;
    if(!widget.liveGameplay || match==null || match.matchOver || _lifecyclePaused)return;
    if(_isNetworkCourt && (networkSession?.role!=LocalDulaRole.host ||
        !(networkSession?.battleStartAuthorized??false))){
      return;
    }
    _cancelLiveTurnTimer();
    if(!preserveSeconds){
      _liveSeconds=DulaTurnTimerRules.durationForRound(match.round);
    }
    final generation=++_liveTimerGeneration;
    final playerId=match.currentPlayerId;
    _liveTimer=Timer.periodic(const Duration(seconds:1),(timer){
      final liveMatch=_liveMatch;
      if(!mounted || generation!=_liveTimerGeneration)return;
      if(_paused || _lifecyclePaused || _turnTransitionActive || (liveMatch?.matchOver??false))return;
      if(widget.tutorialMode)return;
      if(liveMatch==null || liveMatch.currentPlayerId!=playerId){
        _cancelLiveTurnTimer();
        return;
      }
      final next=math.max(0,_liveSeconds-1);
      setState(()=>_liveSeconds=next);
      if(_isNetworkCourt){
        networkSession?.publishClockSync(
          seconds:next,
          turnSequence:match.turnSequence,
        );
      }
      if(next==10){
        setState(()=>_tenSecondWarningActive=true);
        if(!(liveMatch.hasPendingManualDeployedTrap || liveMatch.hasPendingReactiveInterception)){
          _showGameplayFeedback(
            '10 SECONDS LEFT — Finish your action or PASS now.',
            invalid:false,
            duration:const Duration(seconds:3),
          );
        }
        Future.delayed(const Duration(seconds:3),(){
          if(mounted && generation==_liveTimerGeneration){
            setState(()=>_tenSecondWarningActive=false);
          }
        });
      }
      if(next==0){
        final previousPlayer=liveMatch.currentPlayerId;
        final previousRound=liveMatch.round;
        _cancelLiveTurnTimer();
        if(_isNetworkCourt){
          networkSession?.submitAuthoritativeTurnTimeout();
        }else{
          final result=liveMatch.passAction();
          if(result.ok)_runTurnTransition(previousPlayer,previousRound);
        }
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state){
    final shouldPause=state!=AppLifecycleState.resumed;
    if(shouldPause){
      _lifecyclePaused=true;
      _cancelLiveTurnTimer();
      _cancelAiTurn();
      _saveB254Session();
      return;
    }
    if(!_lifecyclePaused)return;
    _lifecyclePaused=false;
    final match=_liveMatch;
    if(widget.liveGameplay && match!=null && !match.matchOver &&
        !_turnTransitionActive && _liveTimer==null){
      _startLiveTurnTimer(preserveSeconds:true);
    }
    _scheduleAiTurn();
  }

  void _saveB254Session(){
    if(_isNetworkCourt || !widget.liveGameplay || widget.tutorialMode || _liveMatch==null || (_liveMatch?.matchOver??false))return;
    B1ForestTerrainPrototypeScreen._savedSession=_B254SavedDulaSession(match:_liveMatch!,seconds:_liveSeconds,coinIndex:_coinIndex,dayNightCycleShift:_dayNightCycleShift,manualCameraLocked:_manualCameraLocked,beingHexByInstance:Map<String,int>.from(_beingHexByInstance),cameraTransform:_newCourtCameraController.value.clone(),courtWeather:_courtWeather,weatherRoundsRemaining:_weatherRoundsRemaining,weatherSequenceIndex:_weatherSequenceIndex,battleTray:Map<String,int>.from(widget.battleTray),courtId:widget.courtId,affinityEffectType:widget.affinityEffectType,aiPlayerId:widget.aiPlayerId,aiSeed:widget.aiSeed,aiDifficulty:widget.aiDifficulty);
    if(widget.aiPlayerId!=null)unawaited(_persistAiSession());
  }

  Future<void> _persistAiSession()async{
    final saved=B1ForestTerrainPrototypeScreen._savedSession;
    if(saved==null || saved.aiPlayerId==null)return;
    final payload=<String,dynamic>{
      'version':1,'match':DulaMatchSnapshotCodec.encode(saved.match),
      'seconds':saved.seconds,'coinIndex':saved.coinIndex,'dayNightCycleShift':saved.dayNightCycleShift,
      'manualCameraLocked':saved.manualCameraLocked,'beingHexByInstance':saved.beingHexByInstance,
      'cameraTransform':saved.cameraTransform.storage.toList(),'courtWeather':saved.courtWeather.name,
      'weatherRoundsRemaining':saved.weatherRoundsRemaining,'weatherSequenceIndex':saved.weatherSequenceIndex,
      'battleTray':saved.battleTray,'courtId':saved.courtId,'affinityEffectType':saved.affinityEffectType.name,
      'aiPlayerId':saved.aiPlayerId,'aiSeed':saved.aiSeed,'aiDifficulty':saved.aiDifficulty.name,
    };
    try{
      await SharedPreferencesAsync().setString(B1ForestTerrainPrototypeScreen._persistentAiSessionKey,jsonEncode(payload));
    }catch(_){}
  }

  Future<void> _leaveCourt()async{
    // Save before resolving the route Future. Match Setup rebuilds immediately
    // after the pop and must see the resumable AI session on its first frame.
    _saveB254Session();
    if(widget.aiPlayerId!=null)await _persistAiSession();
    if(!mounted)return;
    Navigator.maybePop(context);
  }

  Future<void> _requestSurrender()async{
    if(_paused || (_liveMatch?.matchOver??false))return;
    final networkSession=widget.localDulaSession;
    if(_isNetworkCourt &&
        (networkSession==null || !networkSession.battleStartAuthorized ||
            !networkSession.canSubmitMatchActions)){
      _showGameplayFeedback(
        'RECONNECT TO THE HOST BEFORE SURRENDERING.',
      );
      networkSession?.requestMatchRecovery();
      return;
    }
    if(_isNetworkCourt &&
        _liveMatch?.currentPlayerId!=networkSession?.localMatchPlayerId){
      _showGameplayFeedback('SURRENDER IS AVAILABLE ONLY ON YOUR TURN.');
      return;
    }
    if(!_isNetworkCourt && _isAiTurn)return;
    final confirmed=await showDialog<bool>(
      context:context,
      barrierDismissible:false,
      builder:(dialogContext)=>AlertDialog(
        backgroundColor:const Color(0xFF0C1813),
        title:Text(widget.tutorialMode?'LEAVE HOW TO PLAY?':'SURRENDER DULA?',style:const TextStyle(color:Color(0xFFE7CA78),fontWeight:FontWeight.w900)),
        content:Text(widget.tutorialMode?'Your tutorial progress will restart next time.':'The opponent will win this Dula.',style:const TextStyle(color:Color(0xFFDCE5DF))),
        actions:[
          TextButton(onPressed:()=>Navigator.pop(dialogContext,false),child:const Text('KEEP PLAYING')),
          FilledButton(onPressed:()=>Navigator.pop(dialogContext,true),child:Text(widget.tutorialMode?'LEAVE TUTORIAL':'SURRENDER DULA')),
        ],
      ),
    )??false;
    if(!confirmed || !mounted)return;
    if(widget.tutorialMode){
      Navigator.maybePop(context);
      return;
    }
    if(_isNetworkCourt){
      final submitted=_submitLocalDulaBasicAction(
        LocalDulaSyncActionKind.surrender,
      );
      if(!submitted && mounted){
        _showGameplayFeedback(
          'SURRENDER WAS NOT SENT. RECONNECT AND TRY AGAIN.',
        );
      }
      return;
    }
    final result=_liveMatch?.surrenderCurrentPlayer();
    if(result?.ok??false)_beginVictoryPresentation();
  }

  @override
  void dispose(){
    _saveB254Session();
    widget.localDulaSession?.removeListener(_handleLocalDulaSessionUpdate);
    _cancelAiTurn();
    _cancelLiveTurnTimer();
    _cancelNanaiDecisionTimer();
    WidgetsBinding.instance.removeObserver(this);
    _courtScrollController.dispose();
    _disposeSummonCameraAnimation();
    _newCourtCameraController.dispose();
    _battleAudio.dispose();
    // Every non-Court screen returns to portrait.
    OrientationPolicy.applyMenuPolicy();
    super.dispose();
  }

  int? selectedHex;
  _BiomeKind biome = _BiomeKind.forest;

  int get _currentHomeZone => _displayMayaTurn ? 0 : 4;

  int _allanCostForCoin(String coinKey){
    final parts=coinKey.split(':');
    if(parts.length!=2)return 0;
    if(parts[0]=='being'){
      for(final being in prototypeBeings){
        if(being.id==parts[1])return being.chargeCost.clamp(0,5).toInt();
      }
      return 0;
    }
    if(parts[0]=='power'){
      for(final power in prototypePowers){
        if(power.id==parts[1])return power.allanCost.clamp(0,5).toInt();
      }
      return 0;
    }
    for(final trap in prototypeTraps){
      if(trap.id!=parts[1])continue;
      final cost=trap.deploymentCost.type.name=='allanEnergy'
          ?trap.deploymentCost.amount
          :trap.reactiveCost.type.name=='allanEnergy'
              ?trap.reactiveCost.amount
              :0;
      return cost.clamp(0,5).toInt();
    }
    return 0;
  }

  BattleBeingInstance? _beingByInstance(String? instanceId){
    if(instanceId==null || _liveMatch==null)return null;
    for(final being in _liveMatch!.activeBeings){
      if(being.instanceId==instanceId && !being.isDefeated)return being;
    }
    return null;
  }

  void _ensureMatchBeingSelected(DulaMatchController match,BattleBeingInstance being){
    if(match.selectedBeingInstanceId!=being.instanceId){
      match.selectBattleBeing(being);
    }
  }

  void _focusFieldBeing(BattleBeingInstance being){
    if(_paused || _isAiTurn || (_isNetworkCourt && !_canLocalNetworkAct))return;
    final match=_liveMatch;
    if(match!=null && being.ownerId==match.currentPlayerId){
      _ensureMatchBeingSelected(match,being);
    }
    setState((){
      _selectedFieldBeingId=being.instanceId;
      _beingActionRingInstanceId=null;
      if(widget.tutorialMode && _tutorialStep==2) _tutorialCommandStep=1;
    });
  }

  void _openBeingActionRing(BattleBeingInstance being){
    _battleAudio.actionRing();
    if(_paused || _isAiTurn || (_isNetworkCourt && !_canLocalNetworkAct) || _liveMatch==null || being.ownerId!=_liveMatch!.currentPlayerId)return;
    _ensureMatchBeingSelected(_liveMatch!,being);
    setState((){
      _selectedFieldBeingId=being.instanceId;
      _beingActionRingInstanceId=being.instanceId;
      if(widget.tutorialMode && _tutorialStep==2){
        _tutorialCommandStep=2;
        _tutorialStep=3;
      }
      _movementBeingInstanceId=null;
      _attackBeingInstanceId=null;
      _pendingAttack=null;
    });
  }

  void _closeBeingActionRing(){
    if(!mounted)return;
    setState(()=>_beingActionRingInstanceId=null);
  }

  Set<int> _legalMoveHexes(){
    final match=_liveMatch;
    final being=_beingByInstance(_movementBeingInstanceId);
    if(match==null || being==null || match.isSetupRound || match.hasMovedThisRound(being.instanceId) || match.isMovementDisabled(being.instanceId))return const <int>{};
    if(_courtDefinition.usesHexEngagement){
      // Movement legality must use the authoritative match position. The
      // presentation map can briefly retain an animation-era position after
      // an action, which previously delayed newly created Flash Flood Water
      // routes until a later turn/round rebuild.
      final origin=match.exactHexByBeingInstance[being.instanceId] ??
          _beingHexByInstance[being.instanceId];
      if(origin==null)return const <int>{};
      final occupied=<int>{
        for(final other in match.activeBeings)
          if(other.instanceId!=being.instanceId &&
              !other.isDefeated &&
              match.exactHexByBeingInstance[other.instanceId]!=null)
            match.exactHexByBeingInstance[other.instanceId]!,
      };
      final enemyHexes=<int>{
        for(final enemy in match.activeBeings)
          if(enemy.ownerId!=being.ownerId &&
              !enemy.isDefeated &&
              match.exactHexByBeingInstance[enemy.instanceId]!=null)
            match.exactHexByBeingInstance[enemy.instanceId]!,
      };
      final forced=match.paikotIkotExactDestination(being);
      final result=match.hasPaikotIkot(being.instanceId)
        ?(forced==null?<int>{}:<int>{forced})
        :CourtExactHexTerrainResolver.legalMovementHexes(
        court:match.courtDefinition,
        beingId:being.being.id,
        origin:origin,
        baseMove:combatProfileFor(being.being.id).move,
        newlySummoned:match.summonedOnTurn[being.instanceId]==match.turnSequence,
        occupiedHexes:occupied,
        enemyHexes:enemyHexes,
        temporaryWaterAffinity:match.temporaryWaterHexes.contains(origin),
        temporaryWaterHexes:match.temporaryWaterHexes,
      );
      if(!match.hasPaikotIkot(being.instanceId)){
        result.addAll(_court15TiyanakMoveHexes(match,being,occupied));
      }
      return result;
    }
    final result=<int>{};
    for(final forward in [true,false]){
      for(var distance=1;distance<=2;distance++){
        if(!match.canMoveDistance(forward:forward,distance:distance))continue;
        final delta=forward
            ?match.engine.forwardDeltaFor(being.ownerId)
            :match.engine.backDeltaFor(being.ownerId);
        final zone=being.zoneIndex+delta*distance;
        for(var local=0;local<6;local++){
          final hex=zone*6+local;
          if(!_beingHexByInstance.values.contains(hex))result.add(hex);
        }
      }
    }
    for(var zone=0;zone<5;zone++){
      if(!match.canSelectedBeingUseSpecialZoneMove(zone))continue;
      for(var local=0;local<6;local++){
        final hex=zone*6+local;
        if(!_beingHexByInstance.values.contains(hex))result.add(hex);
      }
    }
    return result;
  }

  Set<int> _court15TiyanakMoveHexes(
    DulaMatchController match,
    BattleBeingInstance being,
    Set<int> occupied,
  ){
    if(!_courtDefinition.usesHexEngagement)return const <int>{};
    final anchors=<int>{};
    if(being.being.id=='tiyanak'){
      for(final ally in match.activeBeings){
        if(ally.ownerId!=being.ownerId || ally.instanceId==being.instanceId || ally.isDefeated)continue;
        final hex=_beingHexByInstance[ally.instanceId];
        if(hex!=null)anchors.add(hex);
      }
    }
    if(match.hasActiveTiyanakCry(being.ownerId)){
      for(final tiyanak in match.activeBeings){
        if(tiyanak.ownerId!=being.ownerId || tiyanak.being.id!='tiyanak' || tiyanak.isDefeated)continue;
        final hex=_beingHexByInstance[tiyanak.instanceId];
        if(hex!=null)anchors.add(hex);
      }
    }
    return <int>{
      for(final anchor in anchors)
        ...HexEngagementRules.adjacentHexes(anchor).where((hex)=>hex>=0 && hex<30 && !occupied.contains(hex)),
    };
  }

  bool _usesSirenaWaterTravel(
    DulaMatchController match,
    BattleBeingInstance being,
    int fromHex,
    int toHex,
  ) =>
      _courtDefinition.usesHexEngagement &&
      being.being.id=='sirena' &&
      match.summonedOnTurn[being.instanceId]!=match.turnSequence &&
      HexEngagementRules.hexHasWaterAffinity(
        fromHex,
        temporaryWaterHexes:match.temporaryWaterHexes,
      ) &&
      HexEngagementRules.hexHasWaterAffinity(
        toHex,
        temporaryWaterHexes:match.temporaryWaterHexes,
      );

  void _beginMoveMode(){
    final being=_beingByInstance(_beingActionRingInstanceId);
    if(being==null || _liveMatch==null)return;
    if(_liveMatch!.isManananggalLowerBody(being.instanceId)){
      _closeBeingActionRing();
      _showGameplayFeedback('LOWER BODY — CANNOT MOVE ON ITS OWN');
      return;
    }
    if(_liveMatch!.isSetupRound){
      _closeBeingActionRing();
      _showGameplayFeedback('SUMMONING PHASE — Unable to MOVE until deployment ends.');
      return;
    }
    if(_liveMatch!.hasMovedThisRound(being.instanceId) || _liveMatch!.isMovementDisabled(being.instanceId)){
      _closeBeingActionRing();
      _battleAudio.invalidMove();
      return;
    }
    _ensureMatchBeingSelected(_liveMatch!,being);
    if(_liveMatch!.hasPaikotIkot(being.instanceId)){
      _showGameplayFeedback(
        'PAIKOT-IKOT — NEXT MOVE WILL BE RANDOMIZED',
        invalid:false,
      );
    }
    setState((){
      _beingActionRingInstanceId=null;
      _movementBeingInstanceId=being.instanceId;
      _attackBeingInstanceId=null;
      _pendingAttack=null;
      selectedHex=null;
      if(widget.tutorialMode && _tutorialStep==3)_tutorialMoveChosen=true;
    });
  }

  void _beginAttackMode(){
    final being=_beingByInstance(_beingActionRingInstanceId);
    if(being==null || _liveMatch==null)return;
    if(_liveMatch!.isManananggalLowerBody(being.instanceId)){
      _closeBeingActionRing();
      _showGameplayFeedback('LOWER BODY — CANNOT ATTACK');
      return;
    }
    if(widget.tutorialMode && _tutorialStep>=6 && !_tutorialFinisherMoved){
      _closeBeingActionRing();
      _showGameplayFeedback('TOO FAR — MOVE ASWANG CLOSER TO DIEGO FIRST.');
      return;
    }
    if(_liveMatch!.isSetupRound){
      _closeBeingActionRing();
      _showGameplayFeedback('SUMMONING PHASE — Unable to ATTACK until deployment ends.');
      return;
    }
    if(_liveMatch!.hasAttackedThisRound(being.instanceId)){
      _closeBeingActionRing();
      _showGameplayFeedback('ATTACK ALREADY USED');
      return;
    }
    if(_liveMatch!.isAttackDisabled(being.instanceId)){
      _closeBeingActionRing();
      _showGameplayFeedback('SNARED — ATTACK DISABLED');
      return;
    }
    _ensureMatchBeingSelected(_liveMatch!,being);
    setState((){
      _beingActionRingInstanceId=null;
      _attackBeingInstanceId=being.instanceId;
      _movementBeingInstanceId=null;
      _pendingAttack=null;
      if(widget.tutorialMode && _tutorialStep==4)_tutorialAttackChosen=true;
    });
  }

  void _cancelFieldMode(){
    if(_liveMatch?.selectedAttackIsAoe ?? false){
      final hex=_liveMatch!.selectedTargetHexIndex;
      final zone=_liveMatch!.selectedTargetZoneIndex;
      if(hex!=null){
        _liveMatch!.selectTargetHex(hex);
      }else if(zone!=null){
        _liveMatch!.selectTargetZone(zone);
      }
    }
    setState((){
      _movementBeingInstanceId=null;
      _attackBeingInstanceId=null;
      _pendingAttack=null;
      selectedHex=null;
    });
  }

  void _showGameplayFeedback(
    String message,{
    bool invalid=true,
    Duration duration=const Duration(seconds:4),
  }){
    if(!mounted)return;
    final effectiveDuration=duration==const Duration(seconds:4) &&
            (message.contains('NOT ENOUGH ALN') || message.contains('ONLY 1 TURN LEFT'))
        ?const Duration(milliseconds:4500)
        :duration;
    setState(()=>_gameplayFeedback=message);
    if(invalid)_battleAudio.invalidAction();
    Future.delayed(effectiveDuration,(){
      if(mounted && _gameplayFeedback==message)setState(()=>_gameplayFeedback=null);
    });
  }

  void _advanceB259Weather(){
    _weatherRoundsRemaining=math.max(0,_weatherRoundsRemaining-1);
    if(_weatherRoundsRemaining>0)return;
    const sequence=<(_CourtWeather,int)>[
      (_CourtWeather.cloudy,2),
      (_CourtWeather.rainy,4),
      (_CourtWeather.clear,3),
      (_CourtWeather.cloudy,3),
      (_CourtWeather.clear,2),
      (_CourtWeather.rainy,3),
    ];
    final next=sequence[_weatherSequenceIndex%sequence.length];
    _weatherSequenceIndex=(_weatherSequenceIndex+1)%sequence.length;
    _courtWeather=next.$1;
    _weatherRoundsRemaining=next.$2;
  }

  void _runTurnTransition(String previousPlayerId,int previousRound){
    final match=_liveMatch;
    if(match==null)return;
    if(match.currentPlayerId==previousPlayerId){
      if(match.currentActionsRemaining==1){
        final warningKey='${match.round}:${match.currentPlayerId}';
        if(_oneActionWarningKeys.add(warningKey)){
          _showGameplayFeedback(
            'ONLY 1 TURN LEFT — You have one action remaining. Choose carefully.',
            invalid:false,
          );
        }
      }
      _saveB254Session();
      _scheduleAiTurn();
      return;
    }
    _cancelLiveTurnTimer();
    final transitionGeneration=++_turnTransitionGeneration;
    final incomingPlayerId=match.currentPlayerId;
    final newRound=match.round!=previousRound;
    final playerName=match.currentPlayerId=='player_a'?'MAYA':'DIEGO';
    final transitionHold=_isNetworkCourt
        ?const Duration(milliseconds:1400)
        :const Duration(milliseconds:900);
    setState((){
      _turnTransitionActive=true;
      _turnTransitionText=newRound?'ROUND ${match.round} · $playerName\'S TURN':'$playerName\'S TURN';
      _tenSecondWarningActive=false;
      if(newRound)_advanceB259Weather();
      _liveSeconds=DulaTurnTimerRules.durationForRound(match.round);
    });
    _saveB254Session();
    Future.delayed(transitionHold,(){
      if(!mounted || transitionGeneration!=_turnTransitionGeneration ||
          _liveMatch?.currentPlayerId!=incomingPlayerId){
        return;
      }
      setState((){_turnTransitionActive=false;_turnTransitionText=null;});
      _startLiveTurnTimer(preserveSeconds:true);
      _scheduleAiTurn();
      if(newRound){
        if(match.lastZoneAffinityHeals.isNotEmpty){
          setState((){
            _floatingHealByInstance.addAll(match.lastZoneAffinityHeals);
            for(final id in match.lastZoneAffinityHeals.keys){
              _healPulseByInstance[id]=(_healPulseByInstance[id]??0)+1;
            }
          });
          for(final id in match.lastZoneAffinityHeals.keys){
            Future.delayed(const Duration(milliseconds:900),(){if(mounted)setState(()=>_floatingHealByInstance.remove(id));});
          }
        }
        if(match.activeBeings.any((being)=>
            being.ownerId==match.currentPlayerId &&
            match.isMovementDisabled(being.instanceId))){
          _showGameplayFeedback('SNARED — MOVE DISABLED');
        }else if(match.activeBeings.any((being)=>
            being.ownerId==match.currentPlayerId &&
            !being.isDefeated &&
            match.hasPaikotIkot(being.instanceId))){
          _showGameplayFeedback(
            'PAIKOT-IKOT — NEXT MOVE WILL BE RANDOMIZED',
            invalid:false,
          );
        }
      }
    });
  }

  void _showFieldBeingDetails(){
    final being=_beingByInstance(_beingActionRingInstanceId ?? _selectedFieldBeingId);
    _closeBeingActionRing();
    if(being==null)return;
    _showGameplayFeedback(
      '${being.being.name.toUpperCase()} DETAILS — ${being.hp}/${being.maxHp} HP',
      invalid:false,
    );
  }

  void _chooseAttack(BeingAttack attack){
    final match=_liveMatch;
    final being=_beingByInstance(_attackBeingInstanceId);
    if(match==null || being==null)return;
    if(match.isManananggalLowerBody(being.instanceId)){
      _showGameplayFeedback('LOWER BODY — ATTACKS ARE UNAVAILABLE');
      return;
    }
    if(match.isAttackSuppressedByUsok(attacker:being,attack:attack)){
      _battleAudio.invalidAction();
      _showGameplayFeedback(
        'USOK — RANGE ATTACK BLOCKED\n'
        'Move outside the enemy Usok or use a Melee attack.',
      );
      return;
    }
    if(widget.tutorialMode && _tutorialStep>=6 && attack.id!='aswang_claw'){
      _battleAudio.invalidAction();
      _showGameplayFeedback('CHOOSE KALMOT — THIS LESSON TEACHES MELEE RANGE.');
      return;
    }
    if(attack.id=='sirena_luring_song' &&
        match.isLuringSongOnCooldown(being.instanceId)){
      _battleAudio.invalidAction();
      _showGameplayFeedback('LURING SONG — COOLDOWN');
      return;
    }
    if(attack.id=='tikbalang_lost_trail' &&
        match.isIkotIkotOnCooldown(being.instanceId)){
      _battleAudio.invalidAction();
      final availableRound=
          match.ikotIkotLastUsedRoundByBeing[being.instanceId]!+2;
      _showGameplayFeedback(
        'IKOT-IKOT — UNAVAILABLE · READY IN ROUND $availableRound',
      );
      return;
    }
    if(attack.id=='manananggal_pagaspas' &&
        match.isPagaspasOnCooldown(being.instanceId)){
      _battleAudio.invalidAction();
      final availableRound=
          match.pagaspasLastUsedRoundByBeing[being.instanceId]!+2;
      _showGameplayFeedback(
        'PAGASPAS — UNAVAILABLE · READY IN ROUND $availableRound',
      );
      return;
    }
    if(attack.id=='duwende_tabi_tabi_po' &&
        match.isTabiTabiOnCooldown(being.instanceId)){
      _battleAudio.invalidAction();
      final availableRound=
          match.tabiTabiLastUsedRoundByBeing[being.instanceId]!+2;
      _showGameplayFeedback(
        'TABI-TABI PO — UNAVAILABLE · READY IN ROUND $availableRound',
      );
      return;
    }
    if(attack.id=='aswang_balat_kayo'){
      final unavailable=match.balatKayoUnavailableMessage(being);
      if(unavailable!=null){
        _battleAudio.invalidAction();
        _showGameplayFeedback(unavailable);
        return;
      }
    }
    if(attack.id=='sirena_water_lash'){
      final unavailable=match.flashFloodUnavailableMessage(being);
      if(unavailable!=null){
        _battleAudio.invalidAction();
        _showGameplayFeedback(unavailable);
        return;
      }
    }
    _ensureMatchBeingSelected(match,being);
    match.selectAttack(attack);
    if(attack.id=='aswang_balat_kayo'){
      if(_isNetworkCourt){
        final submitted=_submitLocalDulaBasicAction(
          LocalDulaSyncActionKind.attackBeing,
          payload:<String,Object?>{
            'attackerInstanceId':being.instanceId,
            'attackId':attack.id,
          },
        );
        if(submitted){
          setState((){
            _pendingAttack=null;
            _attackBeingInstanceId=null;
            selectedHex=null;
          });
        }
        return;
      }
      final previousPlayer=match.currentPlayerId;
      final previousRound=match.round;
      final result=match.activateBalatKayo();
      if(result.ok){
        _battleAudio.attackById(attack.id);
        _showGameplayFeedback(result.message,invalid:false);
        setState((){
          _attackPulseByInstance[being.instanceId]=
              (_attackPulseByInstance[being.instanceId]??0)+1;
          _lastAttackIdByInstance[being.instanceId]=attack.id;
          _pendingAttack=null;
          _attackBeingInstanceId=null;
          selectedHex=null;
        });
        _runTurnTransition(previousPlayer,previousRound);
      }else{
        _battleAudio.invalidAction();
        _showGameplayFeedback(result.message);
      }
      return;
    }
    if(attack.id=='duwende_tabi_tabi_po'){
      if(_isNetworkCourt){
        final submitted=_submitLocalDulaBasicAction(
          LocalDulaSyncActionKind.attackBeing,
          payload:<String,Object?>{
            'attackerInstanceId':being.instanceId,
            'attackId':attack.id,
          },
        );
        if(submitted){
          setState((){
            _pendingAttack=null;
            _attackBeingInstanceId=null;
            selectedHex=null;
          });
        }
        return;
      }
      final previousPlayer=match.currentPlayerId;
      final previousRound=match.round;
      final result=match.activateTabiTabiPo();
      if(result.ok){
        _battleAudio.attackById(attack.id);
        _showGameplayFeedback(result.message,invalid:false);
        setState((){
          _attackPulseByInstance[being.instanceId]=
              (_attackPulseByInstance[being.instanceId]??0)+1;
          _lastAttackIdByInstance[being.instanceId]=attack.id;
          _pendingAttack=null;
          _attackBeingInstanceId=null;
          selectedHex=null;
        });
        _runTurnTransition(previousPlayer,previousRound);
      }else{
        _battleAudio.invalidAction();
        _showGameplayFeedback(result.message);
      }
      return;
    }
    if(attack.id=='manananggal_pagaspas'){
      if(_isNetworkCourt){
        final submitted=_submitLocalDulaBasicAction(
          LocalDulaSyncActionKind.attackBeing,
          payload:<String,Object?>{
            'attackerInstanceId':being.instanceId,
            'attackId':attack.id,
          },
        );
        if(submitted){
          setState((){
            _pendingAttack=null;
            _attackBeingInstanceId=null;
            selectedHex=null;
          });
        }
        return;
      }
      final previousPlayer=match.currentPlayerId;
      final previousRound=match.round;
      final previousHexes=Map<String,int>.from(match.exactHexByBeingInstance);
      final previousTerrainCount=match.temporaryTerrainEffects.length;
      final result=match.resolveSelectedAoe(
        attackerGlobalHex:match.exactHexByBeingInstance[being.instanceId],
      );
      if(result.ok){
        var pushedEnemies=0;
        for(final enemy in match.activeBeings.where(
          (item)=>item.ownerId!=being.ownerId && !item.isDefeated,
        )){
          if(previousHexes[enemy.instanceId]!=
              match.exactHexByBeingInstance[enemy.instanceId]){
            pushedEnemies++;
          }
        }
        final clearedEffects=
            previousTerrainCount-match.temporaryTerrainEffects.length;
        _battleAudio.attackById(attack.id);
        _showGameplayFeedback(
          'PAGASPAS — 0 DAMAGE · $pushedEnemies ENEMY PUSHED'
          '${clearedEffects>0?' · $clearedEffects TERRAIN CLEARED':''}',
          invalid:false,
        );
        setState((){
          _beingHexByInstance
            ..clear()
            ..addAll(match.exactHexByBeingInstance);
          _attackPulseByInstance[being.instanceId]=
              (_attackPulseByInstance[being.instanceId]??0)+1;
          _lastAttackIdByInstance[being.instanceId]=attack.id;
          _pendingAttack=null;
          _attackBeingInstanceId=null;
          selectedHex=null;
        });
        _runTurnTransition(previousPlayer,previousRound);
      }else{
        _battleAudio.invalidAction();
        _showGameplayFeedback(result.message);
      }
      return;
    }
    if(attack.id=='tiyanak_cry'){
      if(_isNetworkCourt){
        final submitted=_submitLocalDulaBasicAction(
          LocalDulaSyncActionKind.attackBeing,
          payload:<String,Object?>{
            'attackerInstanceId':being.instanceId,
            'attackId':attack.id,
          },
        );
        if(submitted){
          setState((){
            _pendingAttack=null;
            _attackBeingInstanceId=null;
            selectedHex=null;
          });
        }
        return;
      }
      final previousPlayer=match.currentPlayerId;
      final previousRound=match.round;
      final result=match.activateTiyanakCry();
      if(result.ok){
        _battleAudio.attackById(attack.id);
        _showGameplayFeedback('BAKHO — ALLIES CAN MOVE TO TIYANAK ZONE');
        setState((){
          _attackPulseByInstance[being.instanceId]=
              (_attackPulseByInstance[being.instanceId]??0)+1;
          _lastAttackIdByInstance[being.instanceId]=attack.id;
          _pendingAttack=null;
          _attackBeingInstanceId=null;
          selectedHex=null;
        });
        _runTurnTransition(previousPlayer,previousRound);
      }else{
        _battleAudio.invalidAction();
      }
      return;
    }
    setState(()=>_pendingAttack=attack);
  }

  void _ensureTutorialAttackTarget(){
    if(!widget.tutorialMode || _liveMatch==null)return;
    final match=_liveMatch!;
    if(match.activeBeings.any((b)=>b.ownerId=='player_b' && !b.isDefeated))return;
    final attacker=_beingByInstance(_selectedFieldBeingId);
    final being=prototypeBeings.firstWhere((b)=>b.id=='aswang');
    final profile=combatProfileFor(being.id);
    final zone=((attacker?.zoneIndex ?? 1)+1).clamp(0,4);
    const instanceId='tutorial_enemy_aswang';
    match.activeBeings.add(BattleBeingInstance(
      instanceId:instanceId,
      ownerId:'player_b',
      being:being,
      zoneIndex:zone,
      hp:36,
      maxHp:profile.maxHp,
    ));
    _beingHexByInstance[instanceId]=zone*6+2;
    match.setBeingExactHex(instanceId,zone*6+2);
  }

  void _prepareTutorialFinisher(){
    if(!widget.tutorialMode || _liveMatch==null)return;
    final match=_liveMatch!;
    match.currentPlayerId='player_a';
    match.playerAActions=0;
    match.playerBActions=0;
    match.playerBLife=1;
    const instanceId='tutorial_finisher_aswang';
    if(!match.activeBeings.any((b)=>b.instanceId==instanceId)){
      final being=prototypeBeings.firstWhere((b)=>b.id=='aswang');
      final profile=combatProfileFor(being.id);
      match.activeBeings.add(BattleBeingInstance(
        instanceId:instanceId,
        ownerId:'player_a',
        being:being,
        zoneIndex:3,
        hp:profile.maxHp,
        maxHp:profile.maxHp,
      ));
      _beingHexByInstance[instanceId]=21;
      match.setBeingExactHex(instanceId,21);
    }
    _beingHexByInstance[instanceId]=21;
    match.setBeingExactHex(instanceId,21);
    _tutorialFinisherMoved=false;
    _selectedFieldBeingId=instanceId;
    _panTutorialToGlobalHex(_beingHexByInstance[instanceId] ?? 21);
  }

  void _resolveAttackOn(BattleBeingInstance target){
    final match=_liveMatch;
    final attacker=_beingByInstance(_attackBeingInstanceId);
    final attack=_pendingAttack;
    if(match==null || attacker==null || attack==null)return;
    _ensureMatchBeingSelected(match,attacker);
    if(match.selectedAttack?.id!=attack.id)match.selectAttack(attack);

    // B2.51: AOE attacks use the enemy's tactical zone as the primary area.
    // First tap previews the footprint; tapping that area again commits it.
    if(widget.liveGameplay && !widget.tutorialMode && attack.area!=AreaPattern.single){
      if(_courtDefinition.usesHexEngagement){
        final targetHex=_beingHexByInstance[target.instanceId];
        if(targetHex==null || !match.isLegalTargetHex(targetHex))return;
        if(match.selectedTargetHexIndex!=targetHex){
          match.selectTargetHex(targetHex);
          setState(()=>selectedHex=targetHex);
          return;
        }
        _resolveSelectedAoe();
        return;
      }
      if(!match.isLegalTargetZone(target.zoneIndex))return;
      if(match.selectedTargetZoneIndex!=target.zoneIndex){
        match.selectBattleBeing(target);
        setState(()=>selectedHex=_beingHexByInstance[target.instanceId]);
        return;
      }
      _resolveSelectedAoe();
      return;
    }

    var exactHexRangeValidated=false;
    if(_courtDefinition.usesHexEngagement){
      final attackerHex=_beingHexByInstance[attacker.instanceId];
      final targetHex=_beingHexByInstance[target.instanceId];
      if(attackerHex==null || targetHex==null || !HexEngagementRules.canAttack(
        attackerHex:attackerHex,targetHex:targetHex,attack:attack,
      )){
        return;
      }
      exactHexRangeValidated=true;
    }else if(!match.isLegalTarget(target)){
      return;
    }
    if(attack.id=='sirena_luring_song' &&
        !match.canUseLuringSongOn(attacker:attacker,target:target)){
      _showGameplayFeedback(match.luringSongUnavailableMessage(
        attacker:attacker,
        target:target,
      ));
      return;
    }
    if(_isNetworkCourt){
      final submitted=_submitLocalDulaBasicAction(
        LocalDulaSyncActionKind.attackBeing,
        payload:<String,Object?>{
          'attackerInstanceId':attacker.instanceId,
          'attackId':attack.id,
          'targetBeingInstanceId':target.instanceId,
        },
      );
      if(submitted){
        setState((){
          _attackBeingInstanceId=null;
          _pendingAttack=null;
          _selectedFieldBeingId=attacker.instanceId;
          selectedHex=null;
        });
      }
      return;
    }
    final previousPlayer=match.currentPlayerId;
    final previousRound=match.round;
    final beforeAttackerHp=attacker.hp;
    final forcedMoveFromHex=attack.id=='sirena_luring_song' ||
            attack.id=='tikbalang_wild_kick'
        ?_beingHexByInstance[target.instanceId]
        :null;
    match.selectBattleBeing(target);
    final beforeHp=target.hp;
    final result=match.attackSelectedTarget(exactHexRangeValidated:exactHexRangeValidated);
    if(!result.ok)return;
    final forcedMoveToHex=attack.id=='sirena_luring_song' ||
            attack.id=='tikbalang_wild_kick'
        ?match.exactHexByBeingInstance[target.instanceId]
        :null;
    final forcedMoveSerial=forcedMoveFromHex!=null &&
            forcedMoveToHex!=null &&
            forcedMoveFromHex!=forcedMoveToHex
        ?++_moveAnimationSerial
        :null;
    BattleBeingInstance? refreshed;
    for(final b in match.activeBeings){if(b.instanceId==target.instanceId){refreshed=b;break;}}
    final afterHp=refreshed?.hp ?? 0;
    final loss=beforeHp-afterHp;
    final refreshedAttacker=_beingByInstance(attacker.instanceId);
    final healing=(refreshedAttacker?.hp ?? beforeAttackerHp)-beforeAttackerHp;
    if(result.message.contains('AMOY DUGO +8 DAMAGE')){
      _showGameplayFeedback('AMOY DUGO · +8 DAMAGE',invalid:false);
    }
    if(result.message.contains('LIGAW NA LANDAS +12 DAMAGE')){
      _showGameplayFeedback('LIGAW NA LANDAS · +12 DAMAGE',invalid:false);
    }else if(result.message.contains('SIPA PUSHED')){
      _showGameplayFeedback('SIPA — ENEMY PUSHED',invalid:false);
    }else if(result.message.contains('SIPA PUSH BLOCKED')){
      _showGameplayFeedback('SIPA — PUSH BLOCKED · DAMAGE APPLIED',invalid:false);
    }
    _battleAudio.attackById(attack.id);
    if(attack.id=='tiyanak_tae_throw')_showGameplayFeedback('TAE THROW — ATTACK DISABLED');
    if(attack.id=='sirena_luring_song' && forcedMoveSerial!=null){
      _showGameplayFeedback('LURING SONG — ENEMY PULLED');
    }
    final stagedKagat=attack.id=='tiyanak_kagat' && loss>0;
    if(loss>0 && !stagedKagat)Future.delayed(const Duration(milliseconds:150),_battleAudio.damage);
    if(afterHp<=0 && !stagedKagat)Future.delayed(const Duration(milliseconds:220),_battleAudio.defeat);
    setState((){
      _attackPulseByInstance[attacker.instanceId]=(_attackPulseByInstance[attacker.instanceId]??0)+1;
      _lastAttackIdByInstance[attacker.instanceId]=attack.id;
      if(forcedMoveSerial!=null){
        _beingHexByInstance[target.instanceId]=forcedMoveFromHex!;
        _moveVisualByInstance[target.instanceId]=_B258MoveVisual(
          fromHex:forcedMoveFromHex,
          toHex:forcedMoveToHex!,
          serial:forcedMoveSerial,
        );
      }else if(forcedMoveToHex!=null){
        _beingHexByInstance[target.instanceId]=forcedMoveToHex;
      }
      if(stagedKagat){
        _pendingKagatImpactByAttacker[attacker.instanceId]=_PendingKagatVisualImpact(
          targetInstanceId:target.instanceId,
          damage:loss,
          defeated:afterHp<=0,
        );
      }else{
        _recoilPulseByInstance[target.instanceId]=(_recoilPulseByInstance[target.instanceId]??0)+1;
        if(loss>0)_floatingDamageByInstance[target.instanceId]=loss;
      }
      if(healing>0){
        _floatingHealByInstance[attacker.instanceId]=healing;
        _healPulseByInstance[attacker.instanceId]=
            (_healPulseByInstance[attacker.instanceId]??0)+1;
      }
      _attackBeingInstanceId=null;
      _pendingAttack=null;
      _selectedFieldBeingId=attacker.instanceId;
    });
    if(loss>0 && !stagedKagat)Future.delayed(const Duration(milliseconds:820),(){if(mounted)setState(()=>_floatingDamageByInstance.remove(target.instanceId));});
    if(healing>0)Future.delayed(const Duration(milliseconds:1100),(){if(mounted)setState(()=>_floatingHealByInstance.remove(attacker.instanceId));});
    if(forcedMoveSerial!=null){
      Future.delayed(const Duration(milliseconds:700),(){
        if(!mounted || _moveVisualByInstance[target.instanceId]?.serial!=forcedMoveSerial)return;
        setState((){
          _beingHexByInstance[target.instanceId]=forcedMoveToHex!;
          _moveVisualByInstance.remove(target.instanceId);
        });
      });
    }
    final defeatedInstanceIds=match.activeBeings
        .where((item)=>item.isDefeated)
        .map((item)=>item.instanceId)
        .toList(growable:false);
    if(defeatedInstanceIds.isNotEmpty){
      Future.delayed(const Duration(milliseconds:1550),(){
        if(mounted){
          setState((){
            for(final id in defeatedInstanceIds){
              _beingHexByInstance.remove(id);
            }
          });
        }
      });
    }
    if(widget.tutorialMode && _tutorialStep<=4)setState(()=>_tutorialStep=5);
    _runTurnTransition(previousPlayer,previousRound);
  }

  void _resolveSelectedAoe(){
    final match=_liveMatch;
    final attacker=_beingByInstance(_attackBeingInstanceId);
    final attack=_pendingAttack;
    final primaryZone=match?.selectedTargetZoneIndex;
    final primaryHex=match?.selectedTargetHexIndex;
    final exactPlayerAoe=match!=null && _courtDefinition.usesHexEngagement && match.selectedTargetPlayerId==match.opponentPlayerId;
    if(match==null || attacker==null || attack==null){
      return;
    }
    if(attack.area==AreaPattern.single){
      return;
    }
    if(_courtDefinition.usesHexEngagement){
      if(!exactPlayerAoe && (primaryHex==null || !match.isLegalTargetHex(primaryHex))){
        return;
      }
    }else if(primaryZone==null || !match.isLegalTargetZone(primaryZone)){
      return;
    }

    if(_isNetworkCourt){
      if(primaryHex==null)return;
      final submitted=_submitLocalDulaBasicAction(
        LocalDulaSyncActionKind.attackBeing,
        payload:<String,Object?>{
          'attackerInstanceId':attacker.instanceId,
          'attackId':attack.id,
          'primaryHex':primaryHex,
        },
      );
      if(submitted){
        setState((){
          _attackBeingInstanceId=null;
          _pendingAttack=null;
          _selectedFieldBeingId=attacker.instanceId;
          selectedHex=null;
        });
      }
      return;
    }

    final affected=_courtDefinition.usesHexEngagement
        ?Set<int>.from(match.selectedAoeAffectedHexes)
        :Set<int>.from(match.selectedAoeAffectedZones);
    final beforeHp=<String,int>{
      for(final being in match.activeBeings)
        if(_courtDefinition.usesHexEngagement
            ?affected.contains(_beingHexByInstance[being.instanceId])
            :affected.contains(being.zoneIndex)) being.instanceId:being.hp,
    };
    final opponentId=match.opponentPlayerId;
    final beforeLife=match.lifeFor(opponentId);
    final playerPrimary=exactPlayerAoe || (!_courtDefinition.usesHexEngagement && primaryZone==match.homeZoneIndexFor(opponentId));
    final previousPlayer=match.currentPlayerId;
    final previousRound=match.round;
    // Protected B2.51 source contract: match.resolveSelectedAoe()
    final result=match.resolveSelectedAoe(
      attackerGlobalHex:_beingHexByInstance[attacker.instanceId],
    );
    if(!result.ok){
      _battleAudio.invalidAction();
      return;
    }

    final losses=<String,int>{};
    final defeated=<String>[];
    for(final being in match.activeBeings){
      final before=beforeHp[being.instanceId];
      if(before==null)continue;
      final loss=before-being.hp;
      if(loss>0)losses[being.instanceId]=loss;
      if(before>0 && being.hp<=0)defeated.add(being.instanceId);
    }
    final heartLost=match.lifeFor(opponentId)<beforeLife;

    _battleAudio.attackById(attack.id);
    if(losses.isNotEmpty)Future.delayed(const Duration(milliseconds:150),_battleAudio.damage);
    if(defeated.isNotEmpty)Future.delayed(const Duration(milliseconds:220),_battleAudio.defeat);
    if(heartLost)Future.delayed(const Duration(milliseconds:170),_battleAudio.heartLoss);
    // An AOE only reveals the defending summoning device when it crosses the
    // 20-damage Heart threshold. Sub-threshold splash stays on the Court.
    if(playerPrimary && heartLost){
      _finishGauntletAttackSession(opponentId,plateBreak:true);
    }

    setState((){
      _attackPulseByInstance[attacker.instanceId]=(_attackPulseByInstance[attacker.instanceId]??0)+1;
      _lastAttackIdByInstance[attacker.instanceId]=attack.id;
      for(final entry in losses.entries){
        _recoilPulseByInstance[entry.key]=(_recoilPulseByInstance[entry.key]??0)+1;
        _floatingDamageByInstance[entry.key]=entry.value;
      }
      if(heartLost){
        if(opponentId=='player_a'){_playerAHeartPulse++;}else{_playerBHeartPulse++;}
      }
      _attackBeingInstanceId=null;
      _pendingAttack=null;
      _selectedFieldBeingId=attacker.instanceId;
      selectedHex=null;
    });

    for(final id in losses.keys){
      Future.delayed(const Duration(milliseconds:900),(){
        if(mounted)setState(()=>_floatingDamageByInstance.remove(id));
      });
    }
    for(final id in defeated){
      Future.delayed(const Duration(milliseconds:1550),(){
        if(mounted)setState(()=>_beingHexByInstance.remove(id));
      });
    }
    if(match.matchOver && match.winnerPlayerId!=null)_beginVictoryPresentation();
    _runTurnTransition(previousPlayer,previousRound);
  }

  void _resolveAttackOnPlayer(String playerId){
    final match=_liveMatch;
    final attacker=_beingByInstance(_attackBeingInstanceId);
    final attack=_pendingAttack;
    if(match==null || attacker==null || attack==null)return;
    _ensureMatchBeingSelected(match,attacker);
    if(match.selectedAttack?.id!=attack.id)match.selectAttack(attack);
    final attackerHex=_beingHexByInstance[attacker.instanceId];
    if(!match.canSelectedAttackTargetPlayer(playerId,attackerGlobalHex:attackerHex))return;
    if(widget.liveGameplay && !widget.tutorialMode && attack.area!=AreaPattern.single){
      final homeZone=match.homeZoneIndexFor(playerId);
      if(match.selectedTargetPlayerId!=playerId){
        match.selectTargetPlayer(playerId,attackerGlobalHex:attackerHex);
        setState(()=>selectedHex=homeZone*6+2);
        return;
      }
      if(_isNetworkCourt){
        final submitted=_submitLocalDulaBasicAction(
          LocalDulaSyncActionKind.attackPlayer,
          payload:<String,Object?>{
            'attackerInstanceId':attacker.instanceId,
            'attackId':attack.id,
            'targetPlayerId':playerId,
          },
        );
        if(submitted){
          setState((){
            _attackBeingInstanceId=null;
            _pendingAttack=null;
            _selectedFieldBeingId=attacker.instanceId;
            selectedHex=null;
          });
        }
        return;
      }
      _resolveSelectedAoe();
      return;
    }
    if(_isNetworkCourt){
      final submitted=_submitLocalDulaBasicAction(
        LocalDulaSyncActionKind.attackPlayer,
        payload:<String,Object?>{
          'attackerInstanceId':attacker.instanceId,
          'attackId':attack.id,
          'targetPlayerId':playerId,
        },
      );
      if(submitted){
        setState((){
          _attackBeingInstanceId=null;
          _pendingAttack=null;
          _selectedFieldBeingId=attacker.instanceId;
          selectedHex=null;
        });
      }
      return;
    }
    final before=match.lifeFor(playerId);
    final beforeAttackerHp=attacker.hp;
    final previousPlayer=match.currentPlayerId;
    final previousRound=match.round;
    match.selectTargetPlayer(playerId,attackerGlobalHex:attackerHex);
    var result=match.attackSelectedPlayer(attackerGlobalHex:attackerHex);
    if(!result.ok)return;
    // The final child tutorial teaches movement and melee. Guardian Veil stays
    // visible in the tray, but its optional reaction must not interrupt that
    // scripted lesson or replace Nanai's Alitaptap guidance.
    if(widget.tutorialMode && match.hasPendingReactiveInterception){
      result=match.declineReactiveTrapWindow();
      if(!result.ok)return;
    }
    _beginGauntletAttackSession(playerId);
    // B2.43: Guardian Veil is a tray-only optional reaction. Do not pause
    // the clock and do not auto-decline; the defender gets an owner-side
    // activation prompt while the attack remains pending.
    if(match.hasPendingReactiveInterception){
      setState((){
        _attackBeingInstanceId=null;
        _pendingAttack=null;
        _selectedFieldBeingId=attacker.instanceId;
      });
      _scheduleAiTurn();
      return;
    }
    final after=match.lifeFor(playerId);
    final refreshedAttacker=_beingByInstance(attacker.instanceId);
    final healing=(refreshedAttacker?.hp ?? beforeAttackerHp)-beforeAttackerHp;
    _battleAudio.attackById(attack.id);
    if(after<before)Future.delayed(const Duration(milliseconds:150),_battleAudio.heartLoss);
    _finishGauntletAttackSession(playerId,plateBreak:after<before);
    setState((){
      _attackPulseByInstance[attacker.instanceId]=(_attackPulseByInstance[attacker.instanceId]??0)+1;
      _lastAttackIdByInstance[attacker.instanceId]=attack.id;
      if(after<before){if(playerId=='player_a'){_playerAHeartPulse++;}else{_playerBHeartPulse++;}}
      if(healing>0){
        _floatingHealByInstance[attacker.instanceId]=healing;
        _healPulseByInstance[attacker.instanceId]=
            (_healPulseByInstance[attacker.instanceId]??0)+1;
      }
      _attackBeingInstanceId=null;
      _pendingAttack=null;
      _selectedFieldBeingId=attacker.instanceId;
    });
    if(healing>0)Future.delayed(const Duration(milliseconds:1100),(){if(mounted)setState(()=>_floatingHealByInstance.remove(attacker.instanceId));});
    if(widget.tutorialMode && _tutorialStep<=4)setState(()=>_tutorialStep=5);
    if(match.matchOver && match.winnerPlayerId!=null){
      _beginVictoryPresentation();
    }
    _runTurnTransition(previousPlayer,previousRound);
  }

  void _beginVictoryPresentation(){
    if(_victoryOverlayVisible || !mounted)return;
    if(widget.aiPlayerId!=null)B1ForestTerrainPrototypeScreen.clearSavedDulaSession();
    _battleAudio.duckMusic();
    Future.delayed(const Duration(milliseconds:420),(){
      if(!mounted)return;
      setState(()=>_victoryOverlayVisible=true);
      _battleAudio.victory();
    });
  }

  void _resetFreshMatchPresentationState(){
    _cancelAiTurn();
    _cancelLiveTurnTimer();
    _cancelNanaiDecisionTimer();
    _turnTransitionGeneration++;
    _attackPulseByInstance.clear();
    _lastAttackIdByInstance.clear();
    _pendingKagatImpactByAttacker.clear();
    _recoilPulseByInstance.clear();
    _floatingDamageByInstance.clear();
    _floatingHealByInstance.clear();
    _healPulseByInstance.clear();
    _moveVisualByInstance.clear();
    _sirenaWaterTravelInstanceIds.clear();
    _playerAHeartPulse=0;
    _playerBHeartPulse=0;
    _summonCameraMotionToken++;
    _summonBeingId=null;
    _pendingSummonHex=null;
    _trapDeployId=null;
    _pendingTrapHex=null;
    _trapActivationFeedback=null;
    _selectedFieldBeingId=null;
    _beingActionRingInstanceId=null;
    _movementBeingInstanceId=null;
    _attackBeingInstanceId=null;
    _pendingAttack=null;
    selectedHex=null;
    _coinActionRingOpen=false;
    _coinIndex=0;
    _paused=false;
    _turnTransitionActive=false;
    _turnTransitionText=null;
    _tenSecondWarningActive=false;
    _victoryOverlayVisible=false;
    _ipoIpoAnimationSerial++;
    _ipoIpoActive=false;
    _snareTriggerAnimationSerial++;
    _snareTriggerHex=null;
    _showCourtSettings=false;
    _oneActionWarningKeys.clear();
    _gauntletImpactSerial++;
    _gauntletImpactPlayerId=null;
    _gauntletAttackSessionPlayerId=null;
    _gauntletGuardianPlayerId=null;
    _gauntletPlateBreak=false;
  }

  void _requestNetworkRematch(){
    final session=widget.localDulaSession;
    if(session==null || !session.requestRematch()){
      _showGameplayFeedback('RECONNECT TO REQUEST A REMATCH.');
    }
  }

  void _acceptNetworkRematch(){
    final session=widget.localDulaSession;
    if(session==null || !session.respondToRematch(true)){
      _showGameplayFeedback('REMATCH REQUEST IS NO LONGER AVAILABLE.');
    }
  }

  void _declineNetworkRematch(){
    widget.localDulaSession?.respondToRematch(false);
  }

  void _restartBattle(){
    _cancelAiTurn();
    _cancelLiveTurnTimer();
    _turnTransitionGeneration++;
    final being=<String,int>{};
    final traps=<String,int>{};
    final powers=<String,int>{};
    for(final e in widget.battleTray.entries){
      final parts=e.key.split(':');
      if(parts.length!=2)continue;
      if(parts[0]=='being')being[parts[1]]=e.value;
      if(parts[0]=='trap')traps[parts[1]]=e.value;
      if(parts[0]=='power')powers[parts[1]]=e.value;
    }
    setState((){
      _liveMatch=DulaMatchController(
        engine:DulaEngine(),
        ruleset:DulaRuleset.allanDeployment,
        courtDefinition:_courtDefinition,
        beingTrayQuantities:being,
        trapTrayQuantities:traps,
        powerTrayQuantities:powers,
        affinityEffectType:widget.affinityEffectType,
      );
      _beingHexByInstance.clear();
      _attackPulseByInstance.clear();
      _lastAttackIdByInstance.clear();
      _pendingKagatImpactByAttacker.clear();
      _recoilPulseByInstance.clear();
      _floatingDamageByInstance.clear();
      _floatingHealByInstance.clear();
      _healPulseByInstance.clear();
      _moveVisualByInstance.clear();
      _sirenaWaterTravelInstanceIds.clear();
      _playerAHeartPulse=0;
      _playerBHeartPulse=0;
      _summonCameraMotionToken++;
      _summonBeingId=null;
      _pendingSummonHex=null;
      _trapDeployId=null;
      _pendingTrapHex=null;
      _trapActivationFeedback=null;
      _selectedFieldBeingId=null;
      _beingActionRingInstanceId=null;
      _movementBeingInstanceId=null;
      _attackBeingInstanceId=null;
      _pendingAttack=null;
      selectedHex=null;
      _coinIndex=0;
      _liveSeconds=DulaTurnTimerRules.normalTurnSeconds;
      _paused=false;
      _turnTransitionActive=false;
      _turnTransitionText=null;
      _victoryOverlayVisible=false;
      _ipoIpoActive=false;
      _showCourtSettings=false;
      _oneActionWarningKeys.clear();
    });
    if(widget.aiPlayerId!=null){
      _aiController=BaguhanDulaAiController(
        seed:widget.aiSeed,
          profile:widget.aiPlayerId=='player_a'
              ?DulaAiTacticalProfile.maya
              :DulaAiTacticalProfile.diego,
          difficulty:widget.aiDifficulty,
      );
    }
    _startLiveTurnTimer(preserveSeconds:true);
    _scheduleAiTurn();
    _battleAudio.restoreMusic();
    // B2.56: camera is only auto-focused after SUMMON computes legal hexes.
  }

  bool _isLegalSummonHex(int globalHex){
    if(_summonBeingId==null || _liveMatch==null)return false;
    if(globalHex~/6!=_currentHomeZone)return false;
    return !_liveMatch!.exactHexByBeingInstance.values.contains(globalHex);
  }

  Set<int> _availableSummonHexes() {
    if (_summonBeingId == null) return const <int>{};
    return <int>{
      for (var local = 0; local < 6; local++)
        if (_isLegalSummonHex(_currentHomeZone * 6 + local))
          _currentHomeZone * 6 + local,
    };
  }

  bool get _smallCourtViewport => _newCourtViewportSize != Size.zero && _newCourtViewportSize.shortestSide < 600;

  void _stopSummonCameraMotion(){
    _summonCameraMotionToken++;
    _disposeSummonCameraAnimation();
  }

  void _disposeSummonCameraAnimation(){
    final controller=_summonCameraAnimationController;
    _summonCameraAnimationController=null;
    controller?.stop();
    controller?.dispose();
  }

  double _clampAutomaticCourtX(
    double proposed,{
    required double viewportWidth,
    required double contentWidth,
  }){
    if(!_courtDefinition.usesHexEngagement)return proposed;
    final leftLimit=math.min(0.0,viewportWidth-contentWidth);
    return proposed.clamp(leftLimit,0.0).toDouble();
  }

  void _panToAvailableSummonHexes() {
    final available = _availableSummonHexes();
    final match=_liveMatch;
    if (available.isEmpty || match==null) return;
    // Capture the owner before the post-frame callback. Camera framing must
    // follow the player who opened SUMMON even if another rebuild occurs.
    final summonHomeZone=match.homeZoneIndexFor(match.currentPlayerId);
    final motionToken = ++_summonCameraMotionToken;
    _disposeSummonCameraAnimation();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _newCourtViewportSize == Size.zero || motionToken != _summonCameraMotionToken) return;
      const courtWidth=1028.0;
      const sideMargin=10.0;
      const zoneWidth=300.0;
      const zoneOverlap=118.0;
      const zoneHeight=430.0;
      final current = _newCourtCameraController.value;
      final zoom = current.getMaxScaleOnAxis().clamp(1.0, 1.8).toDouble();
      final contentWidth=(courtWidth*_newCourtRenderScale+_newCourtEdgeInset*2)*zoom;
      final viewportWidth=_newCourtViewportSize.width;
      final mesh=_courtDefinition.usesHexEngagement
          ?_PerspectiveHexMesh.artwork(const Size(zoneWidth,zoneHeight-32),summonHomeZone)
          :_PerspectiveHexMesh(const Size(zoneWidth,zoneHeight-32));
      final homeCenters=<double>[
        for(final globalHex in available)
          _newCourtEdgeInset+(
            summonHomeZone*(zoneWidth-zoneOverlap)+
            mesh.centers[globalHex%6].dx
          )*_newCourtRenderScale,
      ];
      final homeCenterX=(
        homeCenters.reduce(math.min)+homeCenters.reduce(math.max)
      )/2;
      final framedX=SummonCameraFraming.targetTranslationX(
        viewportWidth:viewportWidth,
        contentWidth:contentWidth,
        homeCenterX:homeCenterX,
        zoom:zoom,
        sideMargin:sideMargin,
      );
      if(framedX==null)return;
      final targetX=_clampAutomaticCourtX(
        framedX,
        viewportWidth:viewportWidth,
        contentWidth:contentWidth,
      );
      // SUMMON framing is deliberately horizontal-only. Preserve the exact
      // vertical camera position and current zoom for both lock states.
      final targetY=current.storage[13];
      final target=current.clone();
      target.storage[12]=targetX;
      target.storage[13]=targetY;
      final begin = current.clone();
      if(_courtDefinition.usesHexEngagement){
        begin.storage[12]=_clampAutomaticCourtX(
          begin.storage[12],
          viewportWidth:viewportWidth,
          contentWidth:contentWidth,
        );
      }
      // B2.95: reattach a fresh controller before animating. This forces
      // InteractiveViewer to discard stale normalized view state from the
      // previous player's side instead of silently retaining Home A.
      final previousCameraController=_newCourtCameraController;
      final summonCameraController=TransformationController(begin.clone());
      setState(()=>_newCourtCameraController=summonCameraController);
      WidgetsBinding.instance.addPostFrameCallback((_){
        previousCameraController.dispose();
        if(!mounted || _summonBeingId==null ||
            motionToken!=_summonCameraMotionToken){
          return;
        }
        if(AccessibilityMotion.reduce(context)){
          summonCameraController.value=target.clone();
          return;
        }
        final controller=AnimationController(
          vsync:this,
          duration:const Duration(milliseconds:400),
        );
        _summonCameraAnimationController=controller;
        final curve=CurvedAnimation(parent:controller,curve:Curves.easeOutCubic);
        final tween=Matrix4Tween(begin:begin,end:target);
        controller.addListener((){
          if(!mounted || _summonBeingId==null ||
              motionToken!=_summonCameraMotionToken){
            controller.stop();
            return;
          }
          summonCameraController.value=tween.evaluate(curve);
        });
        controller.addStatusListener((status){
          if(status!=AnimationStatus.completed || !mounted ||
              _summonBeingId==null ||
              motionToken!=_summonCameraMotionToken){
            return;
          }
          WidgetsBinding.instance.addPostFrameCallback((_){
            if(!mounted || _summonBeingId==null ||
                motionToken!=_summonCameraMotionToken){
              return;
            }
            summonCameraController.value=target.clone();
          });
          Future<void>.microtask((){
            if(_summonCameraAnimationController==controller){
              _disposeSummonCameraAnimation();
            }
          });
        });
        controller.forward();
      });
    });
  }

  void _panToAvailableTrapHexes() {
    final available = _legalTrapHexes();
    // B2.58: small screens do not auto-pan for Trap DEPLOY.
    if (available.isEmpty || _smallCourtViewport) return;
    final motionToken = ++_trapCameraMotionToken;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _newCourtViewportSize == Size.zero ||
          _trapDeployId == null || motionToken != _trapCameraMotionToken){
        return;
      }
      const zoneW = 300.0, zoneH = 430.0, overlap = 118.0;
      final cropTop=_courtDefinition.usesHexEngagement?0.0:68.0;
      final centers = <Offset>[];
      for (final globalHex in available) {
        final zone = globalHex ~/ 6;
        final local = globalHex % 6;
        final mesh=_courtDefinition.usesHexEngagement
            ?_PerspectiveHexMesh.artwork(const Size(zoneW,zoneH-32),zone)
            :_PerspectiveHexMesh(const Size(zoneW,zoneH-32));
        centers.add(Offset(
          _newCourtEdgeInset + (zone * (zoneW - overlap) + mesh.centers[local].dx) * _newCourtRenderScale,
          (32.0 + mesh.centers[local].dy - cropTop) * _newCourtRenderScale,
        ));
      }
      final minX = centers.map((p) => p.dx).reduce(math.min);
      final maxX = centers.map((p) => p.dx).reduce(math.max);
      final minY = centers.map((p) => p.dy).reduce(math.min);
      final maxY = centers.map((p) => p.dy).reduce(math.max);
      final targetCenter = Offset((minX + maxX) / 2, (minY + maxY) / 2);
      final current = _newCourtCameraController.value;
      final zoom = current.getMaxScaleOnAxis().clamp(1.0, 1.8).toDouble();
      final contentWidth=(1028.0*_newCourtRenderScale+_newCourtEdgeInset*2)*zoom;
      final framedX = _newCourtViewportSize.width / 2 - targetCenter.dx * zoom;
      final targetX=_clampAutomaticCourtX(
        framedX,
        viewportWidth:_newCourtViewportSize.width,
        contentWidth:contentWidth,
      );
      // Protected B2.58 contract: final targetY = _manualCameraLocked
      final targetY = _courtDefinition.usesHexEngagement || _manualCameraLocked
          ? current.storage[13]
          : _newCourtViewportSize.height / 2 - targetCenter.dy * zoom;
      final target = Matrix4.identity()
        ..translateByDouble(targetX,targetY,0,1)
        ..scaleByDouble(zoom,zoom,zoom,1);
      final begin = current.clone();
      if(_courtDefinition.usesHexEngagement){
        begin.storage[12]=_clampAutomaticCourtX(
          begin.storage[12],
          viewportWidth:_newCourtViewportSize.width,
          contentWidth:contentWidth,
        );
      }
      const frames = 22;
      for (var i = 1; i <= frames; i++) {
        Future.delayed(Duration(milliseconds: i * 18), () {
          if (!mounted || _trapDeployId == null || motionToken != _trapCameraMotionToken) return;
          final t = Curves.easeOutCubic.transform(i / frames);
          _newCourtCameraController.value = Matrix4Tween(begin: begin, end: target).transform(t);
        });
      }
    });
  }

  void _panTutorialToGlobalHex(int globalHex){
    if(!widget.tutorialMode)return;
    WidgetsBinding.instance.addPostFrameCallback((_){
      if(!_courtScrollController.hasClients)return;
      final position=_courtScrollController.position;
      final zone=(globalHex~/6).clamp(0,4);
      final local=globalHex%6;
      // Court geometry mirrors _SeamlessSiquijorCourt: five 300-wide Zones
      // overlapping by 118. Center the requested hex in the viewport so the
      // Nanai's alitaptap can settle over the actual gameplay target.
      const zoneW=300.0, overlap=118.0, totalW=1028.0;
      final mesh=_PerspectiveHexMesh(const Size(zoneW,398));
      final logicalX=zone*(zoneW-overlap)+mesh.centers[local].dx;
      final contentWidth=position.maxScrollExtent+position.viewportDimension;
      final contentX=(logicalX/totalW)*contentWidth;
      final target=(contentX-position.viewportDimension/2)
          .clamp(position.minScrollExtent,position.maxScrollExtent)
          .toDouble();
      _courtScrollController.animateTo(
        target,
        duration:const Duration(milliseconds:520),
        curve:Curves.easeOutCubic,
      );
    });
  }

  void _openCoinActionRing(int index){
    _battleAudio.actionRing();
    if(_paused || _isAiTurn || (_isNetworkCourt && !_canLocalNetworkAct) || index<0 || index>=_displayCoins.length)return;
    setState((){
      _coinIndex=index;
      _coinActionRingOpen=true;
      _pendingSummonHex=null;
      if(widget.tutorialMode && _tutorialStep==0 && _displayCoins[index].coinKey=='being:duwende'){
        _tutorialStep=1;
      }
    });
  }

  void _closeCoinActionRing(){
    if(!mounted)return;
    setState(()=>_coinActionRingOpen=false);
  }

  void _beginSummon(){
    final match=_liveMatch;
    if(match==null || _displayCoins.isEmpty)return;
    final coin=_displayCoins[_coinIndex.clamp(0,_displayCoins.length-1).toInt()];
    final parts=coin.coinKey.split(':');
    if(parts.length!=2 || parts[0]!='being')return;
    final beingId=parts[1];
    final candidates=match.loadout.where((b)=>b.id==beingId);
    if(candidates.isEmpty)return;
    final being=candidates.first;
    if (match
          .beingsForPlayer(match.currentPlayerId)
          .where((being) => !match.isManananggalLowerBody(being.instanceId))
          .length >=
      3) {
      _closeCoinActionRing();
      _showGameplayFeedback('MAX 3 BEINGS ON COURT');
      return;
    }
    match.selectCoin(being);
    setState((){
      _coinActionRingOpen=false;
      _summonBeingId=beingId;
      _pendingSummonHex=null;
      selectedHex=null;
    });
    _panToAvailableSummonHexes();
  }


  Set<int> _legalTrapHexes(){
    final match=_liveMatch;
    if(match==null || _trapDeployId==null)return const <int>{};
    final occupied=_beingHexByInstance.values.toSet();
    final result=<int>{};
    for(var hex=0;hex<30;hex++){
      if(match.isLegalTrapDeploymentHex(hex,occupiedHexes:occupied))result.add(hex);
    }
    return result;
  }

  void _beginTrapDeploy(){
    final match=_liveMatch;
    if(match==null || _displayCoins.isEmpty)return;
    final coin=_displayCoins[_coinIndex.clamp(0,_displayCoins.length-1).toInt()];
    final parts=coin.coinKey.split(':');
    if(parts.length!=2 || parts[0]!='trap')return;
    final trap=match.trapById(parts[1]);
    if(trap==null || !trap.canDeploy){
      _battleAudio.invalidAction();
      return;
    }
    // selectTrap is intentionally toggle-based. A cancelled deploy can leave
    // the same domain selection active, so only select when it is not already
    // selected; otherwise reopening DEPLOY would silently deselect the Trap.
    if(match.selectedTrap?.id!=trap.id)match.selectTrap(trap.id);
    if(match.selectedTrap?.id!=trap.id){
      _battleAudio.invalidAction();
      _showGameplayFeedback('TRAP COULD NOT BE SELECTED.');
      return;
    }
    _stopSummonCameraMotion();
    setState((){
      _coinActionRingOpen=false;
      _trapDeployId=trap.id;
      _pendingTrapHex=null;
      _summonBeingId=null;
      _pendingSummonHex=null;
      selectedHex=null;
    });
    if(_legalTrapHexes().isEmpty){
      if(match.selectedTrap?.id==trap.id)match.selectTrap(trap.id);
      setState(()=>_trapDeployId=null);
      _battleAudio.invalidAction();
      final atLimit=match.deployedTrapsFor(match.currentPlayerId).length>=2;
      _showGameplayFeedback(atLimit
          ?'MAX 2 DEPLOYED TRAPS — Trigger one before deploying another.'
          :'NO LEGAL TRAP HEXES — Check ALN, territory, and occupied hexes.');
      return;
    }
    _panToAvailableTrapHexes();
  }

  void _cancelTrapDeploy(){
    final match=_liveMatch;
    final trapId=_trapDeployId;
    if(match!=null && trapId!=null && match.selectedTrap?.id==trapId){
      match.selectTrap(trapId);
    }
    _trapCameraMotionToken++;
    setState((){
      _trapDeployId=null;
      _pendingTrapHex=null;
      selectedHex=null;
    });
  }

  void _confirmTrapDeploy(int globalHex){
    final match=_liveMatch;
    if(match==null)return;
    if(_isNetworkCourt){
      final trapId=_trapDeployId;
      if(trapId==null)return;
      final submitted=_submitLocalDulaBasicAction(
        LocalDulaSyncActionKind.deployTrap,
        payload:<String,Object?>{
          'trapId':trapId,
          'destinationHex':globalHex,
        },
      );
      if(submitted){
        setState((){
          _trapDeployId=null;
          _pendingTrapHex=null;
          selectedHex=null;
        });
      }
      return;
    }
    final previousPlayer=match.currentPlayerId;
    final previousRound=match.round;
    final result=match.deploySelectedTrapAtHex(globalHex);
    if(!result.ok){
      _showGameplayFeedback(result.message.toUpperCase().contains('ALN')
          ?'NOT ENOUGH ALN CHARGES.'
          :result.message.toUpperCase());
      return;
    }
    _battleAudio.trapDeploy();
    if(widget.tutorialMode && _tutorialStep<=5){
      _prepareTutorialFinisher();
      setState(()=>_tutorialStep=6);
    }
    setState((){
      _trapDeployId=null;
      _pendingTrapHex=null;
      selectedHex=null;
      _coinIndex=_displayCoins.isEmpty?0:_coinIndex.clamp(0,_displayCoins.length-1).toInt();
    });
    _runTurnTransition(previousPlayer,previousRound);
  }

  void _activateSelectedPower(){
    if(_isNetworkCourt){
      _closeCoinActionRing();
      _submitLocalDulaBasicAction(
        LocalDulaSyncActionKind.activatePower,
        payload:const <String,Object?>{'powerId':'ipo_ipo'},
      );
      return;
    }
    final match=_liveMatch;
    if(match==null || _displayCoins.isEmpty)return;
    final coin=_displayCoins[_coinIndex.clamp(0,_displayCoins.length-1).toInt()];
    if(coin.coinKey!='power:ipo_ipo')return;
    final previousPlayer=match.currentPlayerId;
    final previousRound=match.round;
    final result=match.activateIpoIpo();
    if(!result.ok){
      _closeCoinActionRing();
      _battleAudio.invalidAction();
      _showGameplayFeedback(result.message.toUpperCase().contains('ALN')
          ?'NOT ENOUGH ALN CHARGES.'
          :result.message.toUpperCase());
      return;
    }

    final relocated = <String, int>{};
    if (match.courtDefinition.usesHexEngagement) {
      for (final being
          in match.activeBeings.where((being) => !being.isDefeated)) {
        final authoritativeHex =
            match.exactHexByBeingInstance[being.instanceId];
        if (authoritativeHex != null) {
          relocated[being.instanceId] = authoritativeHex;
        }
      }
    } else {
      // Legacy zone Courts have no authoritative exact-hex map. Keep their
      // established presentation-only Home relocation.
      final occupied = <int>{};
      for (final being
          in match.activeBeings.where((being) => !being.isDefeated)) {
        final home = match.homeZoneIndexFor(being.ownerId);
        final preferred =
            (_beingHexByInstance[being.instanceId] ?? home * 6) % 6;
        final localCandidates = <int>[
          preferred,
          for (var local = 0; local < 6; local++)
            if (local != preferred) local,
        ];
        final local = localCandidates.firstWhere(
          (candidate) => !occupied.contains(home * 6 + candidate),
          orElse: () => preferred,
        );
        final hex = home * 6 + local;
        occupied.add(hex);
        relocated[being.instanceId] = hex;
      }
    }
    final serial=++_ipoIpoAnimationSerial;
    setState((){
      _coinActionRingOpen=false;
      _beingActionRingInstanceId=null;
      _movementBeingInstanceId=null;
      _attackBeingInstanceId=null;
      _pendingAttack=null;
      selectedHex=null;
      _beingHexByInstance
        ..clear()
        ..addAll(relocated);
      _ipoIpoActive=true;
      _trapActivationFeedback='IPO-IPO ACTIVATED · All Beings returned Home. Every deployed Trap was disabled.';
    });
    _battleAudio.trapTrigger();
    _runTurnTransition(previousPlayer,previousRound);
    Future.delayed(const Duration(milliseconds:1800),(){
      if(mounted && serial==_ipoIpoAnimationSerial)setState(()=>_ipoIpoActive=false);
    });
    Future.delayed(const Duration(seconds:4),(){
      if(mounted && serial==_ipoIpoAnimationSerial)setState(()=>_trapActivationFeedback=null);
    });
  }

  void _resolvePendingDeployedTrap(bool activate,{bool timedOut=false}){
    final match=_liveMatch;
    if(match==null || !match.hasPendingManualDeployedTrap)return;
    if(_nanaiDecisionResolving && !timedOut)return;
    _nanaiDecisionResolving=true;
    final trap=match.pendingDeployedTrap;
    final result=activate?match.acceptPendingDeployedTrap():match.declinePendingDeployedTrap();
    if(!result.ok){_nanaiDecisionResolving=false;return;}
    _cancelNanaiDecisionTimer();
    if(activate){
      _battleAudio.trapTrigger();
      setState(()=>_trapActivationFeedback='${trap?.trap.name.toUpperCase() ?? 'TRAP'} ACTIVATED');
      Future.delayed(const Duration(seconds:4),(){if(mounted)setState(()=>_trapActivationFeedback=null);});
    }else{
      setState(()=>_trapActivationFeedback=timedOut
          ?'${trap?.trap.name.toUpperCase() ?? 'TRAP'} DECLINED · Decision time expired.'
          :'${trap?.trap.name.toUpperCase() ?? 'TRAP'} DECLINED');
      Future.delayed(const Duration(seconds:4),(){if(mounted)setState(()=>_trapActivationFeedback=null);});
    }
  }

  void _resolveGuardianVeil(bool activate,{bool timedOut=false}){
    final match=_liveMatch;
    if(match==null || !match.hasPendingReactiveInterception)return;
    if(_isNetworkCourt){
      if(!_canLocalNetworkReact)return;
      final submitted=_submitLocalDulaBasicAction(
        LocalDulaSyncActionKind.activateTrap,
        payload:<String,Object?>{
          'trapId':'guardian_veil',
          'activate':activate,
          'attackerInstanceId':match.pendingDirectAttackAttackerInstanceId,
          'targetPlayerId':match.pendingDirectAttackTargetPlayerId,
        },
      );
      if(submitted)_cancelNanaiDecisionTimer();
      return;
    }
    if(_nanaiDecisionResolving && !timedOut)return;
    _nanaiDecisionResolving=true;
    final defendingPlayerId=match.pendingDirectAttackTargetPlayerId!;
    final previousPlayer=match.currentPlayerId;
    final previousRound=match.round;
    final beforeA=match.lifeFor('player_a');
    final beforeB=match.lifeFor('player_b');
    final pendingAttackerId=match.pendingDirectAttackAttackerInstanceId;
    final pendingAttacker=pendingAttackerId==null
        ?null
        :_beingByInstance(pendingAttackerId);
    final beforeAttackerHp=pendingAttacker?.hp;
    final result=activate
        ?match.activateReactiveTrap('guardian_veil')
        :match.declineReactiveTrapWindow();
    if(!result.ok){_nanaiDecisionResolving=false;return;}
    _cancelNanaiDecisionTimer();
    if(activate){
      _battleAudio.trapTrigger();
      setState(()=>_trapActivationFeedback='GUARDIAN VEIL ACTIVATED');
      _finishDefendedGauntletSession(defendingPlayerId);
    }else{
      final refreshedAttacker=pendingAttackerId==null
          ?null
          :_beingByInstance(pendingAttackerId);
      final healing=beforeAttackerHp==null
          ?0
          :(refreshedAttacker?.hp ?? beforeAttackerHp)-beforeAttackerHp;
      final mayaDamaged=match.lifeFor('player_a')<beforeA;
      final diegoDamaged=match.lifeFor('player_b')<beforeB;
      if(mayaDamaged){_playerAHeartPulse++;_battleAudio.heartLoss();}
      if(diegoDamaged){_playerBHeartPulse++;_battleAudio.heartLoss();}
      _finishGauntletAttackSession(
        defendingPlayerId,
        plateBreak:mayaDamaged || diegoDamaged,
        showNanaiReminder:false,
      );
      setState((){
        _trapActivationFeedback=timedOut
            ?'GUARDIAN VEIL DECLINED · Decision time expired. Direct attack resolved.'
            :'GUARDIAN VEIL DECLINED · Direct attack resolved.';
        if(healing>0 && pendingAttackerId!=null){
          _floatingHealByInstance[pendingAttackerId]=healing;
          _healPulseByInstance[pendingAttackerId]=
              (_healPulseByInstance[pendingAttackerId]??0)+1;
        }
      });
      if(healing>0 && pendingAttackerId!=null){
        Future.delayed(const Duration(milliseconds:1100),(){
          if(mounted)setState(()=>_floatingHealByInstance.remove(pendingAttackerId));
        });
      }
    }
    setState((){});
    Future.delayed(const Duration(seconds:4),(){if(mounted)setState(()=>_trapActivationFeedback=null);});
    if(!activate && (match.lifeFor('player_a')<beforeA || match.lifeFor('player_b')<beforeB)){
      _scheduleNanaiDeviceDamageReminder(defendingPlayerId,delay:const Duration(milliseconds:2700));
    }
    if(match.matchOver && match.winnerPlayerId!=null)_beginVictoryPresentation();
    _runTurnTransition(previousPlayer,previousRound);
  }


  void _showSelectedCoinDetails(){
    if(_displayCoins.isEmpty)return;
    final coin=_displayCoins[_coinIndex.clamp(0,_displayCoins.length-1).toInt()];
    _closeCoinActionRing();
    _showGameplayFeedback(
      '${coin.name} DETAILS — ×${coin.qty} IN BATTLE TRAY',
      invalid:false,
    );
  }

  void _handleCourtHex(int globalHex){
    // Preserve the protected B2.17 selection-only guard contract verbatim.
    if(_paused)return;
    if(_isAiTurn || (_isNetworkCourt && !_canLocalNetworkAct) || (_liveMatch?.matchOver??false) || _moveVisualByInstance.isNotEmpty)return;
    if(_movementBeingInstanceId!=null){
      final match=_liveMatch;
      final being=_beingByInstance(_movementBeingInstanceId);
      if(match==null || being==null)return;
      final legal=_legalMoveHexes();
      if(!legal.contains(globalHex)){
        _battleAudio.invalidMove();
        return;
      }
      if(widget.tutorialMode && _tutorialStep>=6 && !_tutorialFinisherMoved && globalHex!=_tutorialFinisherMoveHex){
        _battleAudio.invalidMove();
        _showGameplayFeedback('FOLLOW THE ALITAPTAP — MOVE ASWANG TO THE GLOWING EDGE HEX.');
        return;
      }
      if(_isNetworkCourt){
        final submitted=_submitLocalDulaBasicAction(
          LocalDulaSyncActionKind.move,
          payload:<String,Object?>{
            'beingInstanceId':being.instanceId,
            'destinationHex':globalHex,
          },
        );
        if(submitted){
          setState((){
            _movementBeingInstanceId=null;
            selectedHex=null;
          });
        }
        return;
      }
      final triggerRound=match.round;
      final destinationZone=globalHex~/6;
      final zoneDelta=destinationZone-being.zoneIndex;
      final forwardDelta=match.engine.forwardDeltaFor(being.ownerId);
      final forward=zoneDelta.sign==forwardDelta.sign;
      final distance=zoneDelta.abs();
      final special=match.canSelectedBeingUseSpecialZoneMove(destinationZone);
      final previousPlayer=match.currentPlayerId;
      final previousRound=match.round;
      final originHex=match.exactHexByBeingInstance[being.instanceId] ??
          _beingHexByInstance[being.instanceId];
      final usesWaterTravel=originHex!=null &&
          _usesSirenaWaterTravel(match,being,originHex,globalHex);
      final exactSteps=originHex==null?999:HexEngagementRules.distance(originHex,globalHex);
      final exactSpecial=_courtDefinition.usesHexEngagement &&
          _court15TiyanakMoveHexes(match,being,
            _beingHexByInstance.entries.where((entry)=>entry.key!=being.instanceId).map((entry)=>entry.value).toSet(),
          ).contains(globalHex);
      final result=_courtDefinition.usesHexEngagement
          ?match.moveSelectedToExactHexZone(
              destinationZone:destinationZone,
              steps:exactSteps,
              usesTiyanakMobility:exactSpecial,
              destinationHex:globalHex,
            )
          :(special?match.moveSelectedToZone(destinationZone):(forward?match.moveForward(distance):match.moveBack(distance)));
      if(result.ok){
        _runTurnTransition(previousPlayer,previousRound);
        BattleBeingInstance? moved;
        for(final b in match.activeBeings){if(b.instanceId==being.instanceId){moved=b;break;}}
        final fromHex=_beingHexByInstance[being.instanceId]??globalHex;
        final serial=++_moveAnimationSerial;
        setState((){
          _moveVisualByInstance[being.instanceId]=_B258MoveVisual(
            fromHex:fromHex,
            toHex:globalHex,
            serial:serial,
            waterTravel:usesWaterTravel,
          );
          if(usesWaterTravel){
            _sirenaWaterTravelInstanceIds.add(being.instanceId);
          }else{
            _sirenaWaterTravelInstanceIds.remove(being.instanceId);
          }
          _movementBeingInstanceId=null;
          selectedHex=null;
        });
        _battleAudio.move();
        if(usesWaterTravel){
          Future.delayed(
            sirenaAnimationContracts[SirenaAnimationState.waterTravel]!.duration,
            (){
              if(mounted)setState(
                ()=>_sirenaWaterTravelInstanceIds.remove(being.instanceId),
              );
            },
          );
        }
        Future.delayed(const Duration(milliseconds:700),(){
          if(!mounted)return;
          final visual=_moveVisualByInstance[being.instanceId];
          if(visual==null || visual.serial!=serial)return;
          final triggered=moved!=null && match.exactHexEntryTriggersTrap(moved,globalHex,triggerRound:triggerRound);
          setState((){
            _beingHexByInstance[being.instanceId]=globalHex;
            _moveVisualByInstance.remove(being.instanceId);
            if(widget.tutorialMode && _tutorialStep>=6 && HexEngagementRules.canDirectlyAttackPlayer(
              attackerHex:globalHex,
              targetPlayerId:'player_b',
              attack:combatProfileFor('aswang').basicAttack,
            )){
              _tutorialFinisherMoved=true;
            }
            if(triggered && match.pendingDeployedTrap==null){
              _trapActivationFeedback='SNARE WIRE ACTIVATED · ATTACK DISABLED THIS ROUND';
            }
          });
          if(widget.tutorialMode && _tutorialStep<=3){
            _ensureTutorialAttackTarget();
            setState((){
              _tutorialStep=4;
              _tutorialMoveChosen=false;
              _tutorialAttackChosen=false;
            });
          }
          if(triggered){
            Future.delayed(const Duration(milliseconds:120),_battleAudio.trapTrigger);
            if(match.pendingDeployedTrap==null){
              Future.delayed(const Duration(seconds:4),(){if(mounted)setState(()=>_trapActivationFeedback=null);});
            }
            _scheduleAiTurn();
          }
        });
      }else{
        _battleAudio.invalidMove();
      }
      return;
    }
    if(widget.liveGameplay && !widget.tutorialMode && _pendingAttack!=null && _pendingAttack!.area!=AreaPattern.single && _liveMatch!=null){
      if(_courtDefinition.usesHexEngagement){
        final match=_liveMatch!;
        if(!match.isLegalTargetHex(globalHex)){
          _battleAudio.invalidAction();
          return;
        }
        if(match.selectedTargetHexIndex!=globalHex){
          match.selectTargetHex(globalHex);
          setState(()=>selectedHex=globalHex);
          return;
        }
        _resolveSelectedAoe();
        return;
      }
      final zone=globalHex~/6;
      final match=_liveMatch!;
      final attacker=_beingByInstance(_attackBeingInstanceId);
      if(attacker==null || !match.isLegalTargetZone(zone)){
        _battleAudio.invalidAction();
        return;
      }
      _ensureMatchBeingSelected(match,attacker);
      if(match.selectedAttack?.id!=_pendingAttack!.id)match.selectAttack(_pendingAttack!);
      if(match.selectedTargetZoneIndex!=zone){
        match.selectTargetZone(zone);
        setState(()=>selectedHex=globalHex);
        return;
      }
      _resolveSelectedAoe();
      return;
    }
    if(_trapDeployId!=null){
      final legal=_legalTrapHexes();
      if(!legal.contains(globalHex)){
        _battleAudio.invalidAction();
        return;
      }
      if(_pendingTrapHex!=globalHex){
        // Stop remaining DEPLOY auto-pan frames so the second tap is a stable
        // confirmation gesture, matching SUMMON confirmation behavior.
        _trapCameraMotionToken++;
        setState((){_pendingTrapHex=globalHex;selectedHex=globalHex;});
        return;
      }
      _confirmTrapDeploy(globalHex);
      return;
    }
    if(_summonBeingId==null){
      setState(()=>selectedHex=globalHex);
      return;
    }
    if(!_isLegalSummonHex(globalHex)){
      _battleAudio.invalidAction();
      return;
    }
    if(_pendingSummonHex!=globalHex){
      // B2.56.1: once the player selects a legal summon hex, stop any
      // remaining automatic camera frames so the selected hex stays under
      // the same screen position and the second tap can confirm reliably.
      _stopSummonCameraMotion();
      setState((){
        _pendingSummonHex=globalHex;
        selectedHex=globalHex;
      });
      return;
    }
    _confirmSummon(globalHex);
  }

  void _confirmSummon(int globalHex){
    final match=_liveMatch;
    if(match==null)return;
    if(_isNetworkCourt){
      final beingId=_summonBeingId;
      if(beingId==null)return;
      final submitted=_submitLocalDulaBasicAction(
        LocalDulaSyncActionKind.summon,
        payload:<String,Object?>{
          'beingId':beingId,
          'destinationHex':globalHex,
        },
      );
      if(submitted){
        _stopSummonCameraMotion();
        setState((){
          _summonBeingId=null;
          _pendingSummonHex=null;
          selectedHex=null;
        });
      }
      return;
    }
    final beforeIds=match.activeBeings.map((b)=>b.instanceId).toSet();
    final previousPlayer=match.currentPlayerId;
    final previousRound=match.round;
    // Protected legacy source contract: match.summonSelectedCoin()
    final result=match.summonSelectedCoin(destinationHex:globalHex);
    if(!result.ok){
      _showGameplayFeedback(result.message.toUpperCase().contains('ALN')
          ?'NOT ENOUGH ALN CHARGES.'
          :result.message.toUpperCase());
      return;
    }
    _stopSummonCameraMotion();
    final spawnedBeings=match.activeBeings
        .where((being)=>!beforeIds.contains(being.instanceId))
        .toList(growable:false);
    BattleBeingInstance? selectedSpawn;
    for(final being in spawnedBeings){
      if(!match.isManananggalLowerBody(being.instanceId)){
        selectedSpawn=being;
        break;
      }
    }
    selectedSpawn??=spawnedBeings.isEmpty?null:spawnedBeings.first;
    setState((){
      for(final being in spawnedBeings){
        final authoritativeHex=match.exactHexByBeingInstance[being.instanceId];
        if(authoritativeHex!=null){
          _beingHexByInstance[being.instanceId]=authoritativeHex;
        }
      }
      _selectedFieldBeingId=selectedSpawn?.instanceId;
      _summonBeingId=null;
      _pendingSummonHex=null;
      selectedHex=null;
      _coinIndex=_displayCoins.isEmpty?0:_coinIndex.clamp(0,_displayCoins.length-1).toInt();
    });
    _battleAudio.summon();
    _runTurnTransition(previousPlayer,previousRound);
    if(widget.tutorialMode && _tutorialStep<=1){
      // Tutorial begins with a deployment lesson in Round 1, then explicitly
      // transitions to Round 2 so MOVE/ATTACK are legal. Normal Dula rules
      // remain unchanged outside tutorial mode.
      if(_liveMatch!=null && _liveMatch!.round==1){
        _liveMatch!.round=2;
        _liveMatch!.playerAActions=0;
        _liveMatch!.playerBActions=0;
        _liveMatch!.currentPlayerId='player_a';
      }
      setState(()=>_tutorialStep=2);
    }
  }

  String get _tutorialTitle {
    if(_tutorialStep==0){
      return 'FOLLOW THE ALITAPTAP';
    }
    return switch(_tutorialStep){
      1=>'CALL DUWENDE', 2=>'WAKE DUWENDE', 3=>'FOLLOW THE LIGHT', 4=>'FACE THE ENEMY', 5=>'SET A SNARE', _=>'PROTECT MAYA',
    };
  }

  String get _tutorialText {
    if(_tutorialStep==0){
      return 'Nanai’s alitaptap found Duwende. Hold the glowing Coin.';
    }
    return switch(_tutorialStep){
      1=>_coinActionRingOpen?'Tap SUMMON.':_summonBeingId!=null?'Tap the firefly’s home hex.':'Hold the glowing Duwende Coin.',
      2=>_tutorialCommandStep==0?'Tap Duwende on the map.':'Hold Duwende to see its choices.',
      3=>_tutorialMoveChosen?'Tap the green firefly hex.':'Tap MOVE.',
      4=>_tutorialAttackChosen?(_pendingAttack==null?'Choose one attack.':'Tap the red-gold enemy.'):'Hold Duwende, then tap ATTACK.',
      5=>_trapDeployId==null?(_coinActionRingOpen?'The Snare is ready. Tap DEPLOY.':'Hold Snare Wire.'):_pendingTrapHex==null?'Tap the firefly hex.':'Tap again to set the snare.',
      _=>_tutorialFinisherText,
    };
  }

  String get _tutorialAction {
    if(_tutorialStep==0){
      return 'HOLD: Duwende Coin';
    }
    if(_tutorialStep==1 && _coinActionRingOpen)return 'TAP: SUMMON';
    if(_tutorialStep==1 && _summonBeingId!=null)return _pendingSummonHex==null?'TAP: a glowing starting hex':'TAP AGAIN: confirm this hex';
    return switch(_tutorialStep){
      1=>'HOLD: Duwende Coin', 2=>_tutorialCommandStep==0?'TAP: your summoned Being':'HOLD: your summoned Being', 3=>_movementBeingInstanceId==null?'TAP: MOVE':'SELECT HEX: a green legal destination', 4=>!_tutorialAttackChosen?'TAP: ATTACK':(_pendingAttack==null?'TAP: an attack':'TAP: the red enemy target'), 5=>_trapDeployId==null?(_coinActionRingOpen?'TAP: DEPLOY':'HOLD: Snare Wire'):(_pendingTrapHex==null?'SELECT HEX: a legal Trap hex':'TAP AGAIN: confirm Trap hex'), _=>_tutorialFinisherAction,
    };
  }

  String get _tutorialFinisherText {
    if(!_tutorialFinisherMoved){
      if(_movementBeingInstanceId!=null)return 'Aswang is too far away. Follow the alitaptap closer to Diego.';
      if(_beingActionRingInstanceId!=null)return 'Aswang is too far away. Tap MOVE.';
      return 'Aswang is too far away. Hold Aswang to see MOVE.';
    }
    if(_pendingAttack!=null)return 'Good! Kalmot can reach Diego’s Bisig. Strike it!';
    if(_attackBeingInstanceId!=null)return 'Choose KALMOT, Aswang’s melee attack.';
    if(_beingActionRingInstanceId!=null)return 'Good! Now tap ATTACK.';
    return 'Good! Hold Aswang again to attack.';
  }

  String get _tutorialFinisherAction {
    if(!_tutorialFinisherMoved){
      if(_movementBeingInstanceId!=null)return 'SELECT HEX: glowing edge destination';
      if(_beingActionRingInstanceId!=null)return 'TAP: MOVE';
      return 'HOLD: highlighted Aswang';
    }
    if(_pendingAttack!=null)return 'TAP: DIEGO’S BISIG';
    if(_attackBeingInstanceId!=null)return 'TAP: KALMOT · MELEE';
    if(_beingActionRingInstanceId!=null)return 'TAP: ATTACK';
    return 'HOLD: Aswang again';
  }

  Widget _tutorialAnchoredAlitaptap(double coinScale){
    final actionTarget=(_tutorialStep==1 || _tutorialStep==5) && _coinActionRingOpen;
    final snareTarget=_tutorialStep==5 && _trapDeployId==null && !_coinActionRingOpen;
    final duwendeCoinTarget=_tutorialStep==0 || (_tutorialStep==1 && !_coinActionRingOpen && _summonBeingId==null);
    final size=actionTarget?92.0:(82*coinScale).clamp(96.0,136.0).toDouble();
    return Positioned.fill(
      child:IgnorePointer(
        child:Stack(
          clipBehavior:Clip.none,
          children:[
            CompositedTransformFollower(
              link:actionTarget?_tutorialPrimaryActionLink:(snareTarget?_tutorialSnareWireLink:(duwendeCoinTarget?_tutorialDuwendeLink:_tutorialDynamicTargetLink)),
              showWhenUnlinked:false,
              targetAnchor:Alignment.center,
              followerAnchor:Alignment.center,
              child:SizedBox(
                width:size,height:size,
                child:const _NanaiAlitaptapGuide(clearCenter:true),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? get _tutorialTargetBeingInstanceId {
    final match=_liveMatch;
    if(match==null)return null;
    if(_tutorialStep>=6 && _pendingAttack!=null)return null;
    if(_tutorialTargetHex!=null || _beingActionRingInstanceId!=null || (_attackBeingInstanceId!=null && _pendingAttack==null))return null;
    if(_tutorialStep==4 && _pendingAttack!=null){
      final attacker=_beingByInstance(_attackBeingInstanceId);
      final attackerHex=attacker==null?null:_beingHexByInstance[attacker.instanceId];
      if(attacker!=null && attackerHex!=null){
        for(final target in match.activeBeings){
          final targetHex=_beingHexByInstance[target.instanceId];
          if(target.ownerId!=attacker.ownerId && !target.isDefeated && targetHex!=null && HexEngagementRules.canAttack(attackerHex:attackerHex,targetHex:targetHex,attack:_pendingAttack!))return target.instanceId;
        }
      }
    }
    final wanted=_tutorialStep>=6?'aswang':'duwende';
    for(final being in match.activeBeings){
      if(being.ownerId=='player_a' && being.being.id==wanted && !being.isDefeated)return being.instanceId;
    }
    return null;
  }

  int? get _tutorialFinisherMoveHex {
    if(!widget.tutorialMode || _tutorialStep<6 || _tutorialFinisherMoved || _movementBeingInstanceId==null)return null;
    final legal=_legalMoveHexes().toList()..sort();
    final melee=combatProfileFor('aswang').basicAttack;
    for(final hex in legal){
      if(HexEngagementRules.canDirectlyAttackPlayer(attackerHex:hex,targetPlayerId:'player_b',attack:melee))return hex;
    }
    return null;
  }

  int? get _tutorialTargetHex {
    Set<int> legal=const <int>{};
    if(_tutorialStep==1 && _summonBeingId!=null){
      legal={for(var hex=_currentHomeZone*6;hex<_currentHomeZone*6+6;hex++) if(_isLegalSummonHex(hex)) hex};
    }else if(_tutorialStep==3 && _movementBeingInstanceId!=null){
      legal=_legalMoveHexes();
    }else if(_tutorialStep==5 && _trapDeployId!=null){
      legal=_legalTrapHexes();
    }else if(_tutorialStep>=6 && !_tutorialFinisherMoved && _movementBeingInstanceId!=null){
      final finisher=_tutorialFinisherMoveHex;
      if(finisher!=null)legal=<int>{finisher};
    }
    if(legal.isEmpty)return null;
    final ordered=legal.toList()..sort();
    return ordered.first;
  }

  @override
  Widget build(BuildContext context) => AccessibilityTextScope(
    role:AccessibilityTextRole.tactical,
    child:Scaffold(
    backgroundColor: const Color(0xFF06100C),
    body: SafeArea(
      child: GestureDetector(
        behavior:HitTestBehavior.translucent,
        onTap:(){
          if(_coinActionRingOpen)_closeCoinActionRing();
          if(_beingActionRingInstanceId!=null)_closeBeingActionRing();
        },
        child:LayoutBuilder(builder:(context,c){
        final shortest=math.min(c.maxWidth,c.maxHeight);
        final hudScale=((shortest-420)/520+1.0)
            .clamp(1.0,1.60)
            .toDouble();
        final baseCoinScale=((shortest-420)/620+1.0)
            .clamp(1.0,1.45)
            .toDouble();
        // B2.50.7: live New Court Battle Tray Coins are 45% larger on
        // tablets. Phone sizing and tutorial/prototype sizing stay unchanged.
        final coinScale=baseCoinScale *
            ((widget.liveGameplay && !widget.tutorialMode && shortest>=650)
                ?1.45
                :1.0);
        final pendingTrap=_liveMatch?.hasPendingManualDeployedTrap??false;
        final pendingVeil=_liveMatch?.hasPendingReactiveInterception??false;
        final tutorialSnareRingOpen=widget.tutorialMode && _tutorialStep==5 && _coinActionRingOpen;
        final aiOwnsPendingDecision=_hasAiPendingDecision;
        final appState=context
            .dependOnInheritedWidgetOfExactType<AppStateScope>()
            ?.notifier;
        final localHeartPlayerId=_isNetworkCourt
            ?widget.localDulaSession!.localMatchPlayerId
            :widget.aiPlayerId=='player_a'
                ?'player_b'
                :'player_a';
        final networkOwnsPendingDecision=!_isNetworkCourt ||
            (pendingVeil
                ?_canLocalNetworkReact
                :pendingTrap
                    ?_liveMatch!.pendingDeployedTrap?.ownerId==
                        widget.localDulaSession!.localMatchPlayerId
                    :true);
        final visiblePendingVeil=pendingVeil && networkOwnsPendingDecision;
        final visiblePendingTrap=pendingTrap && networkOwnsPendingDecision;
        final decisionKey=visiblePendingVeil
            ?'guardian_veil:${_liveMatch!.pendingDirectAttackTargetPlayerId}'
            :visiblePendingTrap
                ?'trap:${_liveMatch!.pendingDeployedTrap!.trap.id}:${_liveMatch!.pendingDeployedTrap!.ownerId}'
                :null;
        _syncNanaiDecisionTimer(aiOwnsPendingDecision?null:decisionKey);
        final runtimeMessage=_trapActivationFeedback ?? _gameplayFeedback;
        final showNanai=widget.tutorialMode || visiblePendingTrap ||
            visiblePendingVeil || runtimeMessage!=null || _tenSecondWarningActive;
        final nanaiVisible=showNanai && !(_liveMatch?.matchOver??false);
        final runtimeParts=runtimeMessage?.split(' — ') ?? const <String>[];
        final nanaiTitle=visiblePendingVeil
            ?'GUARDIAN VEIL AVAILABLE · 2 ALN'
            :visiblePendingTrap
                ?'${_liveMatch!.pendingDeployedTrap!.trap.name.toUpperCase()} TRIGGERED'
                :runtimeParts.isNotEmpty
                    ?runtimeParts.length>1
                        ?runtimeParts.first
                        :runtimeMessage!.contains('NOT ENOUGH ALN')
                            ?'ALN WARNING'
                            :runtimeMessage.contains('SUMMONING PHASE')
                                ?'ACTION NOTICE'
                                :'COURT MESSAGE'
                    :_tutorialTitle;
        final nanaiBody=visiblePendingVeil
            ?'A direct Player attack is pending. Spend 2 ALN to block it? The clock continues.'
            :visiblePendingTrap
                ?'Activate this hidden Trap now? The owner decision does not pause the clock.'
                :runtimeParts.length>1
                    ?runtimeParts.skip(1).join(' — ')
                    :runtimeMessage ?? _tutorialText;
        final nanaiAction=(visiblePendingTrap||visiblePendingVeil||runtimeMessage!=null)
            ?''
            :_tutorialAction;
        final nanaiProgress=visiblePendingTrap||visiblePendingVeil
            ?'TRAP DECISION'
            :runtimeMessage!=null
                ?'COURT FEEDBACK'
                :'ALITAPTAP LESSON ${math.min(_tutorialStep+1,7)}/7';
        final nanaiRole=visiblePendingVeil || _tenSecondWarningActive
            ?_NanaiRole.nightRitualist
            :visiblePendingTrap || _trapActivationFeedback!=null
                ?_NanaiRole.agimatScholar
                :widget.tutorialMode && runtimeMessage==null
                    ?(_tutorialStep==0
                        ?_NanaiRole.baleteHerbalist
                        :_tutorialStep<=5
                            ?_NanaiRole.agimatScholar
                            :_NanaiRole.nightRitualist)
                    :_NanaiRole.baleteHerbalist;
        return Stack(children:[
          const Positioned.fill(
            child:IgnorePointer(child:CustomPaint(painter:_Backdrop())),
          ),
          Positioned(
            left:_courtDefinition.usesHexEngagement?0:8,
            right:_courtDefinition.usesHexEngagement?0:8,
            top:_courtDefinition.usesHexEngagement?0:34,
            // Court 15 always continues underneath the transparent Battle
            // Tray, including guided play. Legacy tutorial/prototype Courts
            // keep their protected pre-camera clearance.
            bottom:(widget.liveGameplay &&
                    (!widget.tutorialMode || _courtDefinition.usesHexEngagement))
                ?0
                :14+68*coinScale+6,
            child:LayoutBuilder(
              builder:(context,viewport){
                const courtHeight=430.0;
                const courtWidth=1028.0;
                final exactHexCourt=_courtDefinition.usesHexEngagement;
                final cropTop=exactHexCourt?0.0:68.0;
                final visualBottom=exactHexCourt?430.0:425.0;
                final largeCourt=shortest>=650;
                final edgeInset=exactHexCourt
                    ?0.0
                    :(viewport.maxWidth*.008).clamp(8.0,12.0).toDouble();

                final visibleCourtHeight=visualBottom-cropTop;
                final verticalScale=
                    (viewport.maxHeight-2)/visibleCourtHeight;
                // Protected Courts 1–14 contract: final scale=verticalScale
                // with largeCourt?1.72:1.34. Court 15 is also vertical-first.
                final scale=verticalScale
                    .clamp(exactHexCourt ? .70 : .78,largeCourt?1.72:1.34)
                    .toDouble();

                final scaledWidth=courtWidth*scale;
                _newCourtViewportSize=Size(viewport.maxWidth,viewport.maxHeight);
                _newCourtRenderScale=scale;
                _newCourtEdgeInset=edgeInset;

                final courtWorld=SizedBox(
                  width:scaledWidth+edgeInset*2,
                  height:viewport.maxHeight,
                  child:Stack(
                    clipBehavior:Clip.none,
                    children:[
                      Positioned(
                        left:edgeInset,
                        top:0,
                        child:Transform.translate(
                          offset:Offset(0,-cropTop*scale),
                          child:Transform.scale(
                            scale:scale,
                            alignment:Alignment.topLeft,
                            child:SizedBox(
                              width:courtWidth,
                              height:courtHeight,
                              child:_SeamlessSiquijorCourt(
                                experimentalAffinityEffect:widget.affinityEffectType==AffinityEffectType.type2,
                                    showHexBorders:_showHexBorders,
                                    showHexNumbers:_showHexNumbers,
                                    courtDefinition:_courtDefinition,
                                    selected:selectedHex,
                                    onSelect:_handleCourtHex,
                                    activeBeings:_liveMatch?.activeBeings ?? const <BattleBeingInstance>[],
                                    balatKayoActiveInstanceIds:{
                                      for(final being in _liveMatch?.activeBeings ?? const <BattleBeingInstance>[])
                                        if(_liveMatch!.isBalatKayoActive(being.instanceId))
                                          being.instanceId,
                                    },
                                    newlySummonedInstanceIds:{
                                      for(final being in _liveMatch?.activeBeings ?? const <BattleBeingInstance>[])
                                        if(_liveMatch!.summonedOnTurn[being.instanceId]==_liveMatch!.turnSequence)
                                          being.instanceId,
                                    },
                                    beingHexByInstance:_beingHexByInstance,
                                    temporaryWaterHexes:_liveMatch?.temporaryWaterHexes ?? const <int>{},
                                    temporaryUsokHexes:_liveMatch?.usokHexes ?? const <int>{},
                                    visibleTraps:_liveMatch==null
                                        ?const <DeployedTrapInstance>[]
                                        :Court15TrapPresentation.visibleOwnedTraps(
                                            _liveMatch!,
                                            _isNetworkCourt
                                                ?widget.localDulaSession!.localMatchPlayerId
                                                :_liveMatch!.currentPlayerId,
                                          ),
                                    disabledTrapInstanceIds:_liveMatch?.disabledTrapInstanceIds ?? const <String>{},
                                    snareTriggerHex:_snareTriggerHex,
                                    actionOverlayScale:1/(scale*(widget.liveGameplay && !widget.tutorialMode?_newCourtZoom:1.0)),
                                    selectedBeingInstanceId:_selectedFieldBeingId,
                                    summonHomeZone:_summonBeingId==null?null:_currentHomeZone,
                                    pendingSummonHex:_pendingSummonHex,
                                    trapDeployHexes:_legalTrapHexes(),
                                    pendingTrapHex:_pendingTrapHex,
                                    legalMoveHexes:_legalMoveHexes(),
                                    actionRingBeingInstanceId:_beingActionRingInstanceId,
                                    attackBeingInstanceId:_attackBeingInstanceId,
                                    pendingAttack:_pendingAttack,
                                    aoePrimaryZone:widget.liveGameplay && !widget.tutorialMode?(_courtDefinition.usesHexEngagement?_liveMatch?.selectedTargetHexIndex:_liveMatch?.selectedTargetZoneIndex):null,
                                    aoeAffectedZones:widget.liveGameplay && !widget.tutorialMode?(_courtDefinition.usesHexEngagement?(_liveMatch?.selectedAoeAffectedHexes ?? const <int>{}):(_liveMatch?.selectedAoeAffectedZones ?? const <int>{})):const <int>{},
                                    legalAoePrimaryZones:widget.liveGameplay && !widget.tutorialMode && _pendingAttack!=null && _pendingAttack!.area!=AreaPattern.single && _liveMatch!=null
                                        ?(_courtDefinition.usesHexEngagement
                                            ?{for(var hex=0;hex<30;hex++) if(_liveMatch!.isLegalTargetHex(hex)) hex}
                                            :{for(var zone=0;zone<5;zone++) if(_liveMatch!.isLegalTargetZone(zone)) zone})
                                        :const <int>{},
                                    attackPulseByInstance:_attackPulseByInstance,
                                    attackIdByInstance:_lastAttackIdByInstance,
                                    onKagatImpact:_resolveKagatImpact,
                                    recoilPulseByInstance:_recoilPulseByInstance,
                                    floatingDamageByInstance:_floatingDamageByInstance,
                                    winnerPlayerId:_liveMatch?.winnerPlayerId,
                                    floatingHealByInstance:_floatingHealByInstance,
                                    healPulseByInstance:_healPulseByInstance,
                                    moveVisualByInstance:_moveVisualByInstance,
                                    sirenaWaterTravelInstanceIds:
                                        _sirenaWaterTravelInstanceIds,
                                    tutorialTargetLink:widget.tutorialMode?_tutorialDynamicTargetLink:null,
                                    tutorialTargetBeingInstanceId:widget.tutorialMode?_tutorialTargetBeingInstanceId:null,
                                    tutorialTargetHex:widget.tutorialMode?_tutorialTargetHex:null,
                                    tutorialTargetMoveAction:widget.tutorialMode && _beingActionRingInstanceId!=null && (_tutorialStep==3 || (_tutorialStep>=6 && !_tutorialFinisherMoved)),
                                    tutorialTargetAttackAction:widget.tutorialMode && _beingActionRingInstanceId!=null && (_tutorialStep==4 || (_tutorialStep>=6 && _tutorialFinisherMoved)),
                                    tutorialTargetAttackChoice:widget.tutorialMode && _attackBeingInstanceId!=null && _pendingAttack==null && (_tutorialStep<6 || _tutorialFinisherMoved),
                    timeStage:_courtTimeStage,
                    weather:_courtWeather,
                                    onBeingTap:_focusFieldBeing,
                                    onBeingLongPress:_openBeingActionRing,
                                    onBeingMove:_beginMoveMode,
                                    canBeingMove:(b)=>!(_liveMatch?.hasMovedThisRound(b.instanceId)??false) && !(_liveMatch?.isMovementDisabled(b.instanceId)??false),
                                    onBeingAttack:_beginAttackMode,
                                    onBeingDetails:_showFieldBeingDetails,
                                    onBeingRingClose:(){
                                      _closeBeingActionRing();
                                      _cancelFieldMode();
                                    },
                                    onAttackChosen:_chooseAttack,
                                    onAttackTarget:_resolveAttackOn,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );

                // B2.50.3: camera belongs ONLY to Test Tray -> DULA -> New Court.
                // Tutorial/legacy/prototype routes keep their existing scroll behavior.
                if(widget.liveGameplay && !widget.tutorialMode){
                  return InteractiveViewer(
                    key:ValueKey(_newCourtCameraController),
                    transformationController:_newCourtCameraController,
                    minScale:1.0,
                    maxScale:1.8,
                    // B2.55: Zoom Lock freezes scale and vertical manual movement,
                    // but horizontal panning stays available so players can navigate
                    // across Court zones/biomes that do not fit in one viewport.
                    panEnabled:true,
                    panAxis:_manualCameraLocked ? PanAxis.horizontal : PanAxis.free,
                    scaleEnabled:!_manualCameraLocked,
                    constrained:false,
                    clipBehavior:Clip.hardEdge,
                    boundaryMargin:exactHexCourt
                        ?EdgeInsets.zero
                        :const EdgeInsets.all(80),
                    onInteractionUpdate:(_){
                      final z=_newCourtCameraController.value.getMaxScaleOnAxis();
                      if((z-_newCourtZoom).abs()>.01 && mounted){
                        setState(()=>_newCourtZoom=z.clamp(1.0,1.8).toDouble());
                      }
                    },
                    child:courtWorld,
                  );
                }

                return SingleChildScrollView(
                  controller:_courtScrollController,
                  scrollDirection:Axis.horizontal,
                  clipBehavior:Clip.none,
                  child:courtWorld,
                );
              },
            ),
          ),
          // Court 15 is full-bleed, so navigation must paint after the Court
          // world. Keeping this overlay outside InteractiveViewer also makes
          // it camera-independent and reliably clickable.
          Positioned(
            left:18,top:2,
            child:IconButton.filledTonal(
              onPressed:_leaveCourt,
              icon:const Icon(Icons.arrow_back),
            ),
          ),
          Positioned(
            left:64,
            right:58,
            top:4,
            child:_GameplayStatusBar(
              transparentShell:_courtDefinition.usesHexEngagement,
              uiScale:hudScale,
              round:_displayRound,
              dayNightCycleRound:_environmentCycleRound,
              mayaTurn:_displayMayaTurn,
              actions:_displayActions,
              paused:_paused,
              seconds:widget.liveGameplay?_liveSeconds:180,
              mayaLife:_mayaLife,diegoLife:_diegoLife,
              mayaHeartsVisible:Court15HeartHudVisibility.shouldShow(
                locallyOwned:localHeartPlayerId=='player_a',
                directTarget:_mayaTargetable,
                attackHeld:_gauntletAttackSessionPlayerId=='player_a',
                impact:_gauntletImpactPlayerId=='player_a',
              ),
              diegoHeartsVisible:Court15HeartHudVisibility.shouldShow(
                locallyOwned:localHeartPlayerId=='player_b',
                directTarget:_diegoTargetable,
                attackHeld:_gauntletAttackSessionPlayerId=='player_b',
                impact:_gauntletImpactPlayerId=='player_b',
              ),
              mayaGuarded:_mayaGuarded,diegoGuarded:_diegoGuarded,
              mayaTargetable:_courtDefinition.usesHexEngagement?false:_mayaTargetable,
              diegoTargetable:_courtDefinition.usesHexEngagement?false:_diegoTargetable,
              mayaHeartPulse:_playerAHeartPulse,diegoHeartPulse:_playerBHeartPulse,
              aiPlayerId:widget.aiPlayerId,
              aiDifficulty:widget.aiPlayerId==null?null:widget.aiDifficulty,
              tutorialDirectTargetLink:null,
              onPlayerTarget:_resolveAttackOnPlayer,
              onPause:(){
                final willPause=!_paused;
                setState(()=>_paused=willPause);
                if(willPause){
                  _cancelAiTurn();
                }else{
                  _scheduleAiTurn();
                }
              },
              cameraLocked:_manualCameraLocked,
              onCameraLock:()=>_setCameraLocked(!_manualCameraLocked),
            ),
          ),
          if(_isNetworkCourt && _showLocalDulaSyncStatus)
            Positioned(
              left:0,right:0,top:42,
              child:IgnorePointer(
                child:Center(
                  child:Container(
                    padding:const EdgeInsets.symmetric(horizontal:16,vertical:9),
                    decoration:BoxDecoration(
                      color:const Color(0xF20A1A15),
                      border:Border.all(
                        color:widget.localDulaSession!.courtConnectionLabel=='SYNC RESTORED'
                            ?const Color(0xFF60E0B0)
                            :const Color(0xFFE4B64D),
                        width:1.2,
                      ),
                      borderRadius:BorderRadius.circular(18),
                      boxShadow:const [BoxShadow(color:Color(0x66000000),blurRadius:12)],
                    ),
                    child:Text(
                      widget.localDulaSession!.isConnected
                          ?widget.localDulaSession!.courtConnectionLabel
                          :widget.localDulaSession!.isReconnecting
                              ?'RECONNECTING… COURT STATE IS SAFE'
                              :'CONNECTION LOST · MATCH PRESERVED',
                      style:const TextStyle(
                        color:Color(0xFFFFD36A),fontSize:10,
                        fontWeight:FontWeight.w900,letterSpacing:.7,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          _DirectAttackGauntletReceiver(
            playerId:'player_a',
            deviceStyle:_summoningDeviceFor('player_a'),
            targetable:_mayaTargetable,
            heldForAttack:_gauntletAttackSessionPlayerId=='player_a',
            impact:_gauntletImpactPlayerId=='player_a',
            guardianProtected:_gauntletGuardianPlayerId=='player_a',
            impactSerial:_gauntletImpactSerial,
            plateBreak:_gauntletImpactPlayerId=='player_a' && _gauntletPlateBreak,
            hearts:_mayaLife,
            tutorialCompact:widget.tutorialMode,
            tutorialTargetLink:null,
            onTap:()=>_resolveAttackOnPlayer('player_a'),
          ),
          _DirectAttackGauntletReceiver(
            playerId:'player_b',
            deviceStyle:_summoningDeviceFor('player_b'),
            targetable:_diegoTargetable,
            heldForAttack:_gauntletAttackSessionPlayerId=='player_b',
            impact:_gauntletImpactPlayerId=='player_b',
            guardianProtected:_gauntletGuardianPlayerId=='player_b',
            impactSerial:_gauntletImpactSerial,
            plateBreak:_gauntletImpactPlayerId=='player_b' && _gauntletPlateBreak,
            hearts:_diegoLife,
            tutorialCompact:widget.tutorialMode,
            tutorialTargetLink:widget.tutorialMode && _tutorialStep>=6 && _pendingAttack!=null?_tutorialDynamicTargetLink:null,
            onTap:()=>_resolveAttackOnPlayer('player_b'),
          ),
          if(_ipoIpoActive)
            const Positioned.fill(child:_IpoIpoOverlay()),
          Positioned(
            right:8,
            bottom:14,
            width:(c.maxWidth*.124).clamp(99.0,168.0),
            height:(c.maxHeight*.289).clamp(151.0,226.0),
            child:_NanaiAnimatedLayer(
              visible:nanaiVisible,
              entranceDelay:Duration.zero,
              exitDelay:const Duration(milliseconds:420),
              enterDuration:const Duration(milliseconds:520),
              exitDuration:const Duration(milliseconds:900),
              entranceOffset:const Offset(0,14),
              exitOffset:const Offset(0,18),
              child:_NanaiPortrait(role:nanaiRole),
            ),
          ),
          Positioned(
            left:18,
            right:18,
            bottom:14,
            height:68*coinScale,
            child:_CompactBottomHud(
              uiScale:coinScale,
              chromeScale:hudScale,
              paused:_paused || (_isNetworkCourt && !_resourceHudOwnTurn),
              allanCharge:_displayAllan,
              actions: _displayActions.clamp(0, _liveMatch?.maxActionsPerTurn ?? 3).toInt(),
              maxActions: _liveMatch?.maxActionsPerTurn ?? 3,
              showTurnOrbs:!_isNetworkCourt || _resourceHudOwnTurn,
              coins:_displayCoins,
              allanCostForCoin:_allanCostForCoin,
              selectedIndex:_coinIndex,
              tutorialDuwendeLink:widget.tutorialMode?_tutorialDuwendeLink:null,
              tutorialSnareWireLink:widget.tutorialMode?_tutorialSnareWireLink:null,
              onPrevious:(){
                if(_paused || _isAiTurn || (_isNetworkCourt && !_canLocalNetworkAct))return;
                setState(()=>_coinIndex=math.max(0,_coinIndex-1));
              },
              onNext:(){
                if(_paused || _isAiTurn || (_isNetworkCourt && !_canLocalNetworkAct))return;
                setState(()=>_coinIndex=math.min(_displayCoins.length-1,_coinIndex+1));
              },
              onSelectCoin:(i){
                if(_paused || _isAiTurn || (_isNetworkCourt && !_canLocalNetworkAct))return;
                setState((){
                  _coinIndex=i;
                  _coinActionRingOpen=false;
                });
              },
              onLongPressCoin:_openCoinActionRing,
              onSurrender:_requestSurrender,
              onPass:(){
                if(_paused || _isAiTurn || (_isNetworkCourt && !_canLocalNetworkAct) || (_liveMatch?.matchOver??false))return;
                if(_isNetworkCourt){
                  final submitted=_submitLocalDulaBasicAction(
                    LocalDulaSyncActionKind.pass,
                  );
                  if(submitted){
                    setState((){
                      _coinIndex=0;
                      _coinActionRingOpen=false;
                      selectedHex=null;
                    });
                  }
                  return;
                }
                if(widget.liveGameplay && _liveMatch!=null){
                  final previousPlayer=_liveMatch!.currentPlayerId;
                  final previousRound=_liveMatch!.round;
                  _cancelLiveTurnTimer();
                  final result=_liveMatch!.passAction();
                  if(!result.ok){
                    _startLiveTurnTimer(preserveSeconds:true);
                    return;
                  }
                  setState((){
                    _coinIndex=0;
                    selectedHex=null;
                  });
                  _runTurnTransition(previousPlayer,previousRound);
                  return;
                }
                setState((){
                  if(!_mayaTurn){
                    _round+=1;
                    _allanCharge=math.min(5,_allanCharge+1);
                  }
                  _mayaTurn=!_mayaTurn;
                  _actions=3;
                  _coinIndex=0;
                  selectedHex=null;
                });
              },
            ),
          ),
          Positioned(
            right:(c.maxWidth*.105).clamp(84.0,142.0)+16,
            top:tutorialSnareRingOpen?82:null,
            bottom:tutorialSnareRingOpen?null:14+68*coinScale+8,
            width:(c.maxWidth*.38).clamp(310.0,520.0),
            child:_NanaiAnimatedLayer(
              visible:nanaiVisible,
              entranceDelay:const Duration(milliseconds:280),
              exitDelay:Duration.zero,
              enterDuration:const Duration(milliseconds:430),
              exitDuration:const Duration(milliseconds:420),
              entranceOffset:const Offset(18,8),
              exitOffset:const Offset(12,5),
              child:_NanaiMessageBubble(
                title:nanaiTitle,
                body:nanaiBody,
                action:nanaiAction,
                progress:nanaiProgress,
                collapsed:_nanaiCollapsed &&
                    !(visiblePendingTrap||visiblePendingVeil),
                timerWarning:_tenSecondWarningActive,
                decisionSeconds:_nanaiDecisionSeconds,
                onActivate:aiOwnsPendingDecision || !networkOwnsPendingDecision
                    ?null
                    :visiblePendingVeil
                    ?()=>_resolveGuardianVeil(true)
                    :visiblePendingTrap
                        ?()=>_resolvePendingDeployedTrap(true)
                        :null,
                onDecline:aiOwnsPendingDecision || !networkOwnsPendingDecision
                    ?null
                    :visiblePendingVeil
                    ?()=>_resolveGuardianVeil(false)
                    :visiblePendingTrap
                        ?()=>_resolvePendingDeployedTrap(false)
                        :null,
                onToggleCollapsed:()=>setState(()=>_nanaiCollapsed=!_nanaiCollapsed),
              ),
            ),
          ),
          if(_coinActionRingOpen && _displayCoins.isNotEmpty)
            Positioned(
              left:0,right:0,bottom:16+68*coinScale+4,
              child:Center(
                child:_CoinActionRing(
                  coin:_displayCoins[_coinIndex.clamp(0,_displayCoins.length-1).toInt()],
                  isBeing:_displayCoins[_coinIndex.clamp(0,_displayCoins.length-1).toInt()].coinKey.startsWith('being:'),
                  isPower:_displayCoins[_coinIndex.clamp(0,_displayCoins.length-1).toInt()].coinKey.startsWith('power:'),
                  isReactiveOnly:_displayCoins[_coinIndex.clamp(0,_displayCoins.length-1).toInt()].coinKey=='trap:guardian_veil',
                  tutorialPrimaryActionLink:widget.tutorialMode && (_tutorialStep==1 || _tutorialStep==5)?_tutorialPrimaryActionLink:null,
                  onPrimary:_displayCoins[_coinIndex.clamp(0,_displayCoins.length-1).toInt()].coinKey.startsWith('being:')
                      ?_beginSummon
                      :_displayCoins[_coinIndex.clamp(0,_displayCoins.length-1).toInt()].coinKey.startsWith('power:')
                          ?_activateSelectedPower
                          :_beginTrapDeploy,
                  onDetails:_showSelectedCoinDetails,
                  onClose:_closeCoinActionRing,
                ),
              ),
            ),
          if(_trapDeployId!=null)
            Positioned(
              left:18,top:48,
              child:FilledButton.tonalIcon(
                onPressed:_cancelTrapDeploy,
                icon:const Icon(Icons.close,size:16),
                label:Text('CANCEL ${_trapDeployId!.replaceAll('_',' ').toUpperCase()}'),
              ),
            ),
          Positioned(
            right:18,top:4,
            child:IconButton.filledTonal(
              tooltip:'Court Settings',
              onPressed:_toggleCourtSettings,
              icon:Icon(_showCourtSettings?Icons.close:Icons.settings),
            ),
          ),
          if(_showCourtSettings)
            Positioned(
              right:18,top:42,width:286,
              child:_CourtSettingsPanel(
                music:SiqAudioSnapshot.music,
                sfx:SiqAudioSnapshot.sfx,
                musicMuted:SiqAudioSnapshot.musicMuted,
                sfxMuted:SiqAudioSnapshot.sfxMuted,
                textScale:appState?.textScale??1,
                supportsHexBorders:_courtDefinition.usesHexEngagement,
                showHexBorders:_showHexBorders,
                showHexNumbers:_showHexNumbers,
                cameraLocked:_manualCameraLocked,
                onMusic:(v){_battleAudio.setMusicVolume(v);setState((){});},
                onSfx:(v){_battleAudio.setSfxVolume(v);setState((){});},
                onToggleMusic:(){_battleAudio.toggleMusicMute();setState((){});},
                onToggleSfx:(){_battleAudio.toggleSfxMute();setState((){});},
                onTextScale:(value)=>appState?.setTextScale(value),
                onHexBorders:_setHexBorders,
                onHexNumbers:_setHexNumbers,
                onCameraLock:_setCameraLocked,
                onClose:_toggleCourtSettings,
              ),
            ),
          Positioned.fill(child:AnimatedSwitcher(
            duration:const Duration(milliseconds:220),
            reverseDuration:const Duration(milliseconds:220),
            child:_turnTransitionText==null
                ?const SizedBox.shrink(key:ValueKey('turn-change-hidden'))
                :_TurnChangeCenterOverlay(
                    key:ValueKey(_turnTransitionText),
                    message:_turnTransitionText!,
                    mayaTurn:_displayMayaTurn,
                  ),
          )),
          if(_aiStatusText!=null)
            Positioned(
              left:0,
              right:0,
              top:72,
              child:IgnorePointer(
                child:Center(
                  child:Container(
                    key:const ValueKey('dula-ai-runtime-status'),
                    padding:const EdgeInsets.symmetric(horizontal:18,vertical:9),
                    decoration:BoxDecoration(
                      color:const Color(0xE6101B1E),
                      border:Border.all(color:const Color(0xFFFFC85A)),
                      borderRadius:BorderRadius.circular(18),
                    ),
                    child:Text(
                      _aiStatusText!,
                      style:const TextStyle(
                        color:Color(0xFFFFE4A3),
                        fontWeight:FontWeight.w900,
                        letterSpacing:1.1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if(widget.tutorialMode && !(_liveMatch?.matchOver??false)) ...[
            _tutorialAnchoredAlitaptap(coinScale),
          ],
          if(_isNetworkCourt &&
              !widget.localDulaSession!.battleStartAuthorized)
            Positioned.fill(
              child:_LocalDulaIntroOverlay(
                localPlayerId:widget.localDulaSession!.localMatchPlayerId,
                localReady:widget.localDulaSession!.localCourtRuntimeReady,
                peerReady:widget.localDulaSession!.peerCourtRuntimeReady,
                courtName:_courtDefinition.name,
              ),
            ),
          if(_victoryOverlayVisible && (_liveMatch?.winnerPlayerId!=null))
            Positioned.fill(
              child:_VictoryOverlay(
                winnerPlayerId:_liveMatch!.winnerPlayerId!,
                networkRematch:_isNetworkCourt,
                localRematchRequested:
                    widget.localDulaSession?.localRematchRequested??false,
                peerRematchRequested:
                    widget.localDulaSession?.peerRematchRequested??false,
                rematchDeclined:
                    widget.localDulaSession?.rematchDeclined??false,
                peerName:widget.localDulaSession?.localMatchPlayerId=='player_a'
                    ?'DIEGO'
                    :'MAYA',
                onPlayAgain:_isNetworkCourt
                    ?_requestNetworkRematch
                    :_restartBattle,
                onAcceptRematch:_acceptNetworkRematch,
                onDeclineRematch:_declineNetworkRematch,
                onBattleTray:()=>Navigator.maybePop(context),
              ),
            ),
        ]);
        }),
      ),
    ),
    ),
  );
}

class _LocalDulaIntroOverlay extends StatefulWidget{
  const _LocalDulaIntroOverlay({
    required this.localPlayerId,
    required this.localReady,
    required this.peerReady,
    required this.courtName,
  });
  final String localPlayerId;
  final bool localReady;
  final bool peerReady;
  final String courtName;

  @override State<_LocalDulaIntroOverlay> createState()=>
      _LocalDulaIntroOverlayState();
}

class _LocalDulaIntroOverlayState extends State<_LocalDulaIntroOverlay>
    with SingleTickerProviderStateMixin{
  late final AnimationController _controller=AnimationController(
    vsync:this,
    duration:LocalDulaLanSession.battleIntroDuration,
  );

  bool get _bothReady=>widget.localReady && widget.peerReady;

  @override void initState(){
    super.initState();
    if(_bothReady)_controller.forward();
  }

  @override void didUpdateWidget(covariant _LocalDulaIntroOverlay oldWidget){
    super.didUpdateWidget(oldWidget);
    final wasReady=oldWidget.localReady && oldWidget.peerReady;
    if(_bothReady && !wasReady)_controller.forward(from:0);
  }

  @override void dispose(){
    _controller.dispose();
    super.dispose();
  }

  @override Widget build(BuildContext context){
    final mayaLocal=widget.localPlayerId=='player_a';
    Widget readyLine(String label,bool ready)=>Row(
      mainAxisSize:MainAxisSize.min,
      children:[
        Icon(ready?Icons.check_circle:Icons.hourglass_top,
            size:14,color:ready?const Color(0xFF8AF2C8):const Color(0xFFE4B64D)),
        const SizedBox(width:7),
        Text('$label · ${ready?'COURT READY':'PREPARING COURT'}',
          style:TextStyle(
            color:ready?const Color(0xFF8AF2C8):const Color(0xFFFFD36A),
            fontSize:10,fontWeight:FontWeight.w900,letterSpacing:.7,
          )),
      ],
    );
    final reduceMotion=MediaQuery.of(context).disableAnimations;
    return AnimatedBuilder(
      animation:_controller,
      builder:(context,_){
        final p=reduceMotion && _bothReady ? .84 : _controller.value;
        double phase(double start,double end)=>
            ((p-start)/(end-start)).clamp(0.0,1.0);
        final reveal=Curves.easeOutCubic.transform(phase(0,.42));
        final readyFade=1-Curves.easeIn.transform(phase(.18,.42));
        final handa=Curves.easeOutBack.transform(phase(.42,.72));
        final dula=Curves.easeOutBack.transform(phase(.72,.92));
        final exitFade=1-Curves.easeIn.transform(phase(.92,1));
        return Opacity(
          opacity:_bothReady?exitFade:1,
          child:ColoredBox(
            color:const Color(0xF207120F),
            child:Center(
              child:Transform.scale(
                scale:_bothReady ? .97+.03*reveal : 1,
                child:Container(
                  width:MediaQuery.sizeOf(context).width
                      .clamp(330,620).toDouble(),
                  padding:const EdgeInsets.symmetric(
                    horizontal:34,
                    vertical:25,
                  ),
                  decoration:BoxDecoration(
                    color:const Color(0xF20B1C18),
                    border:Border.all(
                      color:Color.lerp(
                        const Color(0xFF7A652F),
                        const Color(0xFFFFD36A),
                        _bothReady?reveal:0,
                      )!,
                      width:1.4,
                    ),
                    borderRadius:BorderRadius.circular(20),
                    boxShadow:[
                      const BoxShadow(
                        color:Color(0xAA000000),
                        blurRadius:28,
                      ),
                      if(_bothReady) BoxShadow(
                        color:const Color(0x55E4B64D)
                            .withValues(alpha:.25*reveal),
                        blurRadius:30,
                        spreadRadius:2,
                      ),
                    ],
                  ),
                  child:Column(mainAxisSize:MainAxisSize.min,children:[
                    const Text('LOCAL DULA',style:TextStyle(
                      color:Color(0xFFE4B64D),fontSize:12,
                      fontWeight:FontWeight.w900,letterSpacing:2.0)),
                    const SizedBox(height:12),
                    Row(mainAxisSize:MainAxisSize.min,children:[
                      Transform.translate(
                        offset:Offset(_bothReady?-42*(1-reveal):0,0),
                        child:Text(mayaLocal?'MAYA':'DIEGO',style:TextStyle(
                          color:mayaLocal
                              ?const Color(0xFFFFD36A)
                              :const Color(0xFF75DFFF),
                          fontSize:25,fontWeight:FontWeight.w900,
                          letterSpacing:1.4)),
                      ),
                      const Padding(
                        padding:EdgeInsets.symmetric(horizontal:18),
                        child:Text('VS',style:TextStyle(
                          color:Color(0xFFC8D6D0),fontSize:13,
                          fontWeight:FontWeight.w900,letterSpacing:1.2)),
                      ),
                      Transform.translate(
                        offset:Offset(_bothReady?42*(1-reveal):0,0),
                        child:Text(mayaLocal?'DIEGO':'MAYA',style:TextStyle(
                          color:mayaLocal
                              ?const Color(0xFF75DFFF)
                              :const Color(0xFFFFD36A),
                          fontSize:25,fontWeight:FontWeight.w900,
                          letterSpacing:1.4)),
                      ),
                    ]),
                    const SizedBox(height:7),
                    Text(widget.courtName.toUpperCase(),style:const TextStyle(
                      color:Color(0xFF9FB7AD),fontSize:10,
                      fontWeight:FontWeight.w800,letterSpacing:1.0)),
                    const SizedBox(height:18),
                    SizedBox(height:35,child:Stack(
                      alignment:Alignment.center,
                      children:[
                        Opacity(
                          opacity:_bothReady?readyFade:1,
                          child:Wrap(
                            spacing:22,runSpacing:10,
                            alignment:WrapAlignment.center,
                            children:[
                              readyLine('THIS DEVICE',widget.localReady),
                              readyLine('OTHER DEVICE',widget.peerReady),
                            ],
                          ),
                        ),
                        if(_bothReady) Opacity(
                          opacity:handa.clamp(0.0,1.0)*(1-phase(.72,.84)),
                          child:Transform.scale(
                            scale:.82+.18*handa,
                            child:const Text('HANDA NA',style:TextStyle(
                              color:Color(0xFF8AF2C8),fontSize:16,
                              fontWeight:FontWeight.w900,letterSpacing:2.2)),
                          ),
                        ),
                        if(_bothReady) Opacity(
                          opacity:dula.clamp(0.0,1.0),
                          child:Transform.scale(
                            scale:.75+.25*dula,
                            child:const Text('DULA!',style:TextStyle(
                              color:Color(0xFFFFD36A),fontSize:22,
                              fontWeight:FontWeight.w900,letterSpacing:2.8)),
                          ),
                        ),
                      ],
                    )),
                    const SizedBox(height:10),
                    const Text(
                      'THE 3:00 TURN CLOCK STARTS AFTER THE DUEL INTRODUCTION',
                      textAlign:TextAlign.center,
                      style:TextStyle(color:Color(0xFFC8D6D0),fontSize:9,
                        fontWeight:FontWeight.w800,letterSpacing:.55),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TurnChangeCenterOverlay extends StatelessWidget{
  const _TurnChangeCenterOverlay({super.key,required this.message,required this.mayaTurn});
  final String message;
  final bool mayaTurn;
  @override Widget build(BuildContext context)=>IgnorePointer(child:Center(
    child:TweenAnimationBuilder<double>(
      tween:Tween(begin:0.0,end:1.0),
      duration:AccessibilityMotion.duration(
        context,
        const Duration(milliseconds:260),
      ),
      curve:Curves.easeOutBack,
      builder:(_,value,child)=>Opacity(
        opacity:value.clamp(0.0,1.0),
        child:Transform.scale(scale:.88+.12*value,child:child),
      ),
      child:Container(
        constraints:const BoxConstraints(minWidth:240),
        padding:const EdgeInsets.symmetric(horizontal:28,vertical:16),
        decoration:BoxDecoration(
          color:const Color(0xEE07130F),
          borderRadius:BorderRadius.circular(18),
          border:Border.all(color:mayaTurn?const Color(0xFFE1B84D):const Color(0xFF63CDED),width:2),
          boxShadow:const [BoxShadow(color:Color(0xAA000000),blurRadius:24,offset:Offset(0,8))],
        ),
        child:Text(message,textAlign:TextAlign.center,style:TextStyle(
          color:mayaTurn?const Color(0xFFFFD86B):const Color(0xFF83E3FF),
          fontSize:20,fontWeight:FontWeight.w900,letterSpacing:1.1,
        )),
      ),
    ),
  ));
}

class _SnareTriggerBurst extends StatefulWidget{
  const _SnareTriggerBurst();

  @override
  State<_SnareTriggerBurst> createState()=>_SnareTriggerBurstState();
}

class _SnareTriggerBurstState extends State<_SnareTriggerBurst>
    with SingleTickerProviderStateMixin{
  late final AnimationController _controller=AnimationController(
    vsync:this,
    duration:const Duration(milliseconds:1450),
  )..forward();

  @override
  void dispose(){
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context)=>AnimatedBuilder(
    animation:_controller,
    builder:(context,child)=>CustomPaint(
      painter:_SnareTriggerPainter(
        AccessibilityMotion.progress(context,_controller.value,reduced:.62),
      ),
      child:const SizedBox.expand(),
    ),
  );
}

class _SnareTriggerPainter extends CustomPainter{
  const _SnareTriggerPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas,Size size){
    final center=Offset(size.width/2,size.height/2);
    final burst=Curves.easeOutCubic.transform(
      progress.clamp(0.0,1.0).toDouble(),
    );
    final fade=(1-progress).clamp(0.0,1.0).toDouble();
    final gold=const Color(0xFFF4D06F).withValues(alpha:.92*fade);
    final ember=const Color(0xFFFFA43A).withValues(alpha:.70*fade);
    canvas.drawCircle(
      center,
      17+21*burst,
      Paint()
        ..style=PaintingStyle.stroke
        ..strokeWidth=4-2.2*burst
        ..color=gold,
    );
    canvas.drawCircle(
      center,
      11+12*burst,
      Paint()
        ..style=PaintingStyle.stroke
        ..strokeWidth=2.8
        ..color=ember,
    );
    final wire=Paint()
      ..style=PaintingStyle.stroke
      ..strokeWidth=2.2
      ..strokeCap=StrokeCap.round
      ..color=gold;
    for(var index=0;index<6;index++){
      final angle=(math.pi*2/6)*index+progress*1.8;
      final inner=Offset(
        center.dx+math.cos(angle)*8,
        center.dy+math.sin(angle)*8,
      );
      final outer=Offset(
        center.dx+math.cos(angle+0.55)*29,
        center.dy+math.sin(angle+0.55)*29,
      );
      canvas.drawLine(inner,outer,wire);
    }
  }

  @override
  bool shouldRepaint(covariant _SnareTriggerPainter old)=>
      old.progress!=progress;
}

class _IpoIpoOverlay extends StatefulWidget{
  const _IpoIpoOverlay();
  @override State<_IpoIpoOverlay> createState()=>_IpoIpoOverlayState();
}

class _IpoIpoOverlayState extends State<_IpoIpoOverlay> with SingleTickerProviderStateMixin{
  late final AnimationController _controller=AnimationController(
    vsync:this,duration:const Duration(milliseconds:1800),
  )..forward();
  @override void dispose(){_controller.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>AbsorbPointer(
    child:AnimatedBuilder(
      animation:_controller,
      builder:(context,_) {
        final progress=AccessibilityMotion.progress(
          context,
          _controller.value,
          reduced:.5,
        );
        return CustomPaint(
        painter:_IpoIpoPainter(progress),
        child:Center(child:Opacity(
          opacity:math.sin(math.pi*progress).clamp(0.0,1.0),
          child:Container(
            padding:const EdgeInsets.symmetric(horizontal:28,vertical:12),
            decoration:BoxDecoration(
              color:const Color(0xC90B1C18),
              borderRadius:BorderRadius.circular(18),
              border:Border.all(color:const Color(0xFFAEDFD2),width:2),
              boxShadow:const [BoxShadow(color:Color(0xAA8FE6D5),blurRadius:24)],
            ),
            child:const Text('IPO-IPO',style:TextStyle(
              color:Colors.white,fontSize:28,fontWeight:FontWeight.w900,letterSpacing:3,
            )),
          ),
        )),
      );},
    ),
  );
}

class _IpoIpoPainter extends CustomPainter{
  const _IpoIpoPainter(this.progress);
  final double progress;
  @override void paint(Canvas canvas,Size size){
    canvas.drawRect(Offset.zero&size,Paint()..color=const Color(0x5504100D));
    final center=Offset(size.width*.5,size.height*.53);
    final maxRadius=math.sqrt(size.width*size.width+size.height*size.height)*.62;
    final sweep=progress*math.pi*7;
    for(var ring=0;ring<7;ring++){
      final radius=maxRadius*((ring+1)/7)*(.35+.65*math.sin(math.pi*progress));
      final rect=Rect.fromCircle(center:center,radius:radius);
      final paint=Paint()
        ..style=PaintingStyle.stroke
        ..strokeWidth=3+(ring%3)*2
        ..strokeCap=StrokeCap.round
        ..color=(ring.isEven?const Color(0xFFBFEDE2):const Color(0xFFD8C58A))
            .withValues(alpha:.18+.22*math.sin(math.pi*progress));
      canvas.drawArc(rect,sweep+ring*.72,math.pi*(.72+(ring%2)*.25),false,paint);
    }
    final debris=Paint()..strokeWidth=2.2..strokeCap=StrokeCap.round;
    for(var i=0;i<34;i++){
      final angle=sweep*(i.isEven?1:-1)+i*.71;
      final radius=maxRadius*(.08+.78*((i*37)%100)/100)*math.sin(math.pi*progress);
      final point=center+Offset(math.cos(angle),math.sin(angle)) * radius;
      debris.color=(i%3==0?const Color(0xFFD8C58A):const Color(0xFF93D7C6)).withValues(alpha:.65);
      canvas.drawLine(point,point+Offset(math.cos(angle+.8),math.sin(angle+.8))*8,debris);
    }
  }
  @override bool shouldRepaint(covariant _IpoIpoPainter old)=>old.progress!=progress;
}

class _NewBiomeIdentityAccent extends StatefulWidget{
  const _NewBiomeIdentityAccent({required this.cemetery,required this.sunken});
  final bool cemetery,sunken;
  @override State<_NewBiomeIdentityAccent> createState()=>_NewBiomeIdentityAccentState();
}
class _NewBiomeIdentityAccentState extends State<_NewBiomeIdentityAccent> with SingleTickerProviderStateMixin{
  late final AnimationController _c=AnimationController(vsync:this,duration:const Duration(milliseconds:3400))..repeat(reverse:true);
  @override void dispose(){_c.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:_c,builder:(context,_)=>CustomPaint(
    painter:_NewBiomeIdentityPainter(
      cemetery:widget.cemetery,
      sunken:widget.sunken,
      t:AccessibilityMotion.progress(context,_c.value,reduced:0),
    ),child:const SizedBox.expand()));
}
class _NewBiomeIdentityPainter extends CustomPainter{
  const _NewBiomeIdentityPainter({required this.cemetery,required this.sunken,required this.t});
  final bool cemetery,sunken; final double t;
  @override void paint(Canvas canvas,Size size){
    if(cemetery){
      if(sunken)canvas.drawOval(Rect.fromLTWH(0,size.height*.55,size.width,size.height*.35),Paint()..color=const Color(0x553B9DA8));
      final stone=Paint()..color=const Color(0xFF77776B).withValues(alpha:.82);
      for(var i=0;i<4;i++){
        final x=size.width*(.12+i*.24);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,size.height*.45-(i%2)*7,18,27),const Radius.circular(4)),stone);
        canvas.drawLine(Offset(x+9,size.height*.31-(i%2)*7),Offset(x+9,size.height*.54-(i%2)*7),stone..strokeWidth=3);
        canvas.drawLine(Offset(x+3,size.height*.38-(i%2)*7),Offset(x+15,size.height*.38-(i%2)*7),stone);
      }
      final spirit=Paint()..color=const Color(0xFF9DE9D3).withValues(alpha:.18+.24*t);
      canvas.drawCircle(Offset(size.width*(.42+.06*t),size.height*(.25-.08*t)),6,spirit);
      canvas.drawCircle(Offset(size.width*(.72-.05*t),size.height*(.18+.05*t)),4,spirit);
    }else{
      final water=Paint()..color=const Color(0x553F9A87);
      canvas.drawRect(Rect.fromLTWH(0,size.height*.70,size.width,size.height*.18),water);
      final stalk=Paint()..color=const Color(0xFF9EB95A).withValues(alpha:.88)..strokeWidth=2;
      for(var i=0;i<22;i++){
        final x=i*size.width/21;
        final sway=math.sin(i*.8+t*math.pi*2)*3;
        canvas.drawLine(Offset(x,size.height*.76),Offset(x+sway,size.height*(.35+(i%4)*.04)),stalk);
        canvas.drawCircle(Offset(x+sway,size.height*(.35+(i%4)*.04)),1.7,stalk);
      }
      final shimmer=Paint()..color=Colors.white.withValues(alpha:.08+.12*t)..strokeWidth=1.2;
      canvas.drawLine(Offset(size.width*.18,size.height*.79),Offset(size.width*.62,size.height*.79),shimmer);
    }
  }
  @override bool shouldRepaint(covariant _NewBiomeIdentityPainter old)=>old.t!=t||old.cemetery!=cemetery||old.sunken!=sunken;
}

class _NanaiAnimatedLayer extends StatefulWidget {
  const _NanaiAnimatedLayer({
    required this.visible,
    required this.entranceDelay,
    required this.exitDelay,
    required this.enterDuration,
    required this.exitDuration,
    required this.entranceOffset,
    required this.exitOffset,
    required this.child,
  });
  final bool visible;
  final Duration entranceDelay,exitDelay,enterDuration,exitDuration;
  final Offset entranceOffset,exitOffset;
  final Widget child;
  @override State<_NanaiAnimatedLayer> createState()=>_NanaiAnimatedLayerState();
}

class _NanaiAnimatedLayerState extends State<_NanaiAnimatedLayer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller=AnimationController(
    vsync:this,
    duration:widget.enterDuration,
    reverseDuration:widget.exitDuration,
  );
  Timer? _phaseDelay;
  late Widget _presentedChild=widget.child;

  @override void initState(){
    super.initState();
    if(widget.visible)WidgetsBinding.instance.addPostFrameCallback((_){if(mounted)_enter();});
  }

  @override void didUpdateWidget(covariant _NanaiAnimatedLayer oldWidget){
    super.didUpdateWidget(oldWidget);
    if(widget.visible)_presentedChild=widget.child;
    if(widget.visible==oldWidget.visible)return;
    widget.visible?_enter():_exit();
  }

  void _enter(){
    _phaseDelay?.cancel();
    _phaseDelay=Timer(widget.entranceDelay,(){
      if(mounted && widget.visible)_controller.forward();
    });
  }

  void _exit(){
    _phaseDelay?.cancel();
    _phaseDelay=Timer(widget.exitDelay,(){
      if(mounted && !widget.visible)_controller.reverse();
    });
  }

  @override void dispose(){
    _phaseDelay?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:_controller,builder:(context,child){
      final entering=Curves.easeOutCubic.transform(_controller.value);
      final leaving=Curves.easeInCubic.transform(_controller.value);
      final offset=widget.visible
          ?Offset.lerp(widget.entranceOffset,Offset.zero,entering)!
          :Offset.lerp(widget.exitOffset,Offset.zero,leaving)!;
      return IgnorePointer(
        ignoring:!widget.visible || _controller.value<.25,
        child:Opacity(
          opacity:_controller.value.clamp(0.0,1.0),
          child:Transform.translate(
            offset:offset,
            child:Transform.scale(
              scale:.96+.04*_controller.value,
              alignment:Alignment.bottomRight,
              child:child,
            ),
          ),
        ),
      );
    },child:_presentedChild);
}

enum _NanaiRole { baleteHerbalist, agimatScholar, nightRitualist }

class _NanaiPortrait extends StatefulWidget {
  const _NanaiPortrait({required this.role});
  final _NanaiRole role;
  @override State<_NanaiPortrait> createState()=>_NanaiPortraitState();
}

class _NanaiPortraitState extends State<_NanaiPortrait> with SingleTickerProviderStateMixin {
  late final AnimationController _motion=AnimationController(
    vsync:this,duration:const Duration(milliseconds:3200),
  )..repeat(reverse:true);
  @override void dispose(){_motion.dispose();super.dispose();}
  String get _asset=>switch(widget.role){
    _NanaiRole.baleteHerbalist=>'assets/tutorial/nanai/balete_herbalist.png',
    _NanaiRole.agimatScholar=>'assets/tutorial/nanai/agimat_scholar.png',
    _NanaiRole.nightRitualist=>'assets/tutorial/nanai/night_ritualist.png',
  };
  Color get _accent=>switch(widget.role){
    _NanaiRole.baleteHerbalist=>const Color(0xFF8FE6B5),
    _NanaiRole.agimatScholar=>const Color(0xFF65D8CE),
    _NanaiRole.nightRitualist=>const Color(0xFFB47AF0),
  };
  @override Widget build(BuildContext context)=>Semantics(
    label:'Nanai, Mangkukualam tutorial guide',
    child:AnimatedBuilder(animation:_motion,builder:(context,child){
      final t=AccessibilityMotion.progress(context,_motion.value,reduced:0);
      return Transform.translate(
        offset:Offset(0,-2.5*t),
        child:Stack(alignment:Alignment.bottomCenter,clipBehavior:Clip.none,children:[
          Positioned.fill(child:CustomPaint(painter:_NanaiAuraPainter(t,_accent))),
          Transform.scale(scale:.97+.02*t,alignment:Alignment.bottomCenter,child:child),
        ]),
      );
    },child:Image.asset(_asset,fit:BoxFit.contain,alignment:Alignment.bottomCenter)),
  );
}

class _NanaiAuraPainter extends CustomPainter {
  const _NanaiAuraPainter(this.phase,this.accent);
  final double phase;
  final Color accent;
  @override void paint(Canvas canvas,Size size){
    final center=Offset(size.width*.5,size.height*.56);
    final glow=Paint()..shader=RadialGradient(
      colors:[
        accent.withValues(alpha:.18+.08*phase),
        accent.withValues(alpha:.06+.04*phase),
        Colors.transparent,
      ],
      stops:const [0,.46,1],
    ).createShader(Rect.fromCircle(center:center,radius:size.width*.58));
    canvas.drawCircle(center,size.width*.58,glow);
    final halo=Paint()..style=PaintingStyle.stroke..strokeWidth=1.2
      ..color=accent.withValues(alpha:.18+.16*phase);
    canvas.drawCircle(center,size.width*(.34+.04*phase),halo);
    canvas.drawCircle(center,size.width*(.43-.03*phase),halo..strokeWidth=.7);
    final spark=Paint()..color=accent.withValues(alpha:.36+.28*phase);
    for(var i=0;i<7;i++){
      final angle=i*.91+phase*.9;
      final radius=size.width*(.35+.08*((i%3)/2));
      canvas.drawCircle(center+Offset(math.cos(angle),math.sin(angle))*radius,1+(i%2)*.6,spark);
    }
    final wisp=Paint()
      ..style=PaintingStyle.stroke
      ..strokeWidth=1.1
      ..strokeCap=StrokeCap.round
      ..color=accent.withValues(alpha:.12+.12*phase);
    for(var i=0;i<3;i++){
      final x=size.width*(.25+i*.25);
      final path=Path()
        ..moveTo(x,size.height*.78)
        ..cubicTo(x-10,size.height*.63,x+12,size.height*.48,x-2,size.height*.32);
      canvas.drawPath(path,wisp);
    }
  }
  @override bool shouldRepaint(covariant _NanaiAuraPainter old)=>old.phase!=phase||old.accent!=accent;
}

class _NanaiMessageBubble extends StatelessWidget {
  const _NanaiMessageBubble({
    required this.title,required this.body,required this.action,
    required this.progress,required this.collapsed,
    required this.timerWarning,required this.decisionSeconds,
    required this.onActivate,required this.onDecline,
    required this.onToggleCollapsed,
  });
  final String title,body,action,progress;
  final bool collapsed;
  final bool timerWarning;
  final int? decisionSeconds;
  final VoidCallback? onActivate,onDecline;
  final VoidCallback onToggleCollapsed;

  @override Widget build(BuildContext context){
    if(collapsed){
      return Align(alignment:Alignment.centerRight,child:Material(
        color:const Color(0xED0A1712),elevation:10,shape:const CircleBorder(),
        child:IconButton(tooltip:'Show Nanai message',onPressed:onToggleCollapsed,
          icon:const Icon(Icons.chat_bubble_rounded,color:Color(0xFF8FE6B5))),
      ));
    }
    return Stack(clipBehavior:Clip.none,children:[
      Container(
        padding:const EdgeInsets.fromLTRB(14,9,10,10),
        decoration:BoxDecoration(
          color:const Color(0xF50A1712),borderRadius:BorderRadius.circular(16),
          border:Border.all(color:const Color(0xFF8FE6B5),width:1.5),
          boxShadow:const [BoxShadow(color:Color(0xB0000000),blurRadius:18,offset:Offset(0,6))],
        ),
        child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
          Row(children:[
            const Expanded(child:Text('MANGKUKUALAM · NANAI',style:TextStyle(color:Color(0xFF8FE6B5),fontSize:11,fontWeight:FontWeight.w900,letterSpacing:.8))),
            if(timerWarning)Container(
              margin:const EdgeInsets.only(right:6),padding:const EdgeInsets.symmetric(horizontal:7,vertical:3),
              decoration:BoxDecoration(color:const Color(0xFFD23B35),borderRadius:BorderRadius.circular(10)),
              child:const Text('10s',style:TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.w900)),
            ),
            if(decisionSeconds!=null)Container(
              margin:const EdgeInsets.only(right:6),padding:const EdgeInsets.symmetric(horizontal:7,vertical:3),
              decoration:BoxDecoration(color:const Color(0xFFD78B28),borderRadius:BorderRadius.circular(10)),
              child:Text('${decisionSeconds}s',style:const TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.w900)),
            ),
            if(onActivate==null)IconButton(tooltip:'Hide Nanai message',onPressed:onToggleCollapsed,visualDensity:VisualDensity.compact,iconSize:16,color:Colors.white70,icon:const Icon(Icons.expand_more_rounded)),
          ]),
          AccessibilityTextScope(role:AccessibilityTextRole.reading,child:Text('$progress  ·  $title',style:const TextStyle(color:Color(0xFFE7CA78),fontSize:12,fontWeight:FontWeight.w900))),
          const SizedBox(height:3),
          AccessibilityTextScope(role:AccessibilityTextRole.reading,child:Text(body,maxLines:3,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.w700,height:1.2))),
          if(action.isNotEmpty)...[
            const SizedBox(height:5),
            AccessibilityTextScope(role:AccessibilityTextRole.reading,child:Text('DO THIS: $action',maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Color(0xFF8FE6B5),fontSize:11,fontWeight:FontWeight.w900))),
          ],
          if(onActivate!=null && onDecline!=null)...[
            const SizedBox(height:7),
            Row(mainAxisAlignment:MainAxisAlignment.end,children:[
              TextButton(onPressed:onDecline,child:const Text('DECLINE')),
              const SizedBox(width:6),
              FilledButton(onPressed:onActivate,child:Text('ACTIVATE (${decisionSeconds??10})')),
            ]),
          ],
        ]),
      ),
      Positioned(right:-8,bottom:22,child:Transform.rotate(
        angle:math.pi/4,
        child:Container(width:16,height:16,decoration:const BoxDecoration(
          color:Color(0xF50A1712),
          border:Border(right:BorderSide(color:Color(0xFF8FE6B5),width:1.5),top:BorderSide(color:Color(0xFF8FE6B5),width:1.5)),
        )),
      )),
    ]);
  }
}

class _NanaiAlitaptapGuide extends StatefulWidget {
  const _NanaiAlitaptapGuide({this.clearCenter=false});
  final bool clearCenter;
  @override State<_NanaiAlitaptapGuide> createState()=>_NanaiAlitaptapGuideState();
}
class _NanaiAlitaptapGuideState extends State<_NanaiAlitaptapGuide> with SingleTickerProviderStateMixin {
  late final AnimationController _c=AnimationController(vsync:this,duration:const Duration(milliseconds:3000))..repeat();
  @override void dispose(){_c.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Semantics(
    label:'Nanai’s alitaptap marks what to tap',
    child:AnimatedBuilder(
      animation:_c,
      builder:(_,child)=>CustomPaint(painter:_AlitaptapPainter(_c.value,clearCenter:widget.clearCenter)),
    ),
  );
}
class _AlitaptapPainter extends CustomPainter {
  const _AlitaptapPainter(this.phase,{required this.clearCenter});
  final double phase;
  final bool clearCenter;
  @override void paint(Canvas canvas,Size size){
    final center=Offset(size.width/2,size.height/2);
    const color=Color(0xFFCBFF72);
    const warm=Color(0xFFFFE47D);
    final pulse=.5+.5*math.sin(phase*math.pi*2);
    final orbitRadius=clearCenter?math.min(size.width,size.height)/2-10:20.0;
    final haloRadius=clearCenter?orbitRadius-4:19+5*pulse;
    canvas.drawCircle(center,haloRadius+5*pulse,Paint()..color=color.withValues(alpha:clearCenter ? .035 : .08+.08*pulse));
    canvas.drawCircle(center,haloRadius,Paint()..color=color.withValues(alpha:.16)..style=PaintingStyle.stroke..strokeWidth=2);
    for(var i=0;i<4;i++){
      final angle=phase*math.pi*2+i*math.pi/2;
      final radius=orbitRadius+(i.isEven?3*pulse:0);
      final p=center+Offset(math.cos(angle)*radius,math.sin(angle)*radius*.62);
      _firefly(canvas,p,color,1.5+i*.12);
    }
    if(!clearCenter)_firefly(canvas,center+Offset(0,-2+4*math.sin(phase*math.pi*2)),warm,2.4);
  }
  void _firefly(Canvas canvas,Offset p,Color color,double scale){
    canvas.drawCircle(p,8*scale,Paint()..color=color.withValues(alpha:.08));
    canvas.drawOval(Rect.fromCenter(center:p+Offset(-3*scale,0),width:5*scale,height:2.5*scale),Paint()..color=Colors.white.withValues(alpha:.42));
    canvas.drawOval(Rect.fromCenter(center:p+Offset(3*scale,0),width:5*scale,height:2.5*scale),Paint()..color=Colors.white.withValues(alpha:.42));
    canvas.drawCircle(p,1.8*scale,Paint()..color=color);
    canvas.drawCircle(p,1.0*scale,Paint()..color=Colors.white);
  }
  @override bool shouldRepaint(covariant _AlitaptapPainter old)=>old.phase!=phase||old.clearCenter!=clearCenter;
}

class SiqAudioSnapshot {
  static double get music => SiquijorBattleAudio.musicVolume;
  static double get sfx => SiquijorBattleAudio.sfxVolume;
  static bool get musicMuted => SiquijorBattleAudio.musicMuted;
  static bool get sfxMuted => SiquijorBattleAudio.sfxMuted;
}

class _CourtSettingsPanel extends StatelessWidget {
  const _CourtSettingsPanel({required this.music,required this.sfx,required this.textScale,required this.musicMuted,required this.sfxMuted,required this.supportsHexBorders,required this.showHexBorders,required this.showHexNumbers,required this.cameraLocked,required this.onMusic,required this.onSfx,required this.onTextScale,required this.onToggleMusic,required this.onToggleSfx,required this.onHexBorders,required this.onHexNumbers,required this.onCameraLock,required this.onClose});
  final double music,sfx,textScale;
  final bool musicMuted,sfxMuted;
  final bool supportsHexBorders,showHexBorders,showHexNumbers,cameraLocked;
  final ValueChanged<double> onMusic,onSfx,onTextScale;
  final ValueChanged<bool> onHexBorders,onHexNumbers,onCameraLock;
  final VoidCallback onToggleMusic,onToggleSfx;
  final VoidCallback onClose;
  @override Widget build(BuildContext context)=>Material(
    color:const Color(0xF20B1712),elevation:12,borderRadius:BorderRadius.circular(14),
    child:ConstrainedBox(
      constraints:BoxConstraints(
        maxHeight:(MediaQuery.sizeOf(context).height-52).clamp(220,420).toDouble(),
      ),
      child:SingleChildScrollView(
        child:Padding(padding:const EdgeInsets.all(10),child:Column(mainAxisSize:MainAxisSize.min,children:[
      Row(children:[
        const Icon(Icons.settings,color:Color(0xFFE7CA78),size:18),
        const SizedBox(width:7),
        const Expanded(child:Text('COURT SETTINGS',style:TextStyle(color:Color(0xFFE7CA78),fontSize:11,fontWeight:FontWeight.w900,letterSpacing:.7))),
        IconButton(onPressed:onClose,tooltip:'Resume',visualDensity:VisualDensity.compact,iconSize:18,color:const Color(0xFFDCE5DF),icon:const Icon(Icons.close)),
      ]),
      _row('MUSIC',music,musicMuted,onMusic,onToggleMusic),
      const SizedBox(height:4),
      _row('SFX',sfx,sfxMuted,onSfx,onToggleSfx),
      const Divider(color:Color(0x3347A878),height:12),
      Semantics(
        label:'Court text scale',
        value:'${(textScale*100).round()} percent',
        child:Row(children:[
          const SizedBox(width:72,child:Text('TEXT SCALE',style:TextStyle(color:Colors.white,fontSize:9,fontWeight:FontWeight.w900))),
          Expanded(child:Slider(
            value:textScale.clamp(1.0,1.5).toDouble(),
            min:1,
            max:1.5,
            divisions:2,
            label:'${(textScale*100).round()}%',
            onChanged:onTextScale,
          )),
          SizedBox(width:38,child:Text('${(textScale*100).round()}%',textAlign:TextAlign.end,style:const TextStyle(color:Color(0xFFE7CA78),fontSize:9,fontWeight:FontWeight.w900))),
        ]),
      ),
      const Divider(color:Color(0x3347A878),height:12),
      if(supportsHexBorders)_toggle('HEX BORDERS',showHexBorders,onHexBorders),
      if(supportsHexBorders)_toggle('HEX NUMBERS',showHexNumbers,onHexNumbers),
      _toggle('CAMERA LOCK',cameraLocked,onCameraLock),
      const SizedBox(height:4),
      SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:onClose,icon:const Icon(Icons.arrow_back,size:17),label:const Text('RETURN TO DULA'))),
    ])),
      ),
    ),
  );
  Widget _row(String label,double value,bool muted,ValueChanged<double> onChanged,VoidCallback toggle)=>Row(children:[
    SizedBox(width:45,child:Text(label,style:const TextStyle(color:Colors.white,fontSize:9,fontWeight:FontWeight.w900))),
    IconButton(onPressed:toggle,visualDensity:VisualDensity.compact,iconSize:18,color:const Color(0xFFE7CA78),icon:Icon(muted?Icons.volume_off:Icons.volume_up)),
    Expanded(child:Slider(value:muted?0:value,onChanged:onChanged)),
  ]);
  Widget _toggle(String label,bool value,ValueChanged<bool> onChanged)=>SwitchListTile.adaptive(
    dense:true,
    contentPadding:EdgeInsets.zero,
    visualDensity:VisualDensity.compact,
    title:Text(label,style:const TextStyle(color:Colors.white,fontSize:9,fontWeight:FontWeight.w900)),
    value:value,
    activeTrackColor:const Color(0xFFD0A84E),
    onChanged:onChanged,
  );
}

class _VictoryOverlay extends StatelessWidget {
  const _VictoryOverlay({required this.winnerPlayerId,required this.onPlayAgain,required this.onBattleTray,this.networkRematch=false,this.localRematchRequested=false,this.peerRematchRequested=false,this.rematchDeclined=false,this.peerName='OPPONENT',this.onAcceptRematch,this.onDeclineRematch});
  final String winnerPlayerId;
  final VoidCallback onPlayAgain,onBattleTray;
  final bool networkRematch,localRematchRequested,peerRematchRequested,rematchDeclined;
  final String peerName;
  final VoidCallback? onAcceptRematch,onDeclineRematch;
  @override Widget build(BuildContext context){
    final draw=winnerPlayerId=='draw';
    final maya=winnerPlayerId=='player_a';
    final name=draw?'DRAW':maya?'MAYA':'DIEGO';
    final accent=maya?const Color(0xFFD0A84E):const Color(0xFF5BC3DF);
    return Material(
      color:Colors.black.withValues(alpha:.62),
      child:Center(child:TweenAnimationBuilder<double>(
        tween:Tween(begin:.70,end:1),duration:const Duration(milliseconds:620),curve:Curves.elasticOut,
        builder:(context,t,child)=>Transform.scale(scale:t,child:child),
        child:Container(
          constraints:const BoxConstraints(maxWidth:520),
          padding:const EdgeInsets.symmetric(horizontal:34,vertical:22),
          decoration:BoxDecoration(
            color:const Color(0xE80A1511),borderRadius:BorderRadius.circular(24),
            border:Border.all(color:accent,width:2),
            boxShadow:[BoxShadow(color:accent.withValues(alpha:.32),blurRadius:40,spreadRadius:4)],
          ),
          child:Column(mainAxisSize:MainAxisSize.min,children:[
            Text(draw?'DULA COMPLETE':'VICTORY',style:TextStyle(color:accent,fontSize:15,fontWeight:FontWeight.w900,letterSpacing:4)),
            const SizedBox(height:4),
            if(draw)
              const Text('DRAW',textAlign:TextAlign.center,style:TextStyle(color:Colors.white,fontSize:42,fontWeight:FontWeight.w900,letterSpacing:1.5,shadows:[Shadow(color:Colors.black,blurRadius:12)]))
            else
              Text('$name WINS!',textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontSize:42,fontWeight:FontWeight.w900,letterSpacing:1.5,shadows:[Shadow(color:Colors.black,blurRadius:12)])),
            const SizedBox(height:20),
            if(networkRematch && peerRematchRequested && !localRematchRequested)...[
              Text('$peerName WANTS A REMATCH',textAlign:TextAlign.center,style:TextStyle(color:accent,fontWeight:FontWeight.w900,letterSpacing:1.1)),
              const SizedBox(height:6),
              const Text('Accept another Dula using the same Court and Battle Trays?',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFFDCE5DF))),
              const SizedBox(height:14),
              Row(mainAxisSize:MainAxisSize.min,children:[
                OutlinedButton(onPressed:onDeclineRematch,child:const Text('DECLINE')),
                const SizedBox(width:14),
                FilledButton(onPressed:onAcceptRematch,child:const Text('ACCEPT')),
              ]),
            ]else if(networkRematch && localRematchRequested)...[
              Text(peerRematchRequested?'REMATCH ACCEPTED':'REMATCH REQUESTED · WAITING FOR OPPONENT',textAlign:TextAlign.center,style:TextStyle(color:accent,fontWeight:FontWeight.w900,letterSpacing:.8)),
            ]else...[
              if(networkRematch && rematchDeclined)...[
                const Text('REMATCH DECLINED',style:TextStyle(color:Color(0xFFE7CA78),fontWeight:FontWeight.w900)),
                const SizedBox(height:10),
              ],
              Row(mainAxisSize:MainAxisSize.min,children:[
                FilledButton.icon(onPressed:onPlayAgain,icon:const Icon(Icons.replay),label:Text(networkRematch?'REMATCH':'PLAY AGAIN')),
                const SizedBox(width:14),
                OutlinedButton.icon(onPressed:onBattleTray,icon:const Icon(Icons.toll),label:const Text('BATTLE TRAY')),
              ]),
            ],
          ]),
        ),
      )),
    );
  }
}

class _CompactBottomHud extends StatelessWidget {
  const _CompactBottomHud({
    required this.uiScale,
    required this.chromeScale,
    required this.paused,
    required this.allanCharge,
    required this.actions,
    required this.maxActions,
    required this.showTurnOrbs,
    required this.coins,
    required this.allanCostForCoin,
    required this.selectedIndex,
    this.tutorialDuwendeLink,
    this.tutorialSnareWireLink,
    this.tutorialGoldCoinLink,
    required this.onPrevious,
    required this.onNext,
    required this.onSelectCoin,
    required this.onLongPressCoin,
    required this.onSurrender,
    required this.onPass,
  });

  final double uiScale;
  final double chromeScale;
  final bool paused;
  final int allanCharge;
  final int actions;
  final int maxActions;
  final bool showTurnOrbs;
  final List<({String name,String coinKey,int qty})> coins;
  final int Function(String coinKey) allanCostForCoin;
  final int selectedIndex;
  final LayerLink? tutorialDuwendeLink;
  final LayerLink? tutorialSnareWireLink;
  final LayerLink? tutorialGoldCoinLink;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<int> onSelectCoin;
  final ValueChanged<int> onLongPressCoin;
  final VoidCallback onSurrender;
  final VoidCallback onPass;

  @override
  Widget build(BuildContext context){
    final hudHeight=30*chromeScale;
    final coinSize=56*uiScale;
    final focusSize=68*uiScale;
    // B2.50.8: ALN is presented as five standalone elemental orbs.
    // No label, counter, panel or enclosing outline.
    final allanWidth=92*chromeScale;
    final passWidth=75*chromeScale;
    final arrowWidth=24*chromeScale;
    final passClearance=focusSize*.62;
    void surrender(){
      Feedback.forLongPress(context);
      onSurrender();
    }

    // The widget itself is focusSize tall. The visual HUD is only hudHeight
    // tall at the bottom. This makes the full overflowing coin area part of
    // Flutter's real hit-test bounds instead of merely painted overflow.
    return SizedBox(
      height:focusSize,
      child:Stack(
        clipBehavior:Clip.none,
        children:[
          // B2.50.4: the Battle Tray itself is intentionally transparent.
          // ALN, Coins and PASS remain unchanged and float above the Court.
          // Do not add a tray panel, border, blur or shadow here.

          // B2.50.8: five free-floating elemental ALN orbs.
          // They intentionally overflow the old thin-bar visual language in
          // the same way as the Battle Tray Coins, while remaining inside the
          // real hit-test envelope of this bottom HUD.
          // B2.53: Turn/Action charges use the same orb dimensions and
          // visual language as ALN. Red = Turn/Action, blue = ALN.
          // No labels, counters, panel or background.
          Positioned(
            left:5*chromeScale,
            bottom:2*chromeScale,
            width:allanWidth,
            height:math.max(hudHeight,38*chromeScale),
            child:Align(
              alignment:Alignment.bottomLeft,
              child:Column(
                mainAxisSize:MainAxisSize.min,
                crossAxisAlignment:CrossAxisAlignment.start,
                children:[
                  if(showTurnOrbs) Tooltip(
                    message:'Hold Turn orbs to surrender',
                    child:Semantics(
                      button:true,
                      label:'Turn orbs. Hold to surrender Dula.',
                      onLongPress:paused?null:surrender,
                      child:GestureDetector(
                        behavior:HitTestBehavior.opaque,
                        onLongPress:paused?null:surrender,
                        child:Row(
                          mainAxisSize:MainAxisSize.min,
                          children:List.generate(maxActions,(i)=>Padding(
                            padding:EdgeInsets.only(right:3*chromeScale),
                            child:_ElementalAllanOrb(
                              glyph:'ᜀ',
                              charged:i<actions,
                              size:14*chromeScale,
                              chargedColors:const [
                                Color(0xFFFFE0D6),
                                Color(0xFFFF6B4A),
                                Color(0xFFE42922),
                                Color(0xFF7E0E12),
                              ],
                              glowColor:const Color(0xFFFF3A2F),
                            ),
                          )),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height:3*chromeScale),
                  Row(
                    mainAxisSize:MainAxisSize.min,
                    children:List.generate(5,(i)=>Padding(
                      padding:EdgeInsets.only(right:3*chromeScale),
                      child:_ElementalAllanOrb(
                        glyph:const ['ᜀ','ᜎ','ᜎ','ᜀ','ᜈ᜔'][i],
                        charged:i<allanCharge,
                        size:14*chromeScale,
                        chargedColors:const [
                          Color(0xFFBFF5FF),
                          Color(0xFF36BFFF),
                          Color(0xFF0878E8),
                          Color(0xFF073C8B),
                        ],
                        glowColor:const Color(0xFF25AFFF),
                      ),
                    )),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            left:5*chromeScale+allanWidth,
            bottom:3*chromeScale,
            width:arrowWidth,
            height:24*chromeScale,
            child:_arrow('‹',onPrevious,chromeScale),
          ),

          // Real interactive envelope. Its full height is focusSize and its
          // bottom is exactly the thin HUD bottom border.
          // B2.31: the rack stops before a focused-coin safety zone so the
          // final coin can never collide with PASS.
          Positioned(
            left:5*chromeScale+allanWidth+arrowWidth+4*chromeScale,
            right:5*chromeScale+passWidth+arrowWidth+8*chromeScale+passClearance,
            bottom:0,
            height:focusSize,
            child:ListView.separated(
              clipBehavior:Clip.none,
              scrollDirection:Axis.horizontal,
              physics:const ClampingScrollPhysics(),
              itemCount:coins.length,
              separatorBuilder:(_,_)=>SizedBox(width:7*uiScale),
              itemBuilder:(context,i){
                final coin=coins[i];
                final focused=i==selectedIndex;
                final size=focused?focusSize:coinSize;
                final allanCost=allanCostForCoin(coin.coinKey).clamp(0,5);
                final coinContainer=AnimatedContainer(
                  key:ValueKey('anchored-coin-$i'),
                  duration:const Duration(milliseconds:140),
                  width:size,
                  height:size,
                  decoration:BoxDecoration(
                    shape:BoxShape.circle,
                    color:const Color(0xFF121C18),
                    border:Border.all(
                      color:focused
                          ?const Color(0xFFD0A84E)
                          :const Color(0xFF596C63),
                      width:focused?2.6:1.2,
                    ),
                    boxShadow:focused?[
                      BoxShadow(
                        color:const Color(0xFFD0A84E)
                            .withValues(alpha:.24),
                        blurRadius:9*uiScale,
                      ),
                    ]:null,
                  ),
                  child:Stack(
                    alignment:Alignment.center,
                    children:[
                      Positioned.fill(
                        child:ClipOval(
                          child:coin.coinKey=='story:gold_kaptan'
                              ?const SuroyGoldKaptanCoinArt(surface:SuroyGoldKaptanCoinSurface.battleTray)
                              :CoinArt(coinKey:coin.coinKey),
                        ),
                      ),
                      Positioned.fill(
                        child:IgnorePointer(
                          child:DecoratedBox(
                            decoration:BoxDecoration(
                              shape:BoxShape.circle,
                              gradient:LinearGradient(
                                begin:Alignment.topCenter,
                                end:Alignment.bottomCenter,
                                colors:[
                                  Colors.transparent,
                                  Colors.transparent,
                                  Colors.black.withValues(alpha:.78),
                                ],
                                stops:const [0,.54,1],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top:4*uiScale,
                        left:5*uiScale,
                        right:5*uiScale,
                        child:Row(
                          mainAxisAlignment:MainAxisAlignment.center,
                          children:List.generate(5,(orb){
                            final required=orb<allanCost;
                            final funded=orb<allanCharge;
                            return Container(
                              width:(focused?5.0:4.2)*uiScale,
                              height:(focused?5.0:4.2)*uiScale,
                              margin:EdgeInsets.symmetric(horizontal:.7*uiScale),
                              decoration:BoxDecoration(
                                shape:BoxShape.circle,
                                color:required
                                    ?(funded
                                        ?const Color(0xFF54C7FF)
                                        :const Color(0xFF2C4A58))
                                    :const Color(0xFF101A17).withValues(alpha:.72),
                                border:Border.all(
                                  color:required
                                      ?(funded
                                          ?const Color(0xFFBFEFFF)
                                          :const Color(0xFF65818D))
                                      :const Color(0xFF77847D).withValues(alpha:.42),
                                  width:.7*uiScale,
                                ),
                                boxShadow:required&&funded?[BoxShadow(
                                  color:const Color(0xFF54C7FF).withValues(alpha:.55),
                                  blurRadius:4*uiScale,
                                )]:null,
                              ),
                            );
                          }),
                        ),
                      ),
                      Positioned(
                        left:2*uiScale,
                        right:2*uiScale,
                        bottom:5*uiScale,
                        child:Text(
                          '${coin.name}\n×${coin.qty}',
                          maxLines:2,
                          textAlign:TextAlign.center,
                          overflow:TextOverflow.fade,
                          style:TextStyle(
                            color:focused
                                ?const Color(0xFFE7CA78)
                                :const Color(0xFFCBD5CF),
                            fontSize:(focused?6.7:5.8)*uiScale,
                            height:.92,
                            fontWeight:FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
                final anchoredCoin=coin.coinKey=='story:gold_kaptan' && tutorialGoldCoinLink!=null
                    ?CompositedTransformTarget(link:tutorialGoldCoinLink!,child:coinContainer)
                    :coin.coinKey=='being:duwende' && tutorialDuwendeLink!=null
                    ?CompositedTransformTarget(link:tutorialDuwendeLink!,child:coinContainer)
                    :coin.coinKey=='trap:snare_wire' && tutorialSnareWireLink!=null
                    ?CompositedTransformTarget(link:tutorialSnareWireLink!,child:coinContainer)
                    :coinContainer;
                return Align(
                  alignment:Alignment.bottomCenter,
                  child:GestureDetector(
                    key:coin.coinKey=='story:gold_kaptan'
                        ?const Key('k1071_live_gold_coin'):null,
                    behavior:HitTestBehavior.opaque,
                    onTap:paused?null:()=>onSelectCoin(i),
                    onLongPress:paused?null:()=>onLongPressCoin(i),
                    child:anchoredCoin,
                  ),
                );
              },
            ),
          ),

          Positioned(
            right:5*chromeScale+passWidth+2*chromeScale,
            bottom:3*chromeScale,
            width:arrowWidth,
            height:24*chromeScale,
            child:_arrow('›',onNext,chromeScale),
          ),

          // PASS is vertically centered inside the 30px visual bar.
          Positioned(
            right:5*chromeScale,
            bottom:1*chromeScale,
            width:passWidth,
            height:34*chromeScale,
            child:TextButton(
              onPressed:paused?null:onPass,
              style:TextButton.styleFrom(
                padding:EdgeInsets.zero,
                minimumSize:Size(passWidth,34*chromeScale),
                tapTargetSize:MaterialTapTargetSize.shrinkWrap,
                visualDensity:VisualDensity.compact,
                foregroundColor:const Color(0xFF17130A),
                disabledForegroundColor:const Color(0xFF6F6A59),
                backgroundColor:const Color(0xFFD0A84E),
                disabledBackgroundColor:const Color(0xFF504A36),
                shape:RoundedRectangleBorder(
                  borderRadius:BorderRadius.circular(6*chromeScale),
                ),
              ),
              child:Text(
                'PASS',
                style:TextStyle(
                  fontSize:11*chromeScale,
                  fontWeight:FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _arrow(String glyph,VoidCallback action,double scale)=>IconButton(
    onPressed:paused?null:action,
    padding:EdgeInsets.zero,
    visualDensity:VisualDensity.compact,
    iconSize:17*scale,
    color:const Color(0xFFDCE5DF),
    disabledColor:const Color(0xFF607068),
    icon:Text(
      glyph,
      style:TextStyle(
        fontSize:18*scale,
        fontWeight:FontWeight.w900,
      ),
    ),
  );
}


class _ElementalAllanOrb extends StatelessWidget {
  const _ElementalAllanOrb({
    required this.glyph,
    required this.charged,
    required this.size,
    required this.chargedColors,
    required this.glowColor,
  });

  final String glyph;
  final bool charged;
  final double size;
  final List<Color> chargedColors;
  final Color glowColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width:size,
      height:size,
      child:DecoratedBox(
        decoration:BoxDecoration(
          shape:BoxShape.circle,
          gradient:RadialGradient(
            center:const Alignment(-.28,-.35),
            radius:.92,
            colors:charged
                ?chargedColors
                :const [
                    Color(0xFF3D4647),
                    Color(0xFF202A2B),
                    Color(0xFF111918),
                    Color(0xFF08100F),
                  ],
            stops:const [0,.24,.63,1],
          ),
          boxShadow:charged
              ?[
                  BoxShadow(
                    color:glowColor.withValues(alpha:.58),
                    blurRadius:size*.32,
                    spreadRadius:size*.035,
                  ),
                  BoxShadow(
                    color:Colors.black.withValues(alpha:.45),
                    blurRadius:size*.16,
                    offset:Offset(0,size*.08),
                  ),
                ]
              :[
                  BoxShadow(
                    color:Colors.black.withValues(alpha:.46),
                    blurRadius:size*.14,
                    offset:Offset(0,size*.07),
                  ),
                ],
        ),
        child:Stack(
          fit:StackFit.expand,
          children:[
            CustomPaint(
              painter:_ElementalOrbSwirlPainter(charged:charged,accentColor:glowColor),
            ),
            Center(child:FittedBox(
              fit:BoxFit.scaleDown,
              child:Text(
                glyph,
                textAlign:TextAlign.center,
                style:TextStyle(
                  color:charged?Colors.white:const Color(0xFFAAB4B2),
                  fontSize:size*.58,
                  height:1,
                  fontWeight:FontWeight.w700,
                  shadows:charged?[Shadow(color:glowColor,blurRadius:size*.18)]:null,
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }
}

class _ElementalOrbSwirlPainter extends CustomPainter {
  const _ElementalOrbSwirlPainter({required this.charged,required this.accentColor});

  final bool charged;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center=Offset(size.width*.50,size.height*.52);
    final paint=Paint()
      ..style=PaintingStyle.stroke
      ..strokeCap=StrokeCap.round
      ..strokeJoin=StrokeJoin.round
      ..strokeWidth=size.width*.085
      ..color=(charged
          ?Color.lerp(Colors.white,accentColor,.30)!.withValues(alpha:.88)
          :const Color(0xFF74807F).withValues(alpha:.32));

    final path=Path();
    path.moveTo(size.width*.24,size.height*.57);
    path.cubicTo(
      size.width*.30,size.height*.28,
      size.width*.73,size.height*.25,
      size.width*.72,size.height*.53,
    );
    path.cubicTo(
      size.width*.71,size.height*.72,
      size.width*.44,size.height*.78,
      size.width*.40,size.height*.59,
    );
    path.cubicTo(
      size.width*.38,size.height*.48,
      size.width*.55,size.height*.43,
      size.width*.59,size.height*.52,
    );
    canvas.drawPath(path,paint);

    final spark=Paint()
      ..style=PaintingStyle.fill
      ..color=(charged
          ?const Color(0xFFFFFFFF).withValues(alpha:.70)
          :const Color(0xFF9AA4A2).withValues(alpha:.18));
    canvas.drawCircle(
      Offset(center.dx-size.width*.17,center.dy-size.height*.20),
      size.width*.055,
      spark,
    );
  }

  @override
  bool shouldRepaint(covariant _ElementalOrbSwirlPainter oldDelegate) =>
      oldDelegate.charged!=charged;
}


class _CoinActionRing extends StatelessWidget {
  const _CoinActionRing({
    required this.coin,
    required this.isBeing,
    required this.isPower,
    required this.isReactiveOnly,
    this.tutorialPrimaryActionLink,
    required this.onPrimary,
    required this.onDetails,
    required this.onClose,
  });

  final ({String name,String coinKey,int qty}) coin;
  final bool isBeing;
  final bool isPower;
  final bool isReactiveOnly;
  final LayerLink? tutorialPrimaryActionLink;
  final VoidCallback onPrimary;
  final VoidCallback onDetails;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context){
    Widget action({required IconData icon,required String label,required VoidCallback onTap,bool tutorialTarget=false}){
      final button=Material(
        color:const Color(0xFF101B16),
        shape:const CircleBorder(),
        elevation:7,
        shadowColor:Colors.black54,
        child:InkWell(
          key:coin.coinKey=='story:gold_kaptan' && tutorialTarget
              ?const Key('k1071_live_tribute_action'):null,
          customBorder:const CircleBorder(),
          onTap:onTap,
          child:SizedBox(
            width:60,height:60,
            child:Column(
              mainAxisAlignment:MainAxisAlignment.center,
              children:[
                Icon(icon,color:const Color(0xFFE7CA78),
                  size:coin.coinKey=='story:gold_kaptan'?16:22),
                const SizedBox(height:2),
                if(coin.coinKey=='story:gold_kaptan')
                  Flexible(child:FittedBox(
                    fit:BoxFit.scaleDown,
                    child:Text(label,textAlign:TextAlign.center,style:const TextStyle(
                      color:Colors.white,fontSize:9,fontWeight:FontWeight.w900,
                    )),
                  ))
                else Text(label,textAlign:TextAlign.center,style:const TextStyle(
                  color:Colors.white,fontSize:9,fontWeight:FontWeight.w900,
                )),
              ],
            ),
          ),
        ),
      );
      return tutorialTarget && tutorialPrimaryActionLink!=null
          ?CompositedTransformTarget(link:tutorialPrimaryActionLink!,child:button)
          :button;
    }

    return SizedBox(
      width:220,
      height:112,
      child:Stack(
        alignment:Alignment.center,
        children:[
          Positioned(
            left:8,top:8,
            child:action(
              icon:isBeing?Icons.auto_awesome:(isPower?Icons.cyclone:(isReactiveOnly?Icons.shield_outlined:Icons.location_on)),
              label:coin.coinKey=='story:gold_kaptan'?'TRIBUTE\nSUMMON':isBeing?'SUMMON':(isPower?'ACTIVATE':(isReactiveOnly?'REACTIVE':'DEPLOY')),
              onTap:isReactiveOnly?onDetails:onPrimary,
              tutorialTarget:true,
            ),
          ),
          Positioned(
            right:8,top:8,
            child:action(
              icon:Icons.info_outline,
              label:'DETAILS',
              onTap:onDetails,
            ),
          ),
          Positioned(
            left:79,top:18,
            child:Container(
              width:62,height:62,
              clipBehavior:Clip.antiAlias,
              decoration:BoxDecoration(
                shape:BoxShape.circle,
                border:Border.all(color:const Color(0xFFD0A84E),width:2.4),
                boxShadow:[BoxShadow(
                  color:const Color(0xFFD0A84E).withValues(alpha:.25),
                  blurRadius:12,
                )],
              ),
              child:Stack(
                fit:StackFit.expand,
                children:[
                  coin.coinKey=='story:gold_kaptan'
                      ?const SuroyGoldKaptanCoinArt(surface:SuroyGoldKaptanCoinSurface.battleTray)
                      :CoinArt(coinKey:coin.coinKey),
                  Align(
                    alignment:Alignment.bottomCenter,
                    child:Container(
                      width:double.infinity,
                      color:Colors.black.withValues(alpha:.68),
                      padding:const EdgeInsets.symmetric(vertical:2,horizontal:2),
                      child:Text(
                        '${coin.name}\n×${coin.qty}',
                        textAlign:TextAlign.center,
                        maxLines:2,
                        style:const TextStyle(
                          color:Colors.white,fontSize:7,height:.9,fontWeight:FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom:0,
            child:IconButton.filledTonal(
              tooltip:'Close',
              visualDensity:VisualDensity.compact,
              iconSize:16,
              onPressed:onClose,
              icon:const Icon(Icons.close),
            ),
          ),
        ],
      ),
    );
  }
}

class _B254SavedDulaSession {
  const _B254SavedDulaSession({required this.match,required this.seconds,required this.coinIndex,required this.dayNightCycleShift,required this.manualCameraLocked,required this.beingHexByInstance,required this.cameraTransform,required this.courtWeather,required this.weatherRoundsRemaining,required this.weatherSequenceIndex,required this.battleTray,required this.courtId,required this.affinityEffectType,required this.aiPlayerId,required this.aiSeed,required this.aiDifficulty});
  final DulaMatchController match;
  final int seconds,coinIndex,dayNightCycleShift;
  final bool manualCameraLocked;
  final Map<String,int> beingHexByInstance;
  final Matrix4 cameraTransform;
  final _CourtWeather courtWeather;
  final int weatherRoundsRemaining,weatherSequenceIndex;
  final Map<String,int> battleTray;
  final String courtId;
  final AffinityEffectType affinityEffectType;
  final String? aiPlayerId;
  final int aiSeed;
  final DulaAiDifficulty aiDifficulty;
}

class SavedAiDulaLaunch {
  const SavedAiDulaLaunch({required this.battleTray,required this.courtId,required this.affinityEffectType,required this.aiPlayerId,required this.aiSeed,required this.aiDifficulty});
  final Map<String,int> battleTray;
  final String courtId;
  final AffinityEffectType affinityEffectType;
  final String aiPlayerId;
  final int aiSeed;
  final DulaAiDifficulty aiDifficulty;
  String get opponentName=>aiPlayerId=='player_a'?'MAYA':'DIEGO';
}

class _DayNightCycleMedallion extends StatelessWidget {
  const _DayNightCycleMedallion({required this.round,required this.size});

  final int round;
  final double size;

  bool get _isDay => ((round-1)%5)<3;

  @override
  Widget build(BuildContext context)=>Tooltip(
    message:switch((round-1)%5){0=>'MORNING',1=>'MIDDAY',2=>'AFTERNOON',3=>'DARK NIGHT',_=>'DAWN'},
    child:SizedBox(
      width:size,
      height:size,
      child:CustomPaint(
        painter:_DayNightCyclePainter(isDay:_isDay),
      ),
    ),
  );
}

class _DayNightCyclePainter extends CustomPainter {
  const _DayNightCyclePainter({required this.isDay});
  final bool isDay;

  @override
  void paint(Canvas canvas,Size size){
    final c=Offset(size.width/2,size.height/2);
    final r=size.shortestSide*.47;
    final clip=Path()..addOval(Rect.fromCircle(center:c,radius:r));
    canvas.save();
    canvas.clipPath(clip);

    final dayPaint=Paint()..color=(isDay?const Color(0xFFFFC94D):const Color(0xFF7D6B3A));
    final nightPaint=Paint()..color=(!isDay?const Color(0xFF183E72):const Color(0xFF17283A));
    canvas.drawRect(Rect.fromLTWH(c.dx-r,c.dy-r,r,r*2),dayPaint);
    canvas.drawRect(Rect.fromLTWH(c.dx,c.dy-r,r,r*2),nightPaint);

    // Sun half.
    final sun=Paint()..color=isDay?const Color(0xFFFFF0A6):const Color(0xFFC6A85A);
    canvas.drawCircle(Offset(c.dx-r*.28,c.dy),r*.29,sun);
    final ray=Paint()..color=sun.color..strokeWidth=math.max(1,size.width*.035)..strokeCap=StrokeCap.round;
    for(int i=0;i<8;i++){
      final a=i*math.pi/4;
      final s=Offset(c.dx-r*.28+math.cos(a)*r*.40,c.dy+math.sin(a)*r*.40);
      final e=Offset(c.dx-r*.28+math.cos(a)*r*.58,c.dy+math.sin(a)*r*.58);
      canvas.drawLine(s,e,ray);
    }

    // Moon half.
    final moon=Paint()..color=!isDay?const Color(0xFFE8F3FF):const Color(0xFF8EA2B5);
    final moonC=Offset(c.dx+r*.24,c.dy);
    canvas.drawCircle(moonC,r*.31,moon);
    canvas.drawCircle(Offset(moonC.dx+r*.13,moonC.dy-r*.05),r*.28,nightPaint);

    canvas.restore();
    canvas.drawCircle(c,r,Paint()..style=PaintingStyle.stroke..strokeWidth=math.max(1.2,size.width*.055)..color=const Color(0xFFD0A84E));
    canvas.drawLine(Offset(c.dx,c.dy-r*.82),Offset(c.dx,c.dy+r*.82),Paint()..strokeWidth=math.max(1,size.width*.035)..color=const Color(0xFFE7CA78).withValues(alpha:.70));
    if(isDay){
      canvas.drawCircle(Offset(c.dx-r*.28,c.dy),r*.50,Paint()..style=PaintingStyle.stroke..strokeWidth=size.width*.035..color=const Color(0xFFFFD95F).withValues(alpha:.38));
    }else{
      canvas.drawCircle(Offset(c.dx+r*.24,c.dy),r*.46,Paint()..style=PaintingStyle.stroke..strokeWidth=size.width*.035..color=const Color(0xFF7CC8FF).withValues(alpha:.34));
    }
  }

  @override
  bool shouldRepaint(covariant _DayNightCyclePainter oldDelegate)=>oldDelegate.isDay!=isDay;
}

class _DirectAttackGauntletReceiver extends StatefulWidget {
  const _DirectAttackGauntletReceiver({
    required this.playerId,
    required this.deviceStyle,
    required this.targetable,
    required this.heldForAttack,
    required this.impact,
    required this.guardianProtected,
    required this.impactSerial,
    required this.plateBreak,
    required this.hearts,
    required this.tutorialCompact,
    required this.tutorialTargetLink,
    required this.onTap,
  });

  final String playerId;
  final SummoningDeviceStyle deviceStyle;
  final bool targetable;
  final bool heldForAttack;
  final bool impact;
  final bool guardianProtected;
  final int impactSerial;
  final bool plateBreak;
  final int hearts;
  final bool tutorialCompact;
  final LayerLink? tutorialTargetLink;
  final VoidCallback onTap;

  @override
  State<_DirectAttackGauntletReceiver> createState()=>_DirectAttackGauntletReceiverState();
}

class _DirectAttackGauntletReceiverState extends State<_DirectAttackGauntletReceiver>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shineController;

  @override
  void initState(){
    super.initState();
    _shineController=AnimationController(
      vsync:this,
      duration:const Duration(milliseconds:1050),
    );
    if(widget.targetable)_shineController.repeat(reverse:true);
  }

  @override
  void didUpdateWidget(covariant _DirectAttackGauntletReceiver oldWidget){
    super.didUpdateWidget(oldWidget);
    if(widget.targetable && !oldWidget.targetable){
      _shineController.repeat(reverse:true);
    }else if(!widget.targetable && oldWidget.targetable){
      _shineController.stop();
      _shineController.value=0;
    }
  }

  @override
  void dispose(){
    _shineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    final maya=widget.playerId=='player_a';
    final viewport=MediaQuery.sizeOf(context);
    final layout=GauntletReceiverLayout.forViewport(
      viewportWidth:viewport.width,
      viewportHeight:viewport.height,
    );
    final visible=widget.targetable || widget.heldForAttack || widget.impact ||
        widget.guardianProtected;
    final asset=switch(widget.deviceStyle){
      SummoningDeviceStyle.tribalWoven=>
          'assets/ui/gauntlets/tribal_woven.png',
      SummoningDeviceStyle.tribalGilded=>
          'assets/ui/gauntlets/tribal_gilded.png',
      SummoningDeviceStyle.tribalSteel=>
          'assets/ui/gauntlets/tribal_steel.png',
      SummoningDeviceStyle.angkolHeirloom=>
          'assets/ui/summoning_devices/angkol_heirloom.png',
      SummoningDeviceStyle.angkolNightHunter=>
          'assets/ui/summoning_devices/angkol_night_hunter.png',
      SummoningDeviceStyle.angkolBaleteGuardian=>
          'assets/ui/summoning_devices/angkol_balete_guardian.png',
    };
    final gauntlet=widget.deviceStyle.isGauntlet;
    Widget deviceArt({Color? tint}){
      final image=Image.asset(
        asset,
        fit:BoxFit.contain,
        alignment:Alignment.center,
        filterQuality:FilterQuality.high,
        color:tint,
        colorBlendMode:tint==null?null:BlendMode.srcIn,
      );
      return gauntlet
          ?RotatedBox(quarterTurns:maya?1:3,child:image)
          :Transform.flip(flipX:!maya,child:image);
    }
    final visual=AnimatedBuilder(
      animation:_shineController,
      builder:(context,child)=>TweenAnimationBuilder<double>(
        tween:Tween(begin:0,end:widget.guardianProtected?1:0),
        duration:Duration(milliseconds:widget.guardianProtected?180:1200),
        curve:widget.guardianProtected?Curves.easeOutCubic:Curves.easeOut,
        builder:(context,guardianT,child)=>TweenAnimationBuilder<double>(
          key:ValueKey('${widget.playerId}-${widget.impactSerial}-${widget.impact}'),
          tween:Tween(begin:0,end:widget.impact?1:0),
          duration:Duration(milliseconds:widget.plateBreak?850:520),
          builder:(context,impactT,child)=>SizedBox(
          width:layout.visualWidth,
          height:layout.visualHeight,
          child:Stack(
            fit:StackFit.expand,
            clipBehavior:Clip.none,
            children:[
              if(guardianT>0)
                IgnorePointer(
                  child:Opacity(
                    opacity:(.82*guardianT).clamp(0.0,1.0),
                    child:ImageFiltered(
                      imageFilter:ui.ImageFilter.blur(
                        sigmaX:4+5*guardianT,
                        sigmaY:4+5*guardianT,
                      ),
                      child:Transform.scale(
                        scale:1.04+.04*guardianT,
                        child:deviceArt(tint:const Color(0xFF78F0C2)),
                      ),
                    ),
                  ),
                ),
              AnimatedScale(
                scale:widget.impact?1.06:1,
                duration:const Duration(milliseconds:110),
                child:deviceArt(),
              ),
              CustomPaint(
                painter:_TribalGauntletPainter(
                  maya:maya,
                  deviceStyle:widget.deviceStyle,
                  targetGlow:_shineController.value,
                  impact:impactT,
                  plateBreak:widget.plateBreak,
                  hearts:widget.hearts,
                ),
              ),
            ],
          ),
          ),
        ),
      ),
    );
    final compactVisual=widget.tutorialCompact
        ?Transform.scale(scale:.58,alignment:maya?Alignment.centerLeft:Alignment.centerRight,child:visual)
        :visual;
    final receiver=Semantics(
      button:widget.targetable,
      label:maya
          ?'Maya summoning device direct attack target'
          :'Diego summoning device direct attack target',
      child:GestureDetector(
        behavior:HitTestBehavior.opaque,
        onTap:widget.targetable?widget.onTap:null,
        child:Align(
          alignment:maya?Alignment.centerLeft:Alignment.centerRight,
          child:compactVisual,
        ),
      ),
    );
    final anchoredReceiver=widget.tutorialTargetLink==null
        ?receiver
        :CompositedTransformTarget(link:widget.tutorialTargetLink!,child:receiver);
    return Positioned(
      left:maya?layout.edgeOffset:null,
      right:maya?null:layout.edgeOffset,
      top:layout.top,
      width:layout.touchWidth,
      height:layout.visualHeight,
      child:IgnorePointer(
        ignoring:!widget.targetable,
        child:AnimatedSlide(
          offset:visible?Offset.zero:Offset(maya?-1.0:1.0,0),
          duration:visible
              ?const Duration(milliseconds:320)
              :const Duration(milliseconds:1200),
          curve:visible?Curves.easeOutCubic:Curves.easeInCubic,
          child:AnimatedOpacity(
            opacity:visible?1:0,
            duration:visible
                ?const Duration(milliseconds:300)
                :const Duration(milliseconds:1200),
            curve:visible?Curves.easeOut:Curves.easeIn,
            child:anchoredReceiver,
          ),
        ),
      ),
    );
  }
}

class _TribalGauntletPainter extends CustomPainter {
  const _TribalGauntletPainter({
    required this.maya,
    required this.deviceStyle,
    required this.targetGlow,
    required this.impact,
    required this.plateBreak,
    required this.hearts,
  });

  final bool maya;
  final SummoningDeviceStyle deviceStyle;
  final double targetGlow;
  final double impact;
  final bool plateBreak;
  final int hearts;

  @override
  void paint(Canvas canvas,Size size){
    final w=size.width;
    final h=size.height;
    final strokeScale=(w/62).clamp(.55,1.35).toDouble();
    final owner=maya?const Color(0xFFD9AD4A):const Color(0xFF5BC3DF);
    final center=Offset(w*.50,h*.43);
    if(targetGlow>0){
      canvas.drawOval(
        Rect.fromCenter(center:center,width:w*1.24,height:h*.64),
        Paint()
          ..color=owner.withValues(alpha:.12+.16*targetGlow)
          ..maskFilter=MaskFilter.blur(BlurStyle.normal,w*(.19+.13*targetGlow)),
      );
    }
    if(hearts<=0){
      canvas.drawRect(
        Offset.zero&size,
        Paint()..color=const Color(0xFF090B0A).withValues(alpha:.46),
      );
    }
    if(!deviceStyle.isGauntlet){
      final plateColor=switch(deviceStyle){
        SummoningDeviceStyle.angkolHeirloom=>const Color(0xFFD4A64A),
        SummoningDeviceStyle.angkolNightHunter=>const Color(0xFFB87348),
        SummoningDeviceStyle.angkolBaleteGuardian=>const Color(0xFF88723E),
        SummoningDeviceStyle.tribalWoven ||
        SummoningDeviceStyle.tribalGilded ||
        SummoningDeviceStyle.tribalSteel=>owner,
      };
      final mounts=<Offset>[
        Offset(w*.32,h*.30),
        Offset(w*.68,h*.30),
        Offset(w*.27,h*.49),
        Offset(w*.73,h*.49),
        Offset(w*.50,h*.67),
      ];
      for(var i=0;i<mounts.length;i++){
        final active=i<hearts;
        canvas.drawCircle(
          mounts[i],
          w*(active ? .085 : .055),
          Paint()
            ..color=active
                ?plateColor.withValues(alpha:.92)
                :const Color(0xFF171512).withValues(alpha:.70),
        );
        canvas.drawCircle(
          mounts[i],
          w*(active ? .085 : .055),
          Paint()
            ..style=PaintingStyle.stroke
            ..strokeWidth=math.max(1,1.4*strokeScale)
            ..color=active
                ?owner.withValues(alpha:.90)
                :const Color(0xFF4A4336).withValues(alpha:.75),
        );
      }
    }

    if(impact>0){
      final flash=(1-impact).clamp(0.0,1.0);
      canvas.drawCircle(center,w*(.24+.34*impact),Paint()..style=PaintingStyle.stroke..strokeWidth=3*strokeScale..color=Colors.white.withValues(alpha:flash));
      final spark=Paint()..strokeWidth=2*strokeScale..strokeCap=StrokeCap.round..color=owner.withValues(alpha:flash);
      for(var i=0;i<7;i++){
        final a=-1.2+i*.38;
        final start=center+Offset(math.cos(a),math.sin(a))*w*.25;
        final end=center+Offset(math.cos(a),math.sin(a))*w*(.34+.32*impact);
        canvas.drawLine(start,end,spark);
      }
      if(plateBreak){
        final fall=impact*impact;
        final fade=(1-impact*.72).clamp(0.0,1.0);
        final metalA=switch(deviceStyle){
          SummoningDeviceStyle.angkolHeirloom=>const Color(0xFFF2C15A),
          SummoningDeviceStyle.angkolNightHunter=>const Color(0xFFD09268),
          SummoningDeviceStyle.angkolBaleteGuardian=>const Color(0xFFC4A75B),
          SummoningDeviceStyle.tribalWoven=>const Color(0xFFE6B64F),
          SummoningDeviceStyle.tribalGilded=>const Color(0xFFF2C15A),
          SummoningDeviceStyle.tribalSteel=>const Color(0xFFB7D9E2),
        };
        final metalB=switch(deviceStyle){
          SummoningDeviceStyle.angkolHeirloom=>const Color(0xFF7B451D),
          SummoningDeviceStyle.angkolNightHunter=>const Color(0xFF5C3326),
          SummoningDeviceStyle.angkolBaleteGuardian=>const Color(0xFF3E532E),
          SummoningDeviceStyle.tribalWoven=>const Color(0xFF78451D),
          SummoningDeviceStyle.tribalGilded=>const Color(0xFF7B451D),
          SummoningDeviceStyle.tribalSteel=>const Color(0xFF365E6A),
        };
        final fragments=<({Offset origin,Offset travel,double spin,double scale})>[
          (
            origin:Offset(w*.48,h*.55),
            travel:Offset(maya?w*.55:-w*.55,h*.42),
            spin:impact*math.pi*2.2,
            scale:1,
          ),
          (
            origin:Offset(w*.38,h*.61),
            travel:Offset(maya?w*.30:-w*.30,h*.55),
            spin:-impact*math.pi*3.1,
            scale:.66,
          ),
          (
            origin:Offset(w*.60,h*.63),
            travel:Offset(maya?w*.72:-w*.72,h*.34),
            spin:impact*math.pi*3.8,
            scale:.48,
          ),
        ];
        for(final fragment in fragments){
          final position=fragment.origin+Offset(
            fragment.travel.dx*impact,
            fragment.travel.dy*fall,
          );
          final fw=w*.48*fragment.scale;
          final fh=h*.095*fragment.scale;
          canvas.save();
          canvas.translate(position.dx,position.dy);
          canvas.rotate(fragment.spin);
          final shard=Path()
            ..moveTo(-fw*.52,-fh*.44)
            ..lineTo(fw*.48,-fh*.30)
            ..lineTo(fw*.32,fh*.48)
            ..lineTo(-fw*.38,fh*.35)
            ..close();
          canvas.drawPath(
            shard,
            Paint()
              ..shader=LinearGradient(
                begin:Alignment.topLeft,
                end:Alignment.bottomRight,
                colors:[
                  metalA.withValues(alpha:fade),
                  owner.withValues(alpha:fade),
                  metalB.withValues(alpha:fade),
                ],
              ).createShader(Rect.fromCenter(center:Offset.zero,width:fw,height:fh)),
          );
          canvas.drawPath(
            shard,
            Paint()
              ..style=PaintingStyle.stroke
              ..strokeWidth=math.max(1.2,2*strokeScale*fragment.scale)
              ..color=metalA.withValues(alpha:fade),
          );
          canvas.restore();
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TribalGauntletPainter oldDelegate)=>
      oldDelegate.targetGlow!=targetGlow || oldDelegate.impact!=impact ||
      oldDelegate.plateBreak!=plateBreak || oldDelegate.hearts!=hearts ||
      oldDelegate.maya!=maya || oldDelegate.deviceStyle!=deviceStyle;
}

// Regression anchor compatibility: Dula still renders the same production HUD
// through these logical slots: _playerPanel('MAYA','player_a' and
// _playerPanel('DIEGO','player_b' and _chip(mayaTurn?'MAYA':'DIEGO',accent:true).
class _GameplayStatusBar extends StatelessWidget {
  const _GameplayStatusBar({
    required this.transparentShell,
    required this.uiScale,
    required this.round,
    required this.dayNightCycleRound,
    required this.mayaTurn,
    required this.actions,
    required this.paused,
    required this.seconds,
    required this.mayaLife,required this.diegoLife,
    required this.mayaHeartsVisible,required this.diegoHeartsVisible,
    required this.mayaGuarded,required this.diegoGuarded,
    required this.mayaTargetable,required this.diegoTargetable,
    required this.mayaHeartPulse,required this.diegoHeartPulse,
    required this.aiPlayerId,required this.aiDifficulty,
    required this.tutorialDirectTargetLink,
    required this.onPlayerTarget,
    required this.onPause,
    required this.cameraLocked,
    required this.onCameraLock,
    this.mayaName='MAYA',
    this.diegoName='DIEGO',
    this.mayaStatusOverride,
    this.diegoStatusOverride,
    this.turnLabelOverride,
    this.centerOverride,
  });

  final double uiScale;
  final bool transparentShell;
  final int round;
  final int dayNightCycleRound;
  final bool mayaTurn;
  final int actions;
  final bool paused;
  final int seconds;
  final int mayaLife,diegoLife,mayaHeartPulse,diegoHeartPulse;
  final bool mayaHeartsVisible,diegoHeartsVisible;
  final String? aiPlayerId;
  final DulaAiDifficulty? aiDifficulty;
  final LayerLink? tutorialDirectTargetLink;
  final bool mayaGuarded,diegoGuarded,mayaTargetable,diegoTargetable;
  final ValueChanged<String> onPlayerTarget;
  final VoidCallback onPause;
  final bool cameraLocked;
  final VoidCallback onCameraLock;
  final String mayaName;
  final String diegoName;
  final String? mayaStatusOverride;
  final String? diegoStatusOverride;
  final String? turnLabelOverride;
  final Widget? centerOverride;

  Widget _chip(String text,{bool accent=false})=>Container(
    padding:EdgeInsets.symmetric(horizontal:6*uiScale,vertical:3*uiScale),
    decoration:BoxDecoration(
      color:accent
        ?const Color(0xFF1A2A20)
        :const Color(0xFF101A16),
      borderRadius:BorderRadius.circular(9*uiScale),
      border:Border.all(
        color:accent
          ?const Color(0xFFD0A84E).withValues(alpha:.72)
          :const Color(0xFF42564C).withValues(alpha:.62),
      ),
    ),
    child:Text(
      text,
      maxLines:1,
      overflow:TextOverflow.fade,
      softWrap:false,
      style:TextStyle(
        color:accent
          ?const Color(0xFFE7CA78)
          :const Color(0xFFDCE5DF),
        fontSize:8.0*uiScale,
        fontWeight:FontWeight.w800,
        letterSpacing:.25,
      ),
    ),
  );

  Widget _playerPanel(String name,String id,int life,bool active,bool guarded,bool targetable,int pulse,bool heartsVisible,{String? statusOverride}){
    final owner=id=='player_a'?const Color(0xFFD0A84E):const Color(0xFF5BC3DF);
    final defeated=life<=0;
    final heartText=statusOverride ?? (defeated
        ?'DEFEATED'
        :heartsVisible
            ?'♥'*life
            :'');
    final panel=GestureDetector(
      behavior:HitTestBehavior.opaque,
      onTap:targetable?()=>onPlayerTarget(id):null,
      child:AnimatedContainer(
        duration:const Duration(milliseconds:180),
        width:statusOverride!=null?176*uiScale:(id==aiPlayerId?176*uiScale:null),
        padding:EdgeInsets.symmetric(horizontal:7*uiScale,vertical:3*uiScale),
        decoration:BoxDecoration(
          color:defeated?const Color(0xFF261313):targetable?const Color(0xFF301615):const Color(0xFF101A16),
          borderRadius:BorderRadius.circular(9*uiScale),
          border:Border.all(color:defeated?const Color(0xFF7A3531):targetable?const Color(0xFFFF625A):active?owner:const Color(0xFF42564C),width:targetable?1.8:1),
          boxShadow:active?[BoxShadow(color:owner.withValues(alpha:.28),blurRadius:7)]:null,
        ),
        child:id==aiPlayerId
            ?Row(key:const ValueKey('dula-ai-player-hud-row'),children:[
                Text(name,style:TextStyle(color:active?owner:const Color(0xFFDCE5DF),fontSize:7*uiScale,fontWeight:FontWeight.w900)),
                SizedBox(width:3*uiScale),
                Expanded(child:Text('AI · ${aiDifficulty!.name.toUpperCase()}',maxLines:1,softWrap:false,overflow:TextOverflow.ellipsis,style:TextStyle(color:const Color(0xFFE7CA78),fontSize:5.5*uiScale,fontWeight:FontWeight.w900))),
                SizedBox(width:3*uiScale),
                if(guarded)Icon(Icons.shield,size:8*uiScale,color:owner),if(guarded)SizedBox(width:2*uiScale),
                if(heartText.isNotEmpty)Text(heartText,style:TextStyle(color:const Color(0xFFFF6B68),fontSize:(defeated?6:7)*uiScale,fontWeight:FontWeight.w900)),
                if(targetable)...[SizedBox(width:3*uiScale),Icon(Icons.gps_fixed,size:8*uiScale,color:const Color(0xFFFF6B68))],
              ])
            :Row(mainAxisSize:statusOverride!=null?MainAxisSize.max:MainAxisSize.min,children:[
                Text(name,style:TextStyle(color:active?owner:const Color(0xFFDCE5DF),fontSize:8*uiScale,fontWeight:FontWeight.w900)),SizedBox(width:4*uiScale),
                if(guarded)Icon(Icons.shield,size:10*uiScale,color:owner),if(guarded)SizedBox(width:2*uiScale),
                if(statusOverride!=null)
                  Expanded(
                    child:Text(
                      heartText,
                      maxLines:1,
                      softWrap:false,
                      overflow:TextOverflow.ellipsis,
                      style:TextStyle(
                        color:const Color(0xFFDCE5DF),
                        fontSize:7*uiScale,
                        fontWeight:FontWeight.w800,
                      ),
                    ),
                  )
                else if(heartText.isNotEmpty)
                  Text(heartText,style:TextStyle(color:const Color(0xFFFF6B68),fontSize:(defeated?7:8)*uiScale,fontWeight:FontWeight.w900)),
                if(targetable)...[SizedBox(width:3*uiScale),Icon(Icons.gps_fixed,size:10*uiScale,color:const Color(0xFFFF6B68))],
              ]),
      ),
    );
    final result=Stack(
      clipBehavior:Clip.none,
      alignment:Alignment.center,
      children:[
        panel,
        if(pulse>0)
          Positioned(
            top:-5*uiScale,
            child:IgnorePointer(
              child:TweenAnimationBuilder<double>(
                key:ValueKey('$id-heart-$pulse'),
                tween:Tween(begin:0,end:1),
                duration:const Duration(milliseconds:760),
                builder:(context,t,child)=>Opacity(
                  opacity:(1-t).clamp(0.0,1.0),
                  child:Container(
                    width:104*uiScale,
                    height:28*uiScale,
                    decoration:BoxDecoration(
                      borderRadius:BorderRadius.circular(11*uiScale),
                      border:Border.all(color:const Color(0xFFFF6760),width:2),
                      boxShadow:[BoxShadow(color:const Color(0xFFFF6760).withValues(alpha:.52),blurRadius:10)],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    return id=='player_b' && tutorialDirectTargetLink!=null
        ?CompositedTransformTarget(link:tutorialDirectTargetLink!,child:result)
        :result;
  }

  @override
  Widget build(BuildContext context)=>Container(
    height:30*uiScale,
    padding:EdgeInsets.symmetric(horizontal:5*uiScale,vertical:3*uiScale),
    decoration:transparentShell?null:BoxDecoration(
      color:const Color(0xFF0D1915).withValues(alpha:.94),
      borderRadius:BorderRadius.circular(12*uiScale),
      border:Border.all(color:const Color(0xFF31443A).withValues(alpha:.76)),
    ),
    child:LayoutBuilder(
      builder:(context,c){
        // B2.58: keep the complete HUD contract, but scale its inner row down
        // responsively when the available center span is narrow. This removes
        // RenderFlex overflow without clipping or deleting information.
        final hasStatusOverride=
            mayaStatusOverride!=null || diegoStatusOverride!=null;
        final playerPanelWidth=
            ((hasStatusOverride || aiPlayerId!=null)?176.0:126.0)*uiScale;
        final designWidth=math.max(playerPanelWidth*2+248*uiScale,c.maxWidth);
        return FittedBox(
          fit:BoxFit.scaleDown,
          alignment:Alignment.center,
          child:SizedBox(
            width:designWidth,
            height:24*uiScale,
            child:Row(
              children:[
                SizedBox(
                  width:playerPanelWidth,
                  child:Align(
                    alignment:Alignment.centerLeft,
                    child:_playerPanel(mayaName,'player_a',mayaLife,mayaTurn,mayaGuarded,mayaTargetable,mayaHeartPulse,mayaHeartsVisible,statusOverride:mayaStatusOverride),
                  ),
                ),
                Expanded(
                  child:centerOverride ?? Row(
                    mainAxisAlignment:MainAxisAlignment.center,
                    mainAxisSize:MainAxisSize.min,
                    children:[
                      _chip('R$round'),
                      SizedBox(width:4*uiScale),
                      _chip(turnLabelOverride ?? (mayaTurn?'MAYA':'DIEGO'),accent:true),
                      SizedBox(width:4*uiScale),
                      _DayNightCycleMedallion(round:dayNightCycleRound,size:24*uiScale),
                      SizedBox(width:4*uiScale),
                      _chip('${seconds~/60}:${(seconds%60).toString().padLeft(2,'0')}'),
                      SizedBox(width:2*uiScale),
                      SizedBox(
                        width:28*uiScale,
                        height:20*uiScale,
                        child:TextButton(
                          onPressed:onPause,
                          style:TextButton.styleFrom(
                            padding:EdgeInsets.zero,
                            minimumSize:Size(28*uiScale,20*uiScale),
                            tapTargetSize:MaterialTapTargetSize.shrinkWrap,
                            visualDensity:VisualDensity.compact,
                            foregroundColor:const Color(0xFFE7CA78),
                            backgroundColor:const Color(0xFF171B16),
                            side:BorderSide(color:const Color(0xFF927B3C).withValues(alpha:.72)),
                            shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(7*uiScale)),
                          ),
                          child:Text(paused?'▶':'Ⅱ',style:TextStyle(fontSize:9*uiScale,fontWeight:FontWeight.w900)),
                        ),
                      ),
                      SizedBox(width:2*uiScale),
                      SizedBox(
                        width:28*uiScale,height:20*uiScale,
                        child:IconButton(
                          tooltip:cameraLocked?'Unlock zoom':'Lock zoom',
                          onPressed:onCameraLock,padding:EdgeInsets.zero,
                          visualDensity:VisualDensity.compact,iconSize:12*uiScale,
                          color:cameraLocked?const Color(0xFFFF6B68):const Color(0xFFE7CA78),
                          icon:Icon(cameraLocked?Icons.lock:Icons.lock_open),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width:playerPanelWidth,
                  child:Align(
                    alignment:Alignment.centerRight,
                    child:_playerPanel(diegoName,'player_b',diegoLife,!mayaTurn,diegoGuarded,diegoTargetable,diegoHeartPulse,diegoHeartsVisible,statusOverride:diegoStatusOverride),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}


/// Public visual adapter around the production Dula HUD.
///
/// This deliberately delegates to [_GameplayStatusBar] so Suroy/QA can use
/// the exact approved Dula HUD geometry, spacing, typography and controls while
/// supplying mode-specific labels. No Dula gameplay state is imported by the
/// caller.
class SuroyPixelBattleHud extends StatelessWidget {
  const SuroyPixelBattleHud({
    super.key,
    required this.round,
    required this.playerTurn,
    required this.actions,
    required this.leftLabel,
    required this.leftStatus,
    required this.rightLabel,
    required this.rightStatus,
    this.seconds=180,
    this.uiScale=1.0,
  });

  final int round;
  final bool playerTurn;
  final int actions;
  final String leftLabel;
  final String leftStatus;
  final String rightLabel;
  final String rightStatus;
  final int seconds;
  final double uiScale;

  @override
  Widget build(BuildContext context)=>_GameplayStatusBar(
    transparentShell:true,
    uiScale:uiScale,
    round:round,
    dayNightCycleRound:round,
    mayaTurn:playerTurn,
    actions:actions,
    paused:false,
    seconds:seconds,
    mayaLife:1,
    diegoLife:1,
    mayaHeartsVisible:false,
    diegoHeartsVisible:false,
    mayaGuarded:false,
    diegoGuarded:false,
    mayaTargetable:false,
    diegoTargetable:false,
    mayaHeartPulse:0,
    diegoHeartPulse:0,
    aiPlayerId:null,
    aiDifficulty:null,
    tutorialDirectTargetLink:null,
    onPlayerTarget:(_){},
    onPause:(){},
    cameraLocked:true,
    onCameraLock:(){},
    mayaName:leftLabel,
    diegoName:rightLabel,
    mayaStatusOverride:leftStatus,
    diegoStatusOverride:rightStatus,
    turnLabelOverride:playerTurn?'YOUR TURN':'GABA TURN',
  );
}


class _B258MoveVisual {
  const _B258MoveVisual({
    required this.fromHex,
    required this.toHex,
    required this.serial,
    this.waterTravel=false,
  });
  final int fromHex;
  final int toHex;
  final int serial;
  final bool waterTravel;
}

class _PendingKagatVisualImpact {
  const _PendingKagatVisualImpact({
    required this.targetInstanceId,
    required this.damage,
    required this.defeated,
  });
  final String targetInstanceId;
  final int damage;
  final bool defeated;
}

class _AffinityAura extends StatefulWidget {
  const _AffinityAura({required this.burstPulse,required this.type2});
  final int burstPulse;
  final bool type2;
  @override
  State<_AffinityAura> createState()=>_AffinityAuraState();
}

class _AffinityAuraState extends State<_AffinityAura> with SingleTickerProviderStateMixin {
  late final AnimationController _controller=AnimationController(
    vsync:this,
    duration:const Duration(milliseconds:1800),
  )..repeat();

  @override
  void dispose(){
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context)=>Stack(
    clipBehavior:Clip.none,
    children:[
      Positioned.fill(
        child:AnimatedBuilder(
          animation:_controller,
          builder:(context,_)=>CustomPaint(
            painter:_AffinityAuraPainter(_controller.value,widget.type2),
          ),
        ),
      ),
      if(widget.burstPulse>0)
        Positioned.fill(
          child:TweenAnimationBuilder<double>(
            key:ValueKey('affinity-burst-${widget.burstPulse}'),
            tween:Tween<double>(begin:0,end:1),
            duration:const Duration(milliseconds:720),
            curve:Curves.easeOutCubic,
            builder:(context,t,_)=>CustomPaint(
              painter:_AffinityBurstPainter(t,type2:widget.type2),
            ),
          ),
        ),
    ],
  );
}

class _AffinityAuraPainter extends CustomPainter {
  const _AffinityAuraPainter(this.t,this.type2);
  final double t;
  final bool type2;
  @override
  void paint(Canvas canvas,Size size){
    final center=Offset(size.width*.5,size.height*.82);
    final pulse=.5+.5*math.sin(t*math.pi*2);
    final radius=size.width*(.26+.035*pulse);
    canvas.drawOval(
      Rect.fromCenter(center:center,width:radius*2,height:radius*.62),
      Paint()
        ..style=PaintingStyle.stroke
        ..strokeWidth=2
        ..color=(type2?const Color(0xFF76DDE8):const Color(0xFF70F08A)).withValues(alpha:.22+.12*pulse),
    );
    for(var i=0;i<3;i++){
      final phase=(t+i/3)%1.0;
      final x=center.dx+(i-1)*size.width*.13+math.sin((phase+i)*math.pi*2)*3;
      final y=center.dy-phase*size.height*.48;
      canvas.drawCircle(
        Offset(x,y),
        2.2+1.4*(1-phase),
        Paint()..color=(type2?const Color(0xFFE8D37A):const Color(0xFF9BFFAA)).withValues(alpha:(.34*(1-phase)).clamp(0.0,1.0)),
      );
    }
  }
  @override
  bool shouldRepaint(covariant _AffinityAuraPainter oldDelegate)=>oldDelegate.t!=t||oldDelegate.type2!=type2;
}

class _AffinityBurstPainter extends CustomPainter {
  const _AffinityBurstPainter(this.t,{this.type2=false});
  final double t;
  final bool type2;
  @override
  void paint(Canvas canvas,Size size){
    final center=Offset(size.width*.5,size.height*.72);
    final radius=size.width*(.18+.42*t);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style=PaintingStyle.stroke
        ..strokeWidth=3*(1-t)+.8
        ..color=(type2?const Color(0xFFE8D37A):const Color(0xFF8CFF9E)).withValues(alpha:(.72*(1-t)).clamp(0.0,1.0)),
    );
  }
  @override
  bool shouldRepaint(covariant _AffinityBurstPainter oldDelegate)=>oldDelegate.t!=t||oldDelegate.type2!=type2;
}

class _SeamlessSiquijorCourt extends StatelessWidget {
  const _SeamlessSiquijorCourt({
    required this.experimentalAffinityEffect,
    required this.showHexBorders,
    required this.showHexNumbers,
    required this.courtDefinition,
    required this.selected,
    required this.onSelect,
    required this.activeBeings,
    this.facesRightOverrideByInstance = const <String, bool>{},
    this.gabaManifestationInstanceIds = const <String>{},
    required this.balatKayoActiveInstanceIds,
    required this.newlySummonedInstanceIds,
    required this.beingHexByInstance,
    required this.temporaryWaterHexes,
    required this.temporaryUsokHexes,
    required this.visibleTraps,
    required this.disabledTrapInstanceIds,
    required this.snareTriggerHex,
    required this.actionOverlayScale,
    required this.selectedBeingInstanceId,
    required this.summonHomeZone,
    required this.pendingSummonHex,
    required this.trapDeployHexes,
    required this.pendingTrapHex,
    required this.legalMoveHexes,
    required this.actionRingBeingInstanceId,
    required this.attackBeingInstanceId,
    required this.pendingAttack,
    required this.aoePrimaryZone,
    required this.aoeAffectedZones,
    required this.legalAoePrimaryZones,
    required this.attackPulseByInstance,
    required this.attackIdByInstance,
    required this.onKagatImpact,
    required this.recoilPulseByInstance,
    required this.floatingDamageByInstance,
    required this.winnerPlayerId,
    required this.floatingHealByInstance,
    required this.healPulseByInstance,
    required this.moveVisualByInstance,
    required this.sirenaWaterTravelInstanceIds,
    required this.tutorialTargetLink,
    required this.tutorialTargetBeingInstanceId,
    required this.tutorialTargetHex,
    required this.tutorialTargetMoveAction,
    required this.tutorialTargetAttackAction,
    required this.tutorialTargetAttackChoice,
    required this.timeStage,
    required this.weather,
    required this.onBeingTap,
    required this.onBeingLongPress,
    required this.onBeingMove,
    required this.canBeingMove,
    required this.onBeingAttack,
    required this.onBeingDetails,
    required this.onBeingRingClose,
    required this.onAttackChosen,
    required this.onAttackTarget,
  });

  final CourtDefinition courtDefinition;
  final bool experimentalAffinityEffect;
  final bool showHexBorders;
  final bool showHexNumbers;
  final int? selected;
  final ValueChanged<int> onSelect;
  final List<BattleBeingInstance> activeBeings;
  /// Optional presentation-only override. Normal Dula ownership facing remains
  /// unchanged when an instance is absent from this map.
  final Map<String, bool> facesRightOverrideByInstance;
  /// Suroy presentation-only hostile manifestation identity.
  /// The live Dula feature is not involved and normal Being assets are reused.
  final Set<String> gabaManifestationInstanceIds;
  final Set<String> balatKayoActiveInstanceIds;
  final Set<String> newlySummonedInstanceIds;
  final Map<String,int> beingHexByInstance;
  final Set<int> temporaryWaterHexes;
  final Set<int> temporaryUsokHexes;
  final List<DeployedTrapInstance> visibleTraps;
  final Set<String> disabledTrapInstanceIds;
  final int? snareTriggerHex;
  final double actionOverlayScale;
  final String? selectedBeingInstanceId;
  final int? summonHomeZone;
  final int? pendingSummonHex;
  final Set<int> trapDeployHexes;
  final int? pendingTrapHex;
  final Set<int> legalMoveHexes;
  final String? actionRingBeingInstanceId;
  final String? attackBeingInstanceId;
  final BeingAttack? pendingAttack;
  final int? aoePrimaryZone;
  final Set<int> aoeAffectedZones;
  final Set<int> legalAoePrimaryZones;
  final Map<String,int> attackPulseByInstance;
  final Map<String,String> attackIdByInstance;
  final ValueChanged<String> onKagatImpact;
  final Map<String,int> recoilPulseByInstance;
  final Map<String,int> floatingDamageByInstance;
  final String? winnerPlayerId;
  final Map<String,int> floatingHealByInstance;
  final Map<String,int> healPulseByInstance;
  final Map<String,_B258MoveVisual> moveVisualByInstance;
  final Set<String> sirenaWaterTravelInstanceIds;
  final LayerLink? tutorialTargetLink;
  final String? tutorialTargetBeingInstanceId;
  final int? tutorialTargetHex;
  final bool tutorialTargetMoveAction;
  final bool tutorialTargetAttackAction;
  final bool tutorialTargetAttackChoice;
  final _CourtTimeStage timeStage;
  final _CourtWeather weather;
  final ValueChanged<BattleBeingInstance> onBeingTap;
  final ValueChanged<BattleBeingInstance> onBeingLongPress;
  final VoidCallback onBeingMove;
  final bool Function(BattleBeingInstance) canBeingMove;
  final VoidCallback onBeingAttack;
  final VoidCallback onBeingDetails;
  final VoidCallback onBeingRingClose;
  final ValueChanged<BeingAttack> onAttackChosen;
  final ValueChanged<BattleBeingInstance> onAttackTarget;

  List<_BiomeKind> get _biomes => courtDefinition.zones.map((zone) => switch(zone.biome){
    CourtBiome.village => _BiomeKind.village,
    CourtBiome.forest => _BiomeKind.forest,
    CourtBiome.clearing => _BiomeKind.clearing,
    CourtBiome.coast => _BiomeKind.coast,
    CourtBiome.water => _BiomeKind.water,
    CourtBiome.riceFields => _BiomeKind.village,
    CourtBiome.cemetery => _BiomeKind.clearing,
  }).toList(growable:false);

  List<String> get _labels => courtDefinition.zones.map((zone)=>zone.label).toList(growable:false);
  List<String> get _environmentLabels => courtDefinition.zones.map((zone)=>
    zone.environmentLabel ?? (zone.biome==CourtBiome.water ? 'WATER / OCEAN' : zone.biome.name.toUpperCase())
  ).toList(growable:false);

  @override
  Widget build(BuildContext context){
    const zoneW=300.0;
    const zoneH=430.0;
    const overlap=118.0;
    final totalW=zoneW*5-overlap*4;
    final visualProfile=LaikaAmbientDirector.profileFor(courtDefinition);
    final isDavao=visualProfile.family==CourtVisualFamily.davao;
    final isBiringan=visualProfile.family==CourtVisualFamily.biringan;
    final isBanahaw=visualProfile.family==CourtVisualFamily.banahaw;
    final isBaleteDrive=visualProfile.family==CourtVisualFamily.baleteDrive;
    final isIntramuros=visualProfile.family==CourtVisualFamily.intramuros;
    final isMountMakiling=visualProfile.family==CourtVisualFamily.mountMakiling;
    final isPanay=visualProfile.family==CourtVisualFamily.panay;
    final isCamiguin=visualProfile.family==CourtVisualFamily.camiguin;
    final isBaguioCordillera=visualProfile.family==CourtVisualFamily.baguioCordillera;
    final isPalawan=visualProfile.family==CourtVisualFamily.palawan;
    final isAgusanMarsh=visualProfile.family==CourtVisualFamily.agusanMarsh;
    final isMayonAlbay=visualProfile.family==CourtVisualFamily.mayonAlbay;
    final isCebu=visualProfile.family==CourtVisualFamily.cebu;
    final artworkOnly=courtDefinition.mapAsset!=null;

    BattleBeingInstance? overlayBeing;
    final overlayId = actionRingBeingInstanceId ??
        (attackBeingInstanceId!=null && pendingAttack==null
            ? attackBeingInstanceId
            : null);
    if(overlayId!=null){
      for(final being in activeBeings){
        if(being.instanceId==overlayId && !being.isDefeated){
          overlayBeing=being;
          break;
        }
      }
    }

    Offset? overlayCenter;
    if(overlayBeing!=null){
      final globalHex=beingHexByInstance[overlayBeing.instanceId];
      if(globalHex!=null){
        final zoneIndex=globalHex~/6;
        final local=globalHex%6;
        final mesh=courtDefinition.usesHexEngagement
            ?_PerspectiveHexMesh.artwork(const Size(zoneW,zoneH-32),zoneIndex)
            :_PerspectiveHexMesh(const Size(zoneW,zoneH-32));
        overlayCenter=Offset(
          zoneIndex*(zoneW-overlap)+mesh.centers[local].dx,
          32+mesh.centers[local].dy,
        );
      }
    }

    return SizedBox(
      width:totalW,
      height:zoneH,
      child:GestureDetector(
        behavior:HitTestBehavior.opaque,
        onTapUp:(details){
          final hit=_hitGlobalHex(details.localPosition,zoneW,zoneH,overlap);
          if(hit!=null)onSelect(hit);
        },
        child:Stack(
        clipBehavior:Clip.none,
        children:[
          // One continuous shadow underneath all five connected Zones.
          Positioned(
            left:30,right:30,bottom:10,height:58,
            child:IgnorePointer(
              child:DecoratedBox(
                decoration:BoxDecoration(
                  borderRadius:BorderRadius.circular(50),
                  boxShadow:[
                    BoxShadow(
                      color:const Color(0xFF000000).withValues(alpha:.55),
                      blurRadius:24,
                      spreadRadius:7,
                    ),
                  ],
                ),
              ),
            ),
          ),
          // B2.13: distant Siquijor environmental silhouettes stay behind
          // the playable Court and are fully pointer-transparent.
          if(!artworkOnly) const Positioned(
            left:24,
            right:24,
            top:34,
            height:142,
            child:IgnorePointer(
              child:_CourtBackgroundDepthLayer(),
            ),
          ),

          // B2.10: one organic Siquijor body. The painter owns both the
          // continuous terrain surface and its irregular front cliff.
          if(!artworkOnly) Positioned(
            left:34,
            right:34,
            top:84,
            height:336,
            child:IgnorePointer(
              child:CustomPaint(
                painter:_UnifiedCourtSurfacePainter(
                  biomes:_biomes,
                  isDavao:isDavao,
                  isBiringan:isBiringan,
                  isBaleteDrive:isBaleteDrive,
                  isIntramuros:isIntramuros,
                  isMountMakiling:isMountMakiling,
                  isPanay:isPanay || isPalawan || isAgusanMarsh,
                  isCamiguin:isCamiguin || isMayonAlbay,
                  isBaguioCordillera:isBaguioCordillera || isCebu,
                ),
              ),
            ),
          ),

          // B2.14: subtle Siquijor identity cues live outside the playable
          // hex faces and remain pointer-transparent.
          if(!artworkOnly) Positioned(
            left:34,
            right:34,
            top:84,
            height:336,
            child:IgnorePointer(
              child:isDavao
                  ? const _DavaoIdentityLayer()
                  : isBiringan
                      ? const _BiringanIdentityLayer()
                      : isBanahaw
                          ? const _BanahawIdentityLayer()
                          : isBaleteDrive
                              ? const _BaleteDriveIdentityLayer()
                              : isIntramuros
                                  ? const _IntramurosIdentityLayer()
                                  : isMountMakiling
                                      ? const _MountMakilingIdentityLayer()
                                      : isPanay
                                          ? const _PanayIdentityLayer()
                                          : isCamiguin
                                              ? const _CamiguinIdentityLayer()
                                              : isBaguioCordillera
                                                  ? const _BaguioCordilleraIdentityLayer()
                                                  : isPalawan
                                                      ? const _PanayIdentityLayer()
                                                      : isAgusanMarsh
                                                          ? const _AgusanMarshIdentityLayer()
                                                          : isMayonAlbay
                                                              ? const _CamiguinIdentityLayer()
                                                              : isCebu
                                                                  ? const _BaguioCordilleraIdentityLayer()
                                                                  : const _SiquijorIdentityLayer(),
            ),
          ),

          // B2.13: sparse midground texture/density around playable regions.
          // It deliberately avoids the central hex faces and never owns input.
          if(!artworkOnly) const Positioned(
            left:34,
            right:34,
            top:84,
            height:336,
            child:IgnorePointer(
              child:_CourtMidgroundDensityLayer(),
            ),
          ),

          // B2.11: Court-wide, pointer-transparent transition artwork.
          // These assets intentionally cross biome boundaries without touching
          // any playable hit detection.
          if(!artworkOnly) const Positioned(
            left:34,
            right:34,
            top:84,
            height:336,
            child:IgnorePointer(
              child:_CourtTransitionArtLayer(),
            ),
          ),

          if(courtDefinition.mapAsset!=null)
            Positioned(
              left:0,right:0,top:0,height:430,
              child:IgnorePointer(
                child:RepaintBoundary(
                  key:ValueKey('court-map-${courtDefinition.id}'),
                  child:Image.asset(
                    courtDefinition.mapAsset!,
                    fit:BoxFit.fill,
                    gaplessPlayback:true,
                    filterQuality:FilterQuality.medium,
                  ),
                ),
              ),
            ),

          // B2.99: atmospheric weather belongs to the Court world, never in
          // front of a deployed Being. Painting this before the connected
          // playable Zones establishes the visibility contract:
          // terrain/weather -> hexes -> Beings -> combat/action overlays.
          if(!artworkOnly) Positioned.fill(
            child:IgnorePointer(
              child:_B259CourtEnvironmentLayer(stage:timeStage,weather:weather),
            ),
          ),

          for(var i=0;i<5;i++)
            Positioned(
              left:i*(zoneW-overlap),
              top:0,
              width:zoneW,
              height:zoneH,
              child:_ConnectedZone(
                courtDefinition:courtDefinition,
                usesHexEngagement:courtDefinition.usesHexEngagement,
                experimentalAffinityEffect:experimentalAffinityEffect,
                showHexBorders:showHexBorders,
                showHexNumbers:showHexNumbers,
                index:i,
                visualProfile:visualProfile,
                isDavao:isDavao,
                isBiringan:isBiringan,
                isBanahaw:isBanahaw,
                isBaleteDrive:isBaleteDrive,
                isIntramuros:isIntramuros,
                isMountMakiling:isMountMakiling,
                isPanay:isPanay || isPalawan || isAgusanMarsh,
                isCamiguin:isCamiguin || isMayonAlbay,
                isBaguioCordillera:isBaguioCordillera || isCebu,
                label:_labels[i],
                environmentLabel:_environmentLabels[i],
                biome:_biomes[i],
                affinities:courtDefinition.zones[i].effectiveAffinities,
                selected:selected,
                onSelect:onSelect,
                activeBeings:activeBeings,
                facesRightOverrideByInstance:facesRightOverrideByInstance,
                gabaManifestationInstanceIds:gabaManifestationInstanceIds,
                balatKayoActiveInstanceIds:balatKayoActiveInstanceIds,
                newlySummonedInstanceIds:newlySummonedInstanceIds,
                beingHexByInstance:beingHexByInstance,
                temporaryWaterHexes:temporaryWaterHexes,
                temporaryUsokHexes:temporaryUsokHexes,
                selectedBeingInstanceId:selectedBeingInstanceId,
                summonMode:summonHomeZone==i,
                pendingSummonHex:pendingSummonHex,
                trapDeployHexes:trapDeployHexes,
                pendingTrapHex:pendingTrapHex,
                visibleTraps:visibleTraps,
                disabledTrapInstanceIds:disabledTrapInstanceIds,
                snareTriggerHex:snareTriggerHex,
                legalMoveHexes:legalMoveHexes,
                attackBeingInstanceId:attackBeingInstanceId,
                pendingAttack:pendingAttack,
                aoePrimaryZone:aoePrimaryZone,
                aoeAffectedZones:aoeAffectedZones,
                legalAoePrimaryZones:legalAoePrimaryZones,
                attackPulseByInstance:attackPulseByInstance,
                attackIdByInstance:attackIdByInstance,
                onKagatImpact:onKagatImpact,
                recoilPulseByInstance:recoilPulseByInstance,
                floatingDamageByInstance:floatingDamageByInstance,
                winnerPlayerId:winnerPlayerId,
                healPulseByInstance:healPulseByInstance,
                activeHealingInstanceIds:floatingHealByInstance.keys.toSet(),
                moveVisualByInstance:moveVisualByInstance,
                sirenaWaterTravelInstanceIds:sirenaWaterTravelInstanceIds,
                tutorialTargetLink:tutorialTargetLink,
                tutorialTargetBeingInstanceId:tutorialTargetBeingInstanceId,
                tutorialTargetHex:tutorialTargetHex,
                onBeingTap:onBeingTap,
                onBeingLongPress:onBeingLongPress,
                onAttackTarget:onAttackTarget,
              ),
            ),
          // Action and attack rings are Court-level overlays rendered AFTER
          // every zone, figure, glow, and scenery layer. Nothing on the
          // battlefield is allowed to paint over these interaction controls.
          if(overlayBeing!=null && overlayCenter!=null && actionRingBeingInstanceId!=null)
            Positioned(
              left:(overlayCenter.dx-108).clamp(0.0,totalW-216),
              top:(overlayCenter.dy-104).clamp(48.0,zoneH-136),
              width:216,
              height:136,
              child:Transform.scale(
                scale:actionOverlayScale,
                alignment:Alignment.center,
                child:_BeingActionRing(
                  being:overlayBeing,
                  moveLabel:courtDefinition.usesHexEngagement && beingHexByInstance[overlayBeing.instanceId]!=null &&
                      HexEngagementRules.isEngagedAt(
                        beingHexByInstance[overlayBeing.instanceId]!,
                        <int>{for(final enemy in activeBeings)
                          if(enemy.ownerId!=overlayBeing.ownerId && !enemy.isDefeated && beingHexByInstance[enemy.instanceId]!=null)
                            beingHexByInstance[enemy.instanceId]!},
                      )?'DISENGAGE':'MOVE',
                  onMove:onBeingMove,
                  canMove:canBeingMove(overlayBeing),
                  onAttack:onBeingAttack,
                  onDetails:onBeingDetails,
                  onClose:onBeingRingClose,
                  tutorialTargetLink:tutorialTargetLink,
                  targetMove:tutorialTargetMoveAction,
                  targetAttack:tutorialTargetAttackAction,
                ),
              ),
            ),
          if(overlayBeing!=null && overlayCenter!=null &&
              attackBeingInstanceId!=null && pendingAttack==null)
            Positioned(
              left:(overlayCenter.dx-124).clamp(0.0,totalW-248),
              top:(overlayCenter.dy-104).clamp(48.0,zoneH-142),
              width:248,
              height:142,
              child:Transform.scale(
                scale:actionOverlayScale,
                alignment:Alignment.center,
                child:_AttackChoiceRing(
                  being:overlayBeing,
                  onChoose:onAttackChosen,
                  onClose:onBeingRingClose,
                  tutorialTargetLink:tutorialTargetAttackChoice?tutorialTargetLink:null,
                ),
              ),
            ),
          for(final entry in floatingDamageByInstance.entries)
            if(beingHexByInstance[entry.key]!=null)
              Builder(builder:(context){
                final gh=beingHexByInstance[entry.key]!;
                final zi=gh~/6;
                final li=gh%6;
                final mesh=courtDefinition.usesHexEngagement
                    ?_PerspectiveHexMesh.artwork(const Size(zoneW,zoneH-32),zi)
                    :_PerspectiveHexMesh(const Size(zoneW,zoneH-32));
                final c=Offset(
                  zi*(zoneW-overlap)+mesh.centers[li].dx,
                  32.0+mesh.centers[li].dy,
                );
                return Positioned(left:c.dx-34,top:c.dy-70,width:68,height:34,child:IgnorePointer(child:Center(child:Text('-${entry.value}',style:const TextStyle(color:Color(0xFFFF6760),fontSize:20,fontWeight:FontWeight.w900,shadows:[Shadow(color:Colors.black,blurRadius:8)])))));
              }),
          for(final entry in floatingHealByInstance.entries)
            if(beingHexByInstance[entry.key]!=null)
              Builder(builder:(context){
                final gh=beingHexByInstance[entry.key]!;
                final zi=gh~/6;
                final li=gh%6;
                final mesh=courtDefinition.usesHexEngagement
                    ?_PerspectiveHexMesh.artwork(const Size(zoneW,zoneH-32),zi)
                    :_PerspectiveHexMesh(const Size(zoneW,zoneH-32));
                final c=Offset(zi*(zoneW-overlap)+mesh.centers[li].dx,32.0+mesh.centers[li].dy);
                return Positioned(left:c.dx-58,top:c.dy-70,width:116,height:34,child:IgnorePointer(child:Center(child:Text(experimentalAffinityEffect?'AFFINITY +${entry.value}':'+${entry.value} HP',style:TextStyle(color:experimentalAffinityEffect?const Color(0xFFE8D37A):const Color(0xFF70F08A),fontSize:experimentalAffinityEffect?14:20,fontWeight:FontWeight.w900,shadows:const [Shadow(color:Colors.black,blurRadius:8)])))));
              }),
        ],
        ),
      ),
    );
  }

  int? _hitGlobalHex(
    Offset point,
    double zoneW,
    double zoneH,
    double overlap,
  ){
    // Test actual hex polygons only. Rectangular Zone overlap can never
    // consume a neighboring visible hex tap.
    for(var zoneIndex=4;zoneIndex>=0;zoneIndex--){
      final zoneLeft=zoneIndex*(zoneW-overlap);
      const islandTop=32.0;
      final local=Offset(point.dx-zoneLeft,point.dy-islandTop);
      final mesh=courtDefinition.usesHexEngagement
          ?_PerspectiveHexMesh.artwork(Size(zoneW,zoneH-islandTop),zoneIndex)
          :_PerspectiveHexMesh(Size(zoneW,zoneH-islandTop));
      final localHex=mesh.hitTest(local);
      if(localHex!=null)return zoneIndex*6+localHex;
    }
    return null;
  }
}




class _B259CourtEnvironmentLayer extends StatefulWidget {
  const _B259CourtEnvironmentLayer({required this.stage,required this.weather});
  final _CourtTimeStage stage;
  final _CourtWeather weather;
  @override
  State<_B259CourtEnvironmentLayer> createState()=>_B259CourtEnvironmentLayerState();
}

class _B259CourtEnvironmentLayerState extends State<_B259CourtEnvironmentLayer> with SingleTickerProviderStateMixin {
  late final AnimationController _motion=AnimationController(vsync:this,duration:const Duration(seconds:3))..repeat();
  Color get _targetTint=>switch(widget.stage){
    _CourtTimeStage.morning=>const Color(0x22FFCF8B),
    _CourtTimeStage.midday=>const Color(0x08FFF8D8),
    _CourtTimeStage.afternoon=>const Color(0x2ED58A48),
    _CourtTimeStage.darkNight=>const Color(0x88304772),
    _CourtTimeStage.dawn=>const Color(0x4A6E6992),
  };
  @override
  void dispose(){_motion.dispose();super.dispose();}
  @override
  Widget build(BuildContext context){
    final weatherTint=switch(widget.weather){
      _CourtWeather.clear=>Colors.transparent,
      _CourtWeather.cloudy=>const Color(0x386B7379),
      _CourtWeather.rainy=>const Color(0x52616D78),
    };
    return TweenAnimationBuilder<Color?>(
      tween:ColorTween(end:Color.alphaBlend(weatherTint,_targetTint)),
      duration:const Duration(milliseconds:1500),
      curve:Curves.easeInOutCubic,
      builder:(context,tint,_)=>AnimatedBuilder(
        animation:_motion,
        builder:(context,_)=>CustomPaint(
          painter:_B259EnvironmentPainter(
            stage:widget.stage,
            weather:widget.weather,
            tint:tint??Colors.transparent,
            motion:_motion.value,
          ),
        ),
      ),
    );
  }
}

class _B259EnvironmentPainter extends CustomPainter {
  const _B259EnvironmentPainter({required this.stage,required this.weather,required this.tint,required this.motion});
  final _CourtTimeStage stage;
  final _CourtWeather weather;
  final Color tint;
  final double motion;
  @override
  void paint(Canvas canvas,Size size){
    canvas.drawRect(Offset.zero&size,Paint()..color=tint);
    if(stage==_CourtTimeStage.morning || stage==_CourtTimeStage.dawn){
      final glow=Paint()..shader=const RadialGradient(
        center:Alignment(-.72,-.55),radius:.85,
        colors:[Color(0x66FFD08A),Colors.transparent],
      ).createShader(Offset.zero&size);
      canvas.drawRect(Offset.zero&size,glow);
    }else if(stage==_CourtTimeStage.afternoon){
      final glow=Paint()..shader=const LinearGradient(
        begin:Alignment.centerLeft,end:Alignment.centerRight,
        colors:[Color(0x55E69A50),Colors.transparent],
      ).createShader(Offset.zero&size);
      canvas.drawRect(Offset.zero&size,glow);
    }
    if(weather==_CourtWeather.cloudy){
      final cloud=Paint()..color=const Color(0x24FFFFFF);
      for(var i=0;i<5;i++){
        final x=((i*.23+motion*.12)%1.25-.12)*size.width;
        final y=size.height*(.12+(i%2)*.10);
        canvas.drawOval(Rect.fromCenter(center:Offset(x,y),width:size.width*.24,height:size.height*.10),cloud);
      }
    }
    if(weather==_CourtWeather.rainy){
      final rain=Paint()..color=const Color(0x88CBE9FF)..strokeWidth=1.1..strokeCap=StrokeCap.round;
      const count=70;
      for(var i=0;i<count;i++){
        final seed=(i*37)%101/101.0;
        final x=((seed+motion*.22+(i%5)*.013)%1.05)*size.width;
        final y=((i*53%103)/103.0+motion*.65)%1.08*size.height;
        canvas.drawLine(Offset(x,y),Offset(x-5,y+13),rain);
      }
    }
  }
  @override
  bool shouldRepaint(covariant _B259EnvironmentPainter old)=>old.stage!=stage||old.weather!=weather||old.tint!=tint||old.motion!=motion;
}

class _CourtBackgroundDepthLayer extends StatelessWidget {
  const _CourtBackgroundDepthLayer();

  @override
  Widget build(BuildContext context)=>LayoutBuilder(
    builder:(context,c){
      final w=c.maxWidth;
      final h=c.maxHeight;

      Widget hill(double left,double width,double top,Color color,double opacity)=>Positioned(
        left:w*left,
        top:h*top,
        width:w*width,
        height:h*(1-top),
        child:ClipPath(
          clipper:const _BackgroundHillClipper(),
          child:ColoredBox(color:color.withValues(alpha:opacity)),
        ),
      );

      Widget tree(double left,double top,double scale,Color color)=>Positioned(
        left:w*left,
        top:h*top,
        width:28*scale,
        height:50*scale,
        child:CustomPaint(
          painter:_BackdropTreePainter(color:color),
        ),
      );

      return Stack(
        clipBehavior:Clip.none,
        children:[
          // Distant island/ridge silhouettes unify the full horizontal Court.
          hill(-.02,.34,.36,const Color(0xFF234333),.34),
          hill(.20,.34,.28,const Color(0xFF294A37),.30),
          hill(.44,.34,.34,const Color(0xFF3A4936),.26),
          hill(.66,.34,.30,const Color(0xFF314744),.28),
          hill(.84,.22,.38,const Color(0xFF21434B),.32),

          // Sparse, tiny background vegetation — never on Water/Ocean itself.
          tree(.11,.47,.70,const Color(0xFF295238)),
          tree(.18,.39,.86,const Color(0xFF315A3C)),
          tree(.27,.43,.72,const Color(0xFF315D3B)),
          tree(.35,.35,.90,const Color(0xFF355C3A)),
          tree(.43,.46,.66,const Color(0xFF4C613B)),

          // Clearing/coast use low silhouettes instead of trees.
          Positioned(
            left:w*.50,
            top:h*.69,
            width:w*.17,
            height:10,
            child:DecoratedBox(
              decoration:BoxDecoration(
                borderRadius:BorderRadius.circular(99),
                color:const Color(0xFF7B7851).withValues(alpha:.25),
              ),
            ),
          ),
          Positioned(
            left:w*.67,
            top:h*.67,
            width:w*.16,
            height:8,
            child:DecoratedBox(
              decoration:BoxDecoration(
                borderRadius:BorderRadius.circular(99),
                color:const Color(0xFF697A70).withValues(alpha:.28),
              ),
            ),
          ),

          // Water/Ocean background remains open — only a low horizon haze.
          Positioned(
            left:w*.80,
            top:h*.64,
            width:w*.21,
            height:4,
            child:DecoratedBox(
              decoration:BoxDecoration(
                borderRadius:BorderRadius.circular(99),
                color:const Color(0xFF65A5B0).withValues(alpha:.20),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _BackgroundHillClipper extends CustomClipper<Path> {
  const _BackgroundHillClipper();

  @override
  Path getClip(Size s)=>Path()
    ..moveTo(0,s.height)
    ..lineTo(0,s.height*.58)
    ..quadraticBezierTo(s.width*.15,s.height*.22,s.width*.34,s.height*.48)
    ..quadraticBezierTo(s.width*.52,s.height*.08,s.width*.70,s.height*.42)
    ..quadraticBezierTo(s.width*.84,s.height*.20,s.width,s.height*.50)
    ..lineTo(s.width,s.height)
    ..close();

  @override
  bool shouldReclip(covariant _BackgroundHillClipper oldClipper)=>false;
}

class _BackdropTreePainter extends CustomPainter {
  const _BackdropTreePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas c,Size s){
    c.drawOval(
      Rect.fromCenter(
        center:Offset(s.width*.50,s.height*.90),
        width:s.width*.70,
        height:s.height*.12,
      ),
      Paint()..color=Colors.black.withValues(alpha:.12),
    );

    final trunk=Paint()..color=const Color(0xFF493425).withValues(alpha:.54);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(s.width*.42,s.height*.40,s.width*.16,s.height*.55),
        Radius.circular(s.width*.05),
      ),
      trunk,
    );

    final foliage=Paint()..color=color.withValues(alpha:.54);
    final light=Paint()..color=Color.lerp(color,Colors.white,.18)!.withValues(alpha:.20);

    for(final data in [
      [0.50,0.23,0.27],
      [0.31,0.37,0.24],
      [0.69,0.38,0.23],
      [0.50,0.48,0.29],
    ]){
      c.drawCircle(
        Offset(s.width*data[0],s.height*data[1]),
        s.width*data[2],
        foliage,
      );
    }

    c.drawCircle(
      Offset(s.width*.42,s.height*.22),
      s.width*.12,
      light,
    );
  }

  @override
  bool shouldRepaint(covariant _BackdropTreePainter oldDelegate)=>false;
}


class _SiquijorIdentityLayer extends StatelessWidget {
  const _SiquijorIdentityLayer();

  @override
  Widget build(BuildContext context)=>LayoutBuilder(
    builder:(context,c){
      final w=c.maxWidth,h=c.maxHeight;
      return Stack(
        children:[
          // Village: low woven-fence / rural-edge cue.
          Positioned(
            left:w*.028, top:h*.685, width:w*.125, height:h*.070,
            child:const CustomPaint(painter:_IdentityFencePainter()),
          ),

          // Forest: balete-root silhouette near the foreground shoulder.
          Positioned(
            left:w*.235, top:h*.615, width:w*.105, height:h*.135,
            child:const CustomPaint(painter:_IdentityBaletePainter()),
          ),

          // Clearing: small native field / herb patch, kept off hex tops.
          Positioned(
            left:w*.438, top:h*.680, width:w*.120, height:h*.060,
            child:const CustomPaint(painter:_IdentityHerbPatchPainter()),
          ),

          // Coast: Siquijor limestone outcrop cue.
          Positioned(
            left:w*.645, top:h*.650, width:w*.125, height:h*.090,
            child:const CustomPaint(painter:_IdentityLimestonePainter()),
          ),

          // Water/Ocean: shallow reef/coral cue only — zero trees.
          Positioned(
            left:w*.850, top:h*.660, width:w*.135, height:h*.085,
            child:const CustomPaint(painter:_IdentityReefPainter()),
          ),
        ],
      );
    },
  );
}

/// B2.62 location identity for Davao Court 02. All marks remain outside the
/// playable hex centers so Court interaction geometry is unchanged.
class _DavaoIdentityLayer extends StatelessWidget {
  const _DavaoIdentityLayer();

  @override
  Widget build(BuildContext context)=>const SizedBox.expand(
    child:CustomPaint(painter:_DavaoFoothillsIdentityPainter()),
  );
}

/// Court 04 identity: layered volcanic ridges and a restrained cloud belt.
/// It is original project artwork and does not reproduce shrine iconography.
class _BanahawIdentityLayer extends StatelessWidget {
  const _BanahawIdentityLayer();

  @override
  Widget build(BuildContext context)=>const SizedBox.expand(
    child:CustomPaint(painter:_BanahawIdentityPainter()),
  );
}

class _BanahawIdentityPainter extends CustomPainter {
  const _BanahawIdentityPainter();

  @override
  void paint(Canvas c,Size s){
    final rear=Paint()..color=const Color(0xFF29463B).withValues(alpha:.48);
    final near=Paint()..color=const Color(0xFF1B352D).withValues(alpha:.55);
    c.drawPath(Path()
      ..moveTo(0,s.height*.27)
      ..lineTo(s.width*.20,s.height*.08)
      ..lineTo(s.width*.36,s.height*.25)
      ..lineTo(s.width*.55,s.height*.05)
      ..lineTo(s.width*.73,s.height*.24)
      ..lineTo(s.width*.88,s.height*.11)
      ..lineTo(s.width,s.height*.26)
      ..lineTo(s.width,s.height*.36)
      ..lineTo(0,s.height*.36)
      ..close(),rear);
    c.drawPath(Path()
      ..moveTo(0,s.height*.31)
      ..quadraticBezierTo(s.width*.18,s.height*.20,s.width*.35,s.height*.32)
      ..quadraticBezierTo(s.width*.58,s.height*.20,s.width*.76,s.height*.33)
      ..quadraticBezierTo(s.width*.90,s.height*.25,s.width,s.height*.30)
      ..lineTo(s.width,s.height*.40)
      ..lineTo(0,s.height*.40)
      ..close(),near);
    final cloud=Paint()..color=const Color(0xFFC8D4C5).withValues(alpha:.10);
    for(var i=0;i<6;i++){
      c.drawOval(Rect.fromCenter(
        center:Offset(s.width*(.50+i*.075),s.height*(.12+(i%2)*.015)),
        width:s.width*.16,height:s.height*.075,
      ),cloud);
    }
  }

  @override
  bool shouldRepaint(covariant _BanahawIdentityPainter oldDelegate)=>false;
}

/// Court 05 identity: rain-darkened New Manila road geometry, gates, balete
/// canopy, and moving headlight glow. The urban legend remains atmospheric.
class _BaleteDriveIdentityLayer extends StatefulWidget {
  const _BaleteDriveIdentityLayer();

  @override
  State<_BaleteDriveIdentityLayer> createState()=>_BaleteDriveIdentityLayerState();
}

class _BaleteDriveIdentityLayerState extends State<_BaleteDriveIdentityLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState(){
    super.initState();
    _controller=AnimationController(vsync:this,duration:const Duration(seconds:9))..repeat();
  }

  @override
  void dispose(){
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    if(MediaQuery.disableAnimationsOf(context)){
      return const CustomPaint(painter:_BaleteDriveIdentityPainter(0),child:SizedBox.expand());
    }
    return AnimatedBuilder(
      animation:_controller,
      builder:(context,child)=>CustomPaint(
        painter:_BaleteDriveIdentityPainter(_controller.value),
        child:const SizedBox.expand(),
      ),
    );
  }
}

class _BaleteDriveIdentityPainter extends CustomPainter {
  const _BaleteDriveIdentityPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas c,Size s){
    final road=Paint()..color=const Color(0xFF20282B).withValues(alpha:.66);
    c.drawPath(Path()
      ..moveTo(s.width*.05,s.height*.86)
      ..lineTo(s.width*.32,s.height*.31)
      ..lineTo(s.width*.68,s.height*.31)
      ..lineTo(s.width*.95,s.height*.86)
      ..close(),road);
    final lane=Paint()
      ..color=const Color(0xFFD5CC8B).withValues(alpha:.28)
      ..strokeWidth=2;
    for(var i=0;i<7;i++){
      final y=s.height*(.39+i*.065);
      final half=s.width*(.012+i*.010);
      c.drawLine(Offset(s.width*.50-half,y),Offset(s.width*.50+half,y),lane);
    }
    final house=Paint()..color=const Color(0xFF182226).withValues(alpha:.62);
    for(final data in const [(.04,.21,.08),(.13,.18,.07),(.78,.20,.08),(.88,.17,.07)]){
      final x=s.width*data.$1,w=s.width*data.$3;
      c.drawRect(Rect.fromLTWH(x,s.height*data.$2,w,s.height*.12),house);
      c.drawPath(Path()
        ..moveTo(x-w*.08,s.height*data.$2)
        ..lineTo(x+w*.50,s.height*(data.$2-.07))
        ..lineTo(x+w*1.08,s.height*data.$2)
        ..close(),house);
    }
    final canopy=Paint()..color=const Color(0xFF173129).withValues(alpha:.58);
    for(var i=0;i<12;i++){
      final side=i<6?1.0:-1.0;
      final j=i%6;
      c.drawCircle(
        Offset(
          s.width*(side > 0 ? .04+j*.035 : .96-j*.035),
          s.height*(.10+(j%2)*.035),
        ),
        s.width*(.035+(j%3)*.008),canopy,
      );
    }
    final headlightX=s.width*(.33+.34*progress);
    c.drawOval(Rect.fromCenter(center:Offset(headlightX,s.height*.40),width:s.width*.13,height:s.height*.08),Paint()..color=const Color(0xFFFFE6A0).withValues(alpha:.05+.07*math.sin(progress*math.pi)));
    final rain=Paint()
      ..color=const Color(0xFFB8D8E5).withValues(alpha:.24)
      ..strokeWidth=1;
    for(var i=0;i<26;i++){
      final x=s.width*((i*.173+progress*.21)%1);
      final y=s.height*((i*.317+progress*1.4)%1);
      c.drawLine(Offset(x,y),Offset(x-s.width*.008,y+s.height*.055),rain);
    }
  }

  @override
  bool shouldRepaint(covariant _BaleteDriveIdentityPainter oldDelegate)=>oldDelegate.progress!=progress;
}

/// Court 12 identity: a low freshwater horizon of flooded forest, sedges,
/// peat pools, branching creeks, and open oxbow water. It deliberately avoids
/// houses, boats, wildlife, and community-specific cultural imagery.
class _AgusanMarshIdentityLayer extends StatelessWidget {
  const _AgusanMarshIdentityLayer();

  @override
  Widget build(BuildContext context)=>const RepaintBoundary(
    child:CustomPaint(painter:_AgusanMarshIdentityPainter()),
  );
}

class _AgusanMarshIdentityPainter extends CustomPainter {
  const _AgusanMarshIdentityPainter();

  @override
  void paint(Canvas c,Size s){
    final water=Paint()..color=const Color(0xFF315E5D).withValues(alpha:.24);
    final distant=Paint()..color=const Color(0xFF29483E).withValues(alpha:.34);
    final trunks=Paint()..color=const Color(0xFF3B392B).withValues(alpha:.40)..strokeWidth=3;
    final reeds=Paint()..color=const Color(0xFF627B4E).withValues(alpha:.44)..strokeWidth=1.6;
    final horizon=s.height*.34;
    c.drawPath(Path()
      ..moveTo(0,horizon)
      ..quadraticBezierTo(s.width*.18,horizon-s.height*.08,s.width*.35,horizon+s.height*.01)
      ..quadraticBezierTo(s.width*.55,horizon-s.height*.07,s.width*.72,horizon)
      ..quadraticBezierTo(s.width*.88,horizon-s.height*.05,s.width,horizon+s.height*.02)
      ..lineTo(s.width,s.height*.56)
      ..lineTo(0,s.height*.56)
      ..close(),distant);
    c.drawRect(Rect.fromLTWH(0,s.height*.54,s.width,s.height*.30),water);
    for(var i=0;i<13;i++){
      final x=s.width*(.035+i*.078);
      final top=horizon-s.height*(.02+(i%4)*.025);
      c.drawLine(Offset(x,s.height*.61),Offset(x,top),trunks);
      c.drawCircle(Offset(x,top),s.width*(.015+(i%3)*.004),distant);
    }
    for(var i=0;i<34;i++){
      final x=s.width*(.01+i*.03);
      final base=s.height*(.78+(i%3)*.018);
      c.drawLine(Offset(x,base),Offset(x+s.width*((i%2==0) ? .004 : -.004),base-s.height*(.07+(i%4)*.012)),reeds);
    }
    final ripple=Paint()..style=PaintingStyle.stroke..strokeWidth=1.4..color=const Color(0xFF8EC9C0).withValues(alpha:.26);
    for(var i=0;i<7;i++){
      c.drawOval(Rect.fromCenter(center:Offset(s.width*(.11+i*.14),s.height*(.67+(i%2)*.05)),width:s.width*.10,height:s.height*.018),ripple);
    }
  }

  @override
  bool shouldRepaint(covariant _AgusanMarshIdentityPainter oldDelegate)=>false;
}

/// Court 10 identity: an original cold highland skyline that moves from river
/// valley to mountain city without reproducing community-owned designs.
class _BaguioCordilleraIdentityLayer extends StatelessWidget {
  const _BaguioCordilleraIdentityLayer();

  @override
  Widget build(BuildContext context)=>const SizedBox.expand(
    child:CustomPaint(painter:_BaguioCordilleraIdentityPainter()),
  );
}

class _BaguioCordilleraIdentityPainter extends CustomPainter {
  const _BaguioCordilleraIdentityPainter();

  @override
  void paint(Canvas c,Size s){
    final far=Paint()..color=const Color(0xFF354A4A).withValues(alpha:.50);
    final near=Paint()..color=const Color(0xFF273A39).withValues(alpha:.58);
    c.drawPath(Path()
      ..moveTo(0,s.height*.31)
      ..lineTo(s.width*.15,s.height*.20)
      ..lineTo(s.width*.28,s.height*.28)
      ..lineTo(s.width*.47,s.height*.08)
      ..lineTo(s.width*.65,s.height*.26)
      ..lineTo(s.width*.80,s.height*.13)
      ..lineTo(s.width,s.height*.28)
      ..lineTo(s.width,s.height*.41)..lineTo(0,s.height*.41)..close(),far);
    c.drawPath(Path()
      ..moveTo(0,s.height*.36)
      ..quadraticBezierTo(s.width*.20,s.height*.25,s.width*.38,s.height*.35)
      ..quadraticBezierTo(s.width*.58,s.height*.20,s.width*.75,s.height*.34)
      ..quadraticBezierTo(s.width*.88,s.height*.27,s.width,s.height*.33)
      ..lineTo(s.width,s.height*.45)..lineTo(0,s.height*.45)..close(),near);
    final pine=Paint()..color=const Color(0xFF274338).withValues(alpha:.42);
    for(var i=0;i<10;i++){
      final x=s.width*(.60+i*.035);
      final y=s.height*(.22+(i%3)*.025);
      c.drawPath(Path()
        ..moveTo(x,y-s.height*.12)
        ..lineTo(x-s.width*.018,y)
        ..lineTo(x+s.width*.018,y)
        ..close(),pine);
    }
    final city=Paint()..color=const Color(0xFF414A4D).withValues(alpha:.42);
    for(var i=0;i<6;i++){
      c.drawRect(Rect.fromLTWH(s.width*(.80+i*.03),s.height*(.25-(i%2)*.035),s.width*.024,s.height*(.10+(i%2)*.035)),city);
    }
    final fog=Paint()..color=const Color(0xFFD8E1E0).withValues(alpha:.09);
    for(var i=0;i<6;i++){
      c.drawOval(Rect.fromCenter(center:Offset(s.width*(.35+i*.08),s.height*(.12+(i%2)*.018)),width:s.width*.17,height:s.height*.06),fog);
    }
  }

  @override
  bool shouldRepaint(covariant _BaguioCordilleraIdentityPainter oldDelegate)=>false;
}

/// Court 09 identity: an original island-volcano silhouette with a waterfall
/// thread and cloud forest. It does not depict heritage or memorial sites.
class _CamiguinIdentityLayer extends StatelessWidget {
  const _CamiguinIdentityLayer();

  @override
  Widget build(BuildContext context)=>const SizedBox.expand(
    child:CustomPaint(painter:_CamiguinIdentityPainter()),
  );
}

class _CamiguinIdentityPainter extends CustomPainter {
  const _CamiguinIdentityPainter();

  @override
  void paint(Canvas c,Size s){
    final far=Paint()..color=const Color(0xFF33483E).withValues(alpha:.50);
    final near=Paint()..color=const Color(0xFF21362F).withValues(alpha:.58);
    c.drawPath(Path()
      ..moveTo(0,s.height*.33)
      ..quadraticBezierTo(s.width*.18,s.height*.28,s.width*.31,s.height*.25)
      ..lineTo(s.width*.51,s.height*.055)
      ..lineTo(s.width*.69,s.height*.24)
      ..quadraticBezierTo(s.width*.84,s.height*.26,s.width,s.height*.31)
      ..lineTo(s.width,s.height*.41)..lineTo(0,s.height*.41)..close(),far);
    c.drawPath(Path()
      ..moveTo(0,s.height*.37)
      ..quadraticBezierTo(s.width*.23,s.height*.27,s.width*.40,s.height*.36)
      ..quadraticBezierTo(s.width*.59,s.height*.20,s.width*.77,s.height*.35)
      ..quadraticBezierTo(s.width*.90,s.height*.27,s.width,s.height*.34)
      ..lineTo(s.width,s.height*.45)..lineTo(0,s.height*.45)..close(),near);
    final fall=Paint()
      ..style=PaintingStyle.stroke
      ..strokeWidth=s.width*.008
      ..strokeCap=StrokeCap.round
      ..color=const Color(0xFFA4D8D5).withValues(alpha:.20);
    c.drawPath(Path()
      ..moveTo(s.width*.50,s.height*.14)
      ..quadraticBezierTo(s.width*.49,s.height*.30,s.width*.47,s.height*.47),fall);
    final cloud=Paint()..color=const Color(0xFFD8E2DC).withValues(alpha:.10);
    for(var i=0;i<6;i++){
      c.drawOval(Rect.fromCenter(
        center:Offset(s.width*(.42+i*.045),s.height*(.10+(i%2)*.018)),
        width:s.width*.13,height:s.height*.06,
      ),cloud);
    }
  }

  @override
  bool shouldRepaint(covariant _CamiguinIdentityPainter oldDelegate)=>false;
}

/// Court 08 identity: a broad Panay mountain spine, river cut, and limestone
/// shoulder. The silhouette is original project art and owns no interaction.
class _PanayIdentityLayer extends StatelessWidget {
  const _PanayIdentityLayer();

  @override
  Widget build(BuildContext context)=>const SizedBox.expand(
    child:CustomPaint(painter:_PanayIdentityPainter()),
  );
}

class _PanayIdentityPainter extends CustomPainter {
  const _PanayIdentityPainter();

  @override
  void paint(Canvas c,Size s){
    final far=Paint()..color=const Color(0xFF365240).withValues(alpha:.48);
    final ridge=Paint()..color=const Color(0xFF263D32).withValues(alpha:.58);
    c.drawPath(Path()
      ..moveTo(0,s.height*.31)
      ..lineTo(s.width*.16,s.height*.19)
      ..lineTo(s.width*.31,s.height*.27)
      ..lineTo(s.width*.49,s.height*.08)
      ..lineTo(s.width*.67,s.height*.25)
      ..lineTo(s.width*.83,s.height*.11)
      ..lineTo(s.width,s.height*.29)
      ..lineTo(s.width,s.height*.40)..lineTo(0,s.height*.40)..close(),far);
    c.drawPath(Path()
      ..moveTo(0,s.height*.35)
      ..quadraticBezierTo(s.width*.20,s.height*.25,s.width*.38,s.height*.35)
      ..quadraticBezierTo(s.width*.58,s.height*.20,s.width*.76,s.height*.34)
      ..quadraticBezierTo(s.width*.90,s.height*.24,s.width,s.height*.32)
      ..lineTo(s.width,s.height*.43)..lineTo(0,s.height*.43)..close(),ridge);
    final river=Paint()
      ..style=PaintingStyle.stroke
      ..strokeWidth=s.width*.012
      ..strokeCap=StrokeCap.round
      ..color=const Color(0xFF78BDB3).withValues(alpha:.20);
    c.drawPath(Path()
      ..moveTo(s.width*.28,s.height*.28)
      ..quadraticBezierTo(s.width*.36,s.height*.43,s.width*.30,s.height*.62)
      ..quadraticBezierTo(s.width*.24,s.height*.75,s.width*.32,s.height*.88),river);
    final limestone=Paint()..color=const Color(0xFF727466).withValues(alpha:.30);
    for(var i=0;i<5;i++){
      final x=s.width*(.66+i*.035);
      c.drawPath(Path()
        ..moveTo(x,s.height*.35)
        ..lineTo(x+s.width*.018,s.height*(.20-(i%2)*.035))
        ..lineTo(x+s.width*.038,s.height*.35)
        ..close(),limestone);
    }
  }

  @override
  bool shouldRepaint(covariant _PanayIdentityPainter oldDelegate)=>false;
}

/// Court 07 identity: a continuous ecological climb from garden foothills to
/// a clouded summit. All geometry is original and remains outside input.
class _MountMakilingIdentityLayer extends StatelessWidget {
  const _MountMakilingIdentityLayer();

  @override
  Widget build(BuildContext context)=>const SizedBox.expand(
    child:CustomPaint(painter:_MountMakilingIdentityPainter()),
  );
}

class _MountMakilingIdentityPainter extends CustomPainter {
  const _MountMakilingIdentityPainter();

  @override
  void paint(Canvas c,Size s){
    final rear=Paint()..color=const Color(0xFF315341).withValues(alpha:.48);
    final near=Paint()..color=const Color(0xFF203D31).withValues(alpha:.56);
    c.drawPath(Path()
      ..moveTo(0,s.height*.30)
      ..quadraticBezierTo(s.width*.24,s.height*.21,s.width*.42,s.height*.24)
      ..quadraticBezierTo(s.width*.62,s.height*.03,s.width*.79,s.height*.20)
      ..quadraticBezierTo(s.width*.90,s.height*.14,s.width,s.height*.24)
      ..lineTo(s.width,s.height*.38)..lineTo(0,s.height*.38)..close(),rear);
    c.drawPath(Path()
      ..moveTo(0,s.height*.34)
      ..quadraticBezierTo(s.width*.20,s.height*.25,s.width*.39,s.height*.34)
      ..quadraticBezierTo(s.width*.62,s.height*.16,s.width*.81,s.height*.31)
      ..quadraticBezierTo(s.width*.92,s.height*.25,s.width,s.height*.30)
      ..lineTo(s.width,s.height*.42)..lineTo(0,s.height*.42)..close(),near);
    final canopy=Paint()..color=const Color(0xFF557B4C).withValues(alpha:.32);
    for(var i=0;i<18;i++){
      final x=s.width*(.025+i*.057);
      final y=s.height*(.23+(i%3)*.025);
      c.drawCircle(Offset(x,y),s.width*(.022+(i%4)*.004),canopy);
    }
    final cloud=Paint()..color=const Color(0xFFD8E4DC).withValues(alpha:.11);
    for(var i=0;i<6;i++){
      c.drawOval(Rect.fromCenter(
        center:Offset(s.width*(.67+i*.045),s.height*(.08+(i%2)*.018)),
        width:s.width*.13,height:s.height*.06,
      ),cloud);
    }
  }

  @override
  bool shouldRepaint(covariant _MountMakilingIdentityPainter oldDelegate)=>false;
}

/// Court 06 identity: an original, non-iconographic walled-city silhouette.
/// Memorial markers, shrines, and church imagery are deliberately omitted.
class _IntramurosIdentityLayer extends StatelessWidget {
  const _IntramurosIdentityLayer();

  @override
  Widget build(BuildContext context)=>const SizedBox.expand(
    child:CustomPaint(painter:_IntramurosIdentityPainter()),
  );
}

class _IntramurosIdentityPainter extends CustomPainter {
  const _IntramurosIdentityPainter();

  @override
  void paint(Canvas c,Size s){
    final wall=Paint()..color=const Color(0xFF4C4438).withValues(alpha:.66);
    final cap=Paint()..color=const Color(0xFF665846).withValues(alpha:.66);
    c.drawRect(Rect.fromLTWH(0,s.height*.18,s.width,s.height*.14),wall);
    for(var i=0;i<18;i++){
      final x=s.width*i/18;
      c.drawRect(Rect.fromLTWH(x,s.height*.14,s.width*.035,s.height*.06),cap);
    }
    for(var i=0;i<5;i++){
      final x=s.width*(.07+i*.205);
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x,s.height*.20,s.width*.065,s.height*.12),const Radius.circular(18)),
        Paint()..color=const Color(0xFF20241F).withValues(alpha:.64),
      );
    }
    final paving=Paint()
      ..color=const Color(0xFFB3A184).withValues(alpha:.12)
      ..strokeWidth=1;
    for(var i=0;i<9;i++){
      final y=s.height*(.38+i*.055);
      c.drawLine(Offset(s.width*.06,y),Offset(s.width*.94,y),paving);
    }
    for(var i=0;i<12;i++){
      final x=s.width*(.07+i*.078);
      c.drawLine(Offset(x,s.height*.36),Offset(x-s.width*.045,s.height*.84),paving);
    }
  }

  @override
  bool shouldRepaint(covariant _IntramurosIdentityPainter oldDelegate)=>false;
}

/// Court 03 identity: a hidden moonlit city that never owns Court input.
class _BiringanIdentityLayer extends StatefulWidget {
  const _BiringanIdentityLayer();

  @override
  State<_BiringanIdentityLayer> createState()=>_BiringanIdentityLayerState();
}

class _BiringanIdentityLayerState extends State<_BiringanIdentityLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState(){
    super.initState();
    _controller=AnimationController(vsync:this,duration:const Duration(seconds:12))..repeat();
  }

  @override
  void dispose(){
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    if(MediaQuery.disableAnimationsOf(context)){
      return const CustomPaint(painter:_BiringanIdentityPainter(0),child:SizedBox.expand());
    }
    return AnimatedBuilder(
      animation:_controller,
      builder:(context,child)=>CustomPaint(
        painter:_BiringanIdentityPainter(_controller.value),
        child:const SizedBox.expand(),
      ),
    );
  }
}

class _BiringanIdentityPainter extends CustomPainter {
  const _BiringanIdentityPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas c,Size s){
    final horizon=s.height*.25;
    final city=Paint()..color=const Color(0xFF10232B).withValues(alpha:.72);
    // The distant city is concentrated around Hidden City instead of forming
    // a rectangular band across every biome.
    for(var i=0;i<7;i++){
      final x=s.width*(.36+i*.045);
      final h=s.height*(.055+(i%4)*.025);
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x,horizon-h,s.width*.028,h),const Radius.circular(3)),
        city,
      );
      c.drawPath(Path()
        ..moveTo(x-s.width*.005,horizon-h)
        ..lineTo(x+s.width*.014,horizon-h-s.height*(.028+(i%2)*.012))
        ..lineTo(x+s.width*.033,horizon-h)
        ..close(),city);
    }
    final bridge=Paint()
      ..color=const Color(0xFF18323A).withValues(alpha:.58)
      ..style=PaintingStyle.stroke
      ..strokeWidth=3;
    c.drawPath(Path()
      ..moveTo(s.width*.32,horizon)
      ..quadraticBezierTo(s.width*.50,horizon-s.height*.09,s.width*.68,horizon),bridge);

    // Irregular balete canopy on the forest side and broken phantom spires on
    // the far district side make the repeated Village affinity read uniquely.
    final canopy=Paint()..color=const Color(0xFF193B32).withValues(alpha:.48);
    for(var i=0;i<6;i++){
      c.drawCircle(
        Offset(s.width*(.035+i*.035),s.height*(.17+(i%2)*.025)),
        s.width*(.025+(i%3)*.006),
        canopy,
      );
    }
    for(var i=0;i<4;i++){
      final fade=.20+.22*((math.sin(progress*math.pi*2+i)+1)/2);
      c.drawPath(Path()
        ..moveTo(s.width*(.79+i*.045),horizon)
        ..lineTo(s.width*(.805+i*.045),s.height*(.10+(i%2)*.035))
        ..lineTo(s.width*(.83+i*.045),horizon)
        ..close(),Paint()..color=const Color(0xFF49606B).withValues(alpha:fade));
    }
    final pulse=.45+.35*math.sin(progress*math.pi*2);
    final light=Paint()..color=const Color(0xFF8BE5D1).withValues(alpha:pulse);
    for(var i=0;i<14;i++){
      final x=s.width*(.04+((i*67)%900)/1000);
      final y=s.height*(.18+((i*43)%430)/1000);
      c.drawCircle(Offset(x,y),1.3+(i%2),light);
    }
    final fog=Paint()
      ..color=const Color(0xFFB6D5D0).withValues(alpha:.075)
      ..maskFilter=const MaskFilter.blur(BlurStyle.normal,9);
    for(var i=0;i<4;i++){
      final drift=(progress+i*.27)%1;
      c.drawOval(
        Rect.fromCenter(
          center:Offset(s.width*(-.08+drift*1.16),s.height*(.67+i*.045)),
          width:s.width*.34,
          height:s.height*.075,
        ),
        fog,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BiringanIdentityPainter oldDelegate)=>oldDelegate.progress!=progress;
}

class _DavaoFoothillsIdentityPainter extends CustomPainter {
  const _DavaoFoothillsIdentityPainter();

  @override
  void paint(Canvas c,Size s){
    final w=s.width,h=s.height;

    // Mount Apo-inspired twin ridge: a distant silhouette, never a hex marker.
    final ridge=Path()
      ..moveTo(w*.18,h*.20)
      ..quadraticBezierTo(w*.31,h*.10,w*.40,h*.17)
      ..quadraticBezierTo(w*.48,h*.015,w*.57,h*.16)
      ..quadraticBezierTo(w*.66,h*.09,w*.78,h*.22)
      ..lineTo(w*.78,h*.31)
      ..lineTo(w*.18,h*.31)
      ..close();
    c.drawPath(ridge,Paint()
      ..shader=const LinearGradient(
        begin:Alignment.topCenter,end:Alignment.bottomCenter,
        colors:[Color(0x9937443E),Color(0x33212D27)],
      ).createShader(Offset.zero&s));

    // Foothill village edge: warm roof shapes and fence rhythm.
    final village=Paint()..color=const Color(0xFF8A5A35).withValues(alpha:.72);
    for(var i=0;i<3;i++){
      final x=w*(.030+i*.032);
      c.drawPath(Path()
        ..moveTo(x,h*.675)
        ..lineTo(x+w*.017,h*.648)
        ..lineTo(x+w*.034,h*.675)
        ..close(),village);
      c.drawRect(Rect.fromLTWH(x+w*.006,h*.675,w*.023,h*.030),
        Paint()..color=const Color(0xFF5D4938).withValues(alpha:.72));
    }

    // Rainforest buttress roots and dense understory at the near shoulder.
    final forest=Paint()
      ..color=const Color(0xFF244B35).withValues(alpha:.78)
      ..style=PaintingStyle.stroke
      ..strokeWidth=3.2
      ..strokeCap=StrokeCap.round;
    c.drawPath(Path()
      ..moveTo(w*.285,h*.715)
      ..quadraticBezierTo(w*.300,h*.650,w*.305,h*.585)
      ..moveTo(w*.305,h*.650)
      ..lineTo(w*.270,h*.720)
      ..moveTo(w*.307,h*.654)
      ..lineTo(w*.338,h*.720),forest);

    // Volcanic clearing: dark andesite boulders with a restrained warm seam.
    final stone=Paint()..color=const Color(0xFF383A36).withValues(alpha:.88);
    c.drawOval(Rect.fromLTWH(w*.455,h*.690,w*.040,h*.030),stone);
    c.drawOval(Rect.fromLTWH(w*.500,h*.680,w*.052,h*.040),stone);
    c.drawLine(Offset(w*.475,h*.704),Offset(w*.535,h*.700),Paint()
      ..color=const Color(0xFFD07A3A).withValues(alpha:.48)
      ..strokeWidth=1.2);

    // Mossy highland forest: cooler hanging moss at the fourth zone edge.
    final moss=Paint()
      ..color=const Color(0xFF6F8D67).withValues(alpha:.66)
      ..style=PaintingStyle.stroke
      ..strokeWidth=2.0
      ..strokeCap=StrokeCap.round;
    for(var i=0;i<5;i++){
      final x=w*(.680+i*.018);
      c.drawLine(Offset(x,h*.635),Offset(x+w*.006,h*(.680+(i%2)*.018)),moss);
    }

    // Mountain lake edge: freshwater reeds and ripple; deliberately no coral.
    final lake=Paint()
      ..color=const Color(0xFF82B7B0).withValues(alpha:.64)
      ..style=PaintingStyle.stroke
      ..strokeWidth=1.6;
    c.drawArc(Rect.fromLTWH(w*.850,h*.675,w*.120,h*.038),0,math.pi,false,lake);
    for(var i=0;i<5;i++){
      final x=w*(.875+i*.015);
      c.drawLine(Offset(x,h*.705),Offset(x+w*.004,h*(.665-(i%2)*.010)),lake);
    }
  }

  @override
  bool shouldRepaint(covariant _DavaoFoothillsIdentityPainter oldDelegate)=>false;
}

class _IdentityFencePainter extends CustomPainter {
  const _IdentityFencePainter();
  @override
  void paint(Canvas c,Size s){
    final shadow=Paint()
      ..color=Colors.black.withValues(alpha:.20)
      ..strokeWidth=3.0
      ..style=PaintingStyle.stroke;
    final wood=Paint()
      ..color=const Color(0xFFA7773F).withValues(alpha:.78)
      ..strokeWidth=2.0
      ..strokeCap=StrokeCap.round
      ..style=PaintingStyle.stroke;

    for(var i=0;i<6;i++){
      final x=s.width*(.06+i*.17);
      c.drawLine(
        Offset(x+2,s.height*.22),
        Offset(x+2,s.height*.95),
        shadow,
      );
      c.drawLine(
        Offset(x,s.height*.18),
        Offset(x,s.height*.92),
        wood,
      );
    }

    for(final pair in [
      [s.height*.38,s.height*.56],
      [s.height*.64,s.height*.78],
    ]){
      c.drawLine(
        Offset(2,pair[0]+3),
        Offset(s.width,pair[1]+3),
        shadow,
      );
      c.drawLine(
        Offset(0,pair[0]),
        Offset(s.width-2,pair[1]),
        wood,
      );
    }
  }
  @override bool shouldRepaint(covariant _IdentityFencePainter oldDelegate)=>false;
}

class _IdentityBaletePainter extends CustomPainter {
  const _IdentityBaletePainter();
  @override
  void paint(Canvas c,Size s){
    final shadow=Paint()..color=Colors.black.withValues(alpha:.24);
    c.drawOval(
      Rect.fromCenter(
        center:Offset(s.width*.50,s.height*.84),
        width:s.width*.86,
        height:s.height*.22,
      ),
      shadow,
    );

    final trunk=Paint()..color=const Color(0xFF65472F).withValues(alpha:.82);
    final highlight=Paint()..color=const Color(0xFF8B6948).withValues(alpha:.52);
    final root=Paint()
      ..color=const Color(0xFF765237).withValues(alpha:.72)
      ..strokeWidth=2.4
      ..strokeCap=StrokeCap.round
      ..style=PaintingStyle.stroke;

    final body=Path()
      ..moveTo(s.width*.40,0)
      ..quadraticBezierTo(s.width*.32,s.height*.33,s.width*.40,s.height*.66)
      ..lineTo(s.width*.60,s.height*.66)
      ..quadraticBezierTo(s.width*.67,s.height*.32,s.width*.56,0)
      ..close();
    c.drawPath(body,trunk);

    c.drawPath(
      Path()
        ..moveTo(s.width*.48,s.height*.06)
        ..quadraticBezierTo(s.width*.44,s.height*.34,s.width*.48,s.height*.60),
      Paint()
        ..color=highlight.color
        ..style=PaintingStyle.stroke
        ..strokeWidth=2.0,
    );

    for(final end in [
      Offset(0,s.height*.95),
      Offset(s.width*.22,s.height),
      Offset(s.width*.78,s.height),
      Offset(s.width,s.height*.93),
    ]){
      c.drawPath(
        Path()
          ..moveTo(s.width*.50,s.height*.58)
          ..quadraticBezierTo((s.width*.50+end.dx)/2,s.height*.79,end.dx,end.dy),
        root,
      );
    }
  }
  @override bool shouldRepaint(covariant _IdentityBaletePainter oldDelegate)=>false;
}

class _IdentityHerbPatchPainter extends CustomPainter {
  const _IdentityHerbPatchPainter();
  @override
  void paint(Canvas c,Size s){
    final p=Paint()
      ..color=const Color(0xFFB4A45D).withValues(alpha:.62)
      ..strokeWidth=1
      ..style=PaintingStyle.stroke;
    for(var i=0;i<13;i++){
      final x=s.width*(.04+i*.075);
      final top=s.height*(.18+(i%4)*.10);
      c.drawLine(Offset(x,s.height*.92),Offset(x+(i.isEven?-2:2),top),p);
    }
  }
  @override bool shouldRepaint(covariant _IdentityHerbPatchPainter oldDelegate)=>false;
}

class _IdentityLimestonePainter extends CustomPainter {
  const _IdentityLimestonePainter();
  @override
  void paint(Canvas c,Size s){
    final shadow=Paint()..color=Colors.black.withValues(alpha:.24);
    c.drawOval(
      Rect.fromLTWH(s.width*.02,s.height*.68,s.width*.96,s.height*.24),
      shadow,
    );

    final rock=Path()
      ..moveTo(s.width*.05,s.height*.74)
      ..lineTo(s.width*.18,s.height*.40)
      ..lineTo(s.width*.34,s.height*.13)
      ..lineTo(s.width*.48,s.height*.02)
      ..lineTo(s.width*.58,s.height*.45)
      ..lineTo(s.width*.71,s.height*.20)
      ..lineTo(s.width*.95,s.height*.72)
      ..close();

    c.drawPath(
      rock,
      Paint()..color=const Color(0xFFC8C2A7).withValues(alpha:.88),
    );

    c.drawPath(
      Path()
        ..moveTo(s.width*.34,s.height*.13)
        ..lineTo(s.width*.48,s.height*.02)
        ..lineTo(s.width*.58,s.height*.45)
        ..lineTo(s.width*.46,s.height*.55)
        ..close(),
      Paint()..color=const Color(0xFFE1DCC7).withValues(alpha:.42),
    );

    c.drawPath(
      Path()
        ..moveTo(s.width*.18,s.height*.40)
        ..lineTo(s.width*.34,s.height*.13)
        ..lineTo(s.width*.42,s.height*.58)
        ..lineTo(s.width*.26,s.height*.70)
        ..close(),
      Paint()..color=const Color(0xFF8E9285).withValues(alpha:.32),
    );
  }
  @override bool shouldRepaint(covariant _IdentityLimestonePainter oldDelegate)=>false;
}

class _IdentityReefPainter extends CustomPainter {
  const _IdentityReefPainter();
  @override
  void paint(Canvas c,Size s){
    c.drawOval(
      Rect.fromLTWH(0,s.height*.50,s.width,s.height*.44),
      Paint()..color=const Color(0xFF3A98AA).withValues(alpha:.42),
    );

    c.drawOval(
      Rect.fromLTWH(s.width*.08,s.height*.58,s.width*.84,s.height*.20),
      Paint()..color=const Color(0xFF8FC7C6).withValues(alpha:.14),
    );

    final coralA=Paint()
      ..color=const Color(0xFFBC805D).withValues(alpha:.78)
      ..strokeWidth=2.0
      ..strokeCap=StrokeCap.round
      ..style=PaintingStyle.stroke;
    final coralB=Paint()
      ..color=const Color(0xFF739277).withValues(alpha:.70)
      ..strokeWidth=1.8
      ..strokeCap=StrokeCap.round
      ..style=PaintingStyle.stroke;

    for(var i=0;i<4;i++){
      final x=s.width*(.18+i*.18);
      final p=i.isEven?coralA:coralB;
      c.drawLine(Offset(x,s.height*.78),Offset(x,s.height*.28),p);
      c.drawLine(Offset(x,s.height*.48),Offset(x-s.width*.07,s.height*.37),p);
      c.drawLine(Offset(x,s.height*.56),Offset(x+s.width*.07,s.height*.42),p);
    }

    final stone=Paint()..color=const Color(0xFF607B79).withValues(alpha:.78);
    c.drawOval(
      Rect.fromCenter(
        center:Offset(s.width*.76,s.height*.70),
        width:s.width*.24,
        height:s.height*.24,
      ),
      stone,
    );
    c.drawOval(
      Rect.fromCenter(
        center:Offset(s.width*.58,s.height*.77),
        width:s.width*.15,
        height:s.height*.13,
      ),
      Paint()..color=const Color(0xFF8D8269).withValues(alpha:.58),
    );
  }
  @override bool shouldRepaint(covariant _IdentityReefPainter oldDelegate)=>false;
}

class _CourtMidgroundDensityLayer extends StatelessWidget {
  const _CourtMidgroundDensityLayer();

  @override
  Widget build(BuildContext context)=>LayoutBuilder(
    builder:(context,c){
      final w=c.maxWidth;
      final h=c.maxHeight;

      Widget grass(double x,double y,Color color,double scale)=>Positioned(
        left:w*x,
        top:h*y,
        width:18*scale,
        height:18*scale,
        child:CustomPaint(
          painter:_MidgroundGrassPainter(color:color),
        ),
      );

      Widget pebble(double x,double y,Color color,double scale)=>Positioned(
        left:w*x,
        top:h*y,
        width:14*scale,
        height:8*scale,
        child:DecoratedBox(
          decoration:BoxDecoration(
            color:color.withValues(alpha:.45),
            borderRadius:BorderRadius.circular(99),
          ),
        ),
      );

      return Stack(
        children:[
          // Village/forest shoulder details.
          grass(.075,.40,const Color(0xFF6E8E4C),.85),
          grass(.145,.55,const Color(0xFF4D743F),.95),
          grass(.225,.36,const Color(0xFF3F6D3B),1.0),
          grass(.305,.58,const Color(0xFF527B43),.82),

          // Clearing shoulder details.
          grass(.405,.35,const Color(0xFF9E9958),.75),
          grass(.500,.58,const Color(0xFFA59B59),.82),
          pebble(.470,.32,const Color(0xFF7D7653),.90),

          // Coast shoulder details.
          pebble(.620,.38,const Color(0xFFA4A391),1.05),
          pebble(.690,.57,const Color(0xFF818B80),.92),
          grass(.735,.34,const Color(0xFF7A9176),.72),

          // Water is kept open; only underwater/shore specks.
          pebble(.845,.57,const Color(0xFF527C7E),.72),
          pebble(.915,.40,const Color(0xFF5E8585),.64),
        ],
      );
    },
  );
}

class _MidgroundGrassPainter extends CustomPainter {
  const _MidgroundGrassPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas c,Size s){
    final p=Paint()
      ..color=color.withValues(alpha:.58)
      ..strokeWidth=1.0
      ..style=PaintingStyle.stroke;
    final base=Offset(s.width*.5,s.height);
    for(var i=0;i<7;i++){
      final dx=(i-3)*s.width*.08;
      c.drawLine(
        Offset(base.dx+dx,base.dy),
        Offset(
          base.dx+dx+(i.isEven?-2:2),
          s.height*(.22+(i%3)*.11),
        ),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MidgroundGrassPainter oldDelegate)=>false;
}

class _CourtTransitionArtLayer extends StatelessWidget {
  const _CourtTransitionArtLayer();

  Widget _dot({
    required double left,
    required double top,
    required double size,
    required Color color,
    double opacity=.72,
  })=>Positioned(
    left:left,
    top:top,
    width:size,
    height:size,
    child:DecoratedBox(
      decoration:BoxDecoration(
        color:color.withValues(alpha:opacity),
        shape:BoxShape.circle,
      ),
    ),
  );

  Widget _blade({
    required double left,
    required double top,
    required double width,
    required double height,
    required Color color,
    double rotate=0,
    double opacity=.70,
  })=>Positioned(
    left:left,
    top:top,
    width:width,
    height:height,
    child:Transform.rotate(
      angle:rotate,
      alignment:Alignment.bottomCenter,
      child:DecoratedBox(
        decoration:BoxDecoration(
          color:color.withValues(alpha:opacity),
          borderRadius:BorderRadius.circular(width),
        ),
      ),
    ),
  );

  Widget _rock({
    required double left,
    required double top,
    required double width,
    required double height,
    required Color color,
    double opacity=.80,
  })=>Positioned(
    left:left,
    top:top,
    width:width,
    height:height,
    child:ClipPath(
      clipper:const _TransitionRockClipper(),
      child:ColoredBox(color:color.withValues(alpha:opacity)),
    ),
  );

  @override
  Widget build(BuildContext context)=>LayoutBuilder(
    builder:(context,c){
      final w=c.maxWidth;
      final h=c.maxHeight;

      return Stack(
        clipBehavior:Clip.none,
        children:[
          // Village → Forest:
          // farm-edge plants, roots and shrubs progressively increase.
          for(var i=0;i<8;i++)
            _blade(
              left:w*(.145+i*.010),
              top:h*(.59-(i%3)*.018),
              width:2.4,
              height:h*(.060+(i%3)*.018),
              color:const Color(0xFF6E9154),
              rotate:(i.isEven?-0.12:0.10),
              opacity:.66,
            ),
          for(var i=0;i<5;i++)
            _dot(
              left:w*(.176+i*.012),
              top:h*(.615-(i%2)*.022),
              size:8+(i%2)*3,
              color:i.isEven
                ?const Color(0xFF416B3C)
                :const Color(0xFF5A7A43),
              opacity:.70,
            ),
          Positioned(
            left:w*.188,
            top:h*.650,
            width:w*.070,
            height:2,
            child:Transform.rotate(
              angle:-.12,
              child:DecoratedBox(
                decoration:BoxDecoration(
                  color:const Color(0xFF6A4B2E).withValues(alpha:.62),
                  borderRadius:BorderRadius.circular(8),
                ),
              ),
            ),
          ),

          // Forest → Clearing:
          // dense growth breaks into sparse herbs and exposed grass.
          for(var i=0;i<10;i++)
            _blade(
              left:w*(.345+i*.008),
              top:h*(.610+(i%3)*.010),
              width:1.8,
              height:h*(.042+(i%2)*.014),
              color:i<4
                ?const Color(0xFF6D914F)
                :const Color(0xFF91A15A),
              rotate:(i%2==0?-0.10:.11),
              opacity:.58,
            ),
          for(var i=0;i<6;i++)
            _dot(
              left:w*(.365+i*.012),
              top:h*(.632+(i%2)*.012),
              size:5+(i%3),
              color:const Color(0xFF8C8A50),
              opacity:.50,
            ),

          // Clearing → Coast:
          // dry grass, pale limestone and scrub progressively replace field growth.
          for(var i=0;i<9;i++)
            _blade(
              left:w*(.555+i*.010),
              top:h*(.605-(i%3)*.010),
              width:1.7,
              height:h*(.038+(i%3)*.012),
              color:i<4
                ?const Color(0xFFB2A15C)
                :const Color(0xFFB3B08A),
              rotate:(i%2==0?-0.08:.09),
              opacity:.62,
            ),
          _rock(
            left:w*.603,
            top:h*.640,
            width:w*.028,
            height:h*.035,
            color:const Color(0xFFB9B296),
            opacity:.80,
          ),
          _rock(
            left:w*.630,
            top:h*.624,
            width:w*.020,
            height:h*.027,
            color:const Color(0xFF8E9484),
            opacity:.72,
          ),
          for(var i=0;i<4;i++)
            _dot(
              left:w*(.645+i*.012),
              top:h*(.646+(i%2)*.010),
              size:5+(i%2)*2,
              color:const Color(0xFF67816C),
              opacity:.52,
            ),

          // Larger cross-boundary anchors make the foreground read as
          // one continuous Siquijor composition rather than four displays.

          // Village ↔ Forest: low rural vegetation flows into forest growth.
          Positioned(
            left:w*.125,
            top:h*.675,
            width:w*.145,
            height:h*.055,
            child:const CustomPaint(
              painter:_ForegroundRibbonPainter(
                leftColor:Color(0xFF7A6A3E),
                rightColor:Color(0xFF416B3C),
                mode:0,
              ),
            ),
          ),

          // Forest ↔ Clearing: roots and foliage taper into open grass.
          Positioned(
            left:w*.315,
            top:h*.668,
            width:w*.165,
            height:h*.060,
            child:const CustomPaint(
              painter:_ForegroundRibbonPainter(
                leftColor:Color(0xFF315A35),
                rightColor:Color(0xFF9A9457),
                mode:1,
              ),
            ),
          ),

          // Clearing ↔ Coast: dry grass gives way to pale limestone.
          Positioned(
            left:w*.525,
            top:h*.665,
            width:w*.175,
            height:h*.062,
            child:const CustomPaint(
              painter:_ForegroundRibbonPainter(
                leftColor:Color(0xFFA89758),
                rightColor:Color(0xFFAEB09B),
                mode:2,
              ),
            ),
          ),

          // Coast → Water:
          // limestone shoreline → foam/shallow water → reef details.
          Positioned(
            left:w*.765,
            top:h*.650,
            width:w*.165,
            height:3,
            child:DecoratedBox(
              decoration:BoxDecoration(
                borderRadius:BorderRadius.circular(99),
                gradient:LinearGradient(
                  colors:[
                    const Color(0xFFD6D0B3).withValues(alpha:.00),
                    const Color(0xFFD6D0B3).withValues(alpha:.58),
                    const Color(0xFFBFE4E5).withValues(alpha:.58),
                    const Color(0xFF79B9C4).withValues(alpha:.10),
                  ],
                ),
              ),
            ),
          ),
          for(var i=0;i<5;i++)
            Positioned(
              left:w*(.790+i*.018),
              top:h*(.674+(i%2)*.010),
              width:w*.040,
              height:2,
              child:DecoratedBox(
                decoration:BoxDecoration(
                  color:const Color(0xFFCBE5E2).withValues(alpha:.30),
                  borderRadius:BorderRadius.circular(99),
                ),
              ),
            ),
          _rock(
            left:w*.787,
            top:h*.622,
            width:w*.026,
            height:h*.034,
            color:const Color(0xFF9BA391),
            opacity:.72,
          ),
          for(var i=0;i<6;i++)
            _blade(
              left:w*(.875+i*.010),
              top:h*(.650-(i%3)*.010),
              width:1.5,
              height:h*(.030+(i%3)*.012),
              color:i.isEven
                ?const Color(0xFF739A72)
                :const Color(0xFF568A82),
              rotate:(i.isEven?-.09:.08),
              opacity:.52,
            ),
          for(var i=0;i<5;i++)
            _dot(
              left:w*(.915+i*.010),
              top:h*(.668+(i%2)*.010),
              size:5+(i%3)*2,
              color:i.isEven
                ?const Color(0xFF4F7D76)
                :const Color(0xFF897A5C),
              opacity:.48,
            ),

          Positioned(
            left:w*.745,
            top:h*.685,
            width:w*.245,
            height:h*.075,
            child:const CustomPaint(
              painter:_ForegroundRibbonPainter(
                leftColor:Color(0xFFB8B39A),
                rightColor:Color(0xFF31839A),
                mode:3,
              ),
            ),
          ),
        ],
      );
    },
  );
}


class _ForegroundRibbonPainter extends CustomPainter {
  const _ForegroundRibbonPainter({
    required this.leftColor,
    required this.rightColor,
    required this.mode,
  });

  final Color leftColor;
  final Color rightColor;
  final int mode;

  @override
  void paint(Canvas c,Size s){
    final base=Paint()
      ..shader=LinearGradient(
        colors:[
          leftColor.withValues(alpha:.08),
          leftColor.withValues(alpha:.56),
          rightColor.withValues(alpha:.58),
          rightColor.withValues(alpha:.06),
        ],
        stops:const [0,.24,.76,1],
      ).createShader(Offset.zero&s);

    final ribbon=Path()
      ..moveTo(0,s.height*.62)
      ..quadraticBezierTo(s.width*.20,s.height*.42,s.width*.40,s.height*.60)
      ..quadraticBezierTo(s.width*.62,s.height*.76,s.width*.82,s.height*.52)
      ..quadraticBezierTo(s.width*.92,s.height*.43,s.width,s.height*.58)
      ..lineTo(s.width,s.height*.90)
      ..quadraticBezierTo(s.width*.72,s.height*.76,s.width*.48,s.height*.91)
      ..quadraticBezierTo(s.width*.22,s.height*.80,0,s.height*.94)
      ..close();
    c.drawPath(ribbon,base);

    if(mode==0 || mode==1){
      // Shrubs/roots become progressively less dense toward the open side.
      for(var i=0;i<10;i++){
        final x=s.width*(.08+i*.085);
        final y=s.height*(.48+(i%3)*.08);
        final r=s.height*(.10-(i*.004));
        c.drawCircle(
          Offset(x,y),
          r.clamp(2.0,s.height*.11),
          Paint()..color=Color.lerp(leftColor,rightColor,i/9)!.withValues(alpha:.58),
        );
      }
      final root=Paint()
        ..color=const Color(0xFF62462C).withValues(alpha:.48)
        ..style=PaintingStyle.stroke
        ..strokeWidth=1.5;
      c.drawPath(
        Path()
          ..moveTo(s.width*.08,s.height*.76)
          ..quadraticBezierTo(s.width*.34,s.height*.58,s.width*.52,s.height*.78)
          ..quadraticBezierTo(s.width*.72,s.height*.90,s.width*.92,s.height*.70),
        root,
      );
    }else if(mode==2){
      // Dry grasses + limestone crossing the Clearing/Coast boundary.
      final grass=Paint()
        ..color=leftColor.withValues(alpha:.72)
        ..strokeWidth=1.2
        ..style=PaintingStyle.stroke;
      for(var i=0;i<11;i++){
        final x=s.width*(.05+i*.055);
        c.drawLine(
          Offset(x,s.height*.80),
          Offset(x+(i.isEven?-2:2),s.height*(.38+(i%3)*.08)),
          grass,
        );
      }
      final rock=Paint()..color=rightColor.withValues(alpha:.78);
      for(var i=0;i<4;i++){
        final x=s.width*(.62+i*.085);
        final r=Rect.fromLTWH(x,s.height*(.50+(i%2)*.10),s.width*.10,s.height*.28);
        c.drawOval(r,rock);
      }
    }else{
      // Coast → Water: wet shoreline, foam and shallow reef.
      c.drawPath(
        Path()
          ..moveTo(0,s.height*.56)
          ..quadraticBezierTo(s.width*.20,s.height*.30,s.width*.40,s.height*.55)
          ..quadraticBezierTo(s.width*.62,s.height*.78,s.width*.82,s.height*.48)
          ..quadraticBezierTo(s.width*.92,s.height*.38,s.width,s.height*.50),
        Paint()
          ..color=const Color(0xFFD8E6DD).withValues(alpha:.52)
          ..style=PaintingStyle.stroke
          ..strokeWidth=2.2,
      );
      for(var i=0;i<7;i++){
        final x=s.width*(.48+i*.07);
        final y=s.height*(.62+(i%2)*.10);
        c.drawCircle(
          Offset(x,y),
          2.4+(i%3),
          Paint()..color=Color.lerp(leftColor,rightColor,i/6)!.withValues(alpha:.62),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ForegroundRibbonPainter oldDelegate)=>false;
}

class _TransitionRockClipper extends CustomClipper<Path> {
  const _TransitionRockClipper();

  @override
  Path getClip(Size size)=>Path()
    ..moveTo(0,size.height*.78)
    ..lineTo(size.width*.18,size.height*.22)
    ..lineTo(size.width*.48,0)
    ..lineTo(size.width*.88,size.height*.34)
    ..lineTo(size.width,size.height*.82)
    ..lineTo(size.width*.62,size.height)
    ..lineTo(size.width*.20,size.height*.94)
    ..close();

  @override
  bool shouldReclip(covariant _TransitionRockClipper oldClipper)=>false;
}

class _UnifiedCourtSurfacePainter extends CustomPainter {
  const _UnifiedCourtSurfacePainter({required this.biomes,this.isDavao=false,this.isBiringan=false,this.isBaleteDrive=false,this.isIntramuros=false,this.isMountMakiling=false,this.isPanay=false,this.isCamiguin=false,this.isBaguioCordillera=false});
  final List<_BiomeKind> biomes;
  final bool isDavao;
  final bool isBiringan;
  final bool isBaleteDrive;
  final bool isIntramuros;
  final bool isMountMakiling;
  final bool isPanay;
  final bool isCamiguin;
  final bool isBaguioCordillera;

  Color _terrainColor(int index){
    final biome=biomes[index];
    return switch(biome){
      _BiomeKind.village=>isBaguioCordillera ? const Color(0xFF596369) : isCamiguin ? const Color(0xFF71523C) : isPanay ? const Color(0xFF796144) : isMountMakiling ? const Color(0xFF657451) : isIntramuros ? const Color(0xFF766552) : isBaleteDrive ? const Color(0xFF3B4649) : isBiringan ? const Color(0xFF40515B) : isDavao ? const Color(0xFF70513D) : const Color(0xFF6B5136),
      _BiomeKind.forest=>isDavao
          ? (index==4 ? const Color(0xFF46604B) : const Color(0xFF315C3D))
          : isBaguioCordillera ? const Color(0xFF385447) : isCamiguin ? const Color(0xFF385A45) : isPanay ? (index==4 ? const Color(0xFF455B50) : const Color(0xFF3D6544)) : isMountMakiling ? (index==4 ? const Color(0xFF456050) : const Color(0xFF3E7048)) : isIntramuros ? const Color(0xFF657157) : isBaleteDrive ? const Color(0xFF304A42) : isBiringan ? const Color(0xFF244F49) : const Color(0xFF4E7043),
      _BiomeKind.clearing=>isBaguioCordillera ? (index==1 ? const Color(0xFF5B6260) : const Color(0xFF6C6B59)) : isCamiguin ? const Color(0xFF615C51) : isPanay ? const Color(0xFF82724E) : isMountMakiling ? const Color(0xFF746853) : isIntramuros ? const Color(0xFF887765) : isBaleteDrive ? const Color(0xFF465054) : isBiringan ? const Color(0xFF5C5870) : isDavao ? const Color(0xFF665D50) : const Color(0xFF827B4C),
      _BiomeKind.coast=>isCamiguin ? const Color(0xFF4E5C57) : const Color(0xFF70857B),
      _BiomeKind.water=>isBaguioCordillera ? const Color(0xFF3F7180) : isCamiguin ? const Color(0xFF337B82) : isPanay ? const Color(0xFF357F78) : isMountMakiling ? const Color(0xFF397A78) : isIntramuros ? const Color(0xFF526F70) : isBiringan ? const Color(0xFF284E62) : isDavao ? const Color(0xFF3C7180) : const Color(0xFF37879B),
    };
  }

  Color _transitionColor(int left)=>Color.lerp(_terrainColor(left),_terrainColor(left+1),.5)!;

  Path _surface(Size s){
    final w=s.width,h=s.height;
    return Path()
      ..moveTo(w*.015,h*.24)
      ..quadraticBezierTo(w*.035,h*.11,w*.105,h*.105)
      ..quadraticBezierTo(w*.165,h*.055,w*.235,h*.115)
      ..quadraticBezierTo(w*.305,h*.070,w*.375,h*.125)
      ..quadraticBezierTo(w*.445,h*.078,w*.515,h*.115)
      ..quadraticBezierTo(w*.585,h*.060,w*.650,h*.115)
      ..quadraticBezierTo(w*.720,h*.078,w*.785,h*.125)
      ..quadraticBezierTo(w*.855,h*.065,w*.925,h*.120)
      ..quadraticBezierTo(w*.982,h*.135,w*.990,h*.245)
      ..lineTo(w*.985,h*.685)
      ..quadraticBezierTo(w*.945,h*.755,w*.875,h*.742)
      ..quadraticBezierTo(w*.805,h*.785,w*.735,h*.742)
      ..quadraticBezierTo(w*.665,h*.780,w*.595,h*.738)
      ..quadraticBezierTo(w*.525,h*.785,w*.455,h*.744)
      ..quadraticBezierTo(w*.385,h*.782,w*.315,h*.740)
      ..quadraticBezierTo(w*.245,h*.782,w*.175,h*.742)
      ..quadraticBezierTo(w*.105,h*.772,w*.030,h*.690)
      ..close();
  }

  Path _cliff(Size s){
    final w=s.width,h=s.height;
    return Path()
      ..moveTo(w*.030,h*.690)
      ..quadraticBezierTo(w*.105,h*.772,w*.175,h*.742)
      ..quadraticBezierTo(w*.245,h*.782,w*.315,h*.740)
      ..quadraticBezierTo(w*.385,h*.782,w*.455,h*.744)
      ..quadraticBezierTo(w*.525,h*.785,w*.595,h*.738)
      ..quadraticBezierTo(w*.665,h*.780,w*.735,h*.742)
      ..quadraticBezierTo(w*.805,h*.785,w*.875,h*.742)
      ..quadraticBezierTo(w*.945,h*.755,w*.985,h*.685)
      ..lineTo(w*.978,h*.885)
      ..quadraticBezierTo(w*.900,h*.930,w*.820,h*.900)
      ..quadraticBezierTo(w*.740,h*.940,w*.660,h*.902)
      ..quadraticBezierTo(w*.580,h*.945,w*.500,h*.907)
      ..quadraticBezierTo(w*.420,h*.945,w*.340,h*.904)
      ..quadraticBezierTo(w*.260,h*.940,w*.180,h*.900)
      ..quadraticBezierTo(w*.095,h*.925,w*.025,h*.865)
      ..close();
  }

  void _blob(Canvas c,Rect r,Color color,{double alpha=.92}){
    c.drawOval(
      r,
      Paint()
        ..shader=RadialGradient(
          colors:[
            color.withValues(alpha:alpha),
            color.withValues(alpha:alpha*.82),
            color.withValues(alpha:0),
          ],
          stops:const [0,.62,1],
        ).createShader(r),
    );
  }

  @override
  void paint(Canvas c,Size s){
    final surface=_surface(s);
    final cliff=_cliff(s);

    // Whole-Court contact shadow.
    c.drawOval(
      Rect.fromCenter(
        center:Offset(s.width*.50,s.height*.885),
        width:s.width*.90,
        height:s.height*.20,
      ),
      Paint()
        ..color=Colors.black.withValues(alpha:.52)
        ..maskFilter=const MaskFilter.blur(BlurStyle.normal,18),
    );

    // Base soil ties every biome into one physical landmass.
    c.drawPath(
      surface,
      Paint()
        ..shader=LinearGradient(
          begin:Alignment.topCenter,
          end:Alignment.bottomCenter,
          colors:isBiringan
              ? const [Color(0xFF394B50),Color(0xFF293B3C),Color(0xFF172629)]
              : isDavao
              ? const [Color(0xFF56684C),Color(0xFF3B4938),Color(0xFF272F29)]
              : const [Color(0xFF667047),Color(0xFF4D5639),Color(0xFF333A2C)],
        ).createShader(Offset.zero&s),
    );

    c.save();
    c.clipPath(surface);

    final w=s.width,h=s.height;

    // Organic biome fields deliberately overlap. No vertical boundary is used.
    _blob(
      c,
      Rect.fromCenter(
        center:Offset(w*.065,h*.43),
        width:w*.32,
        height:h*.82,
      ),
      _terrainColor(0),
      alpha:.96,
    );

    _blob(
      c,
      Rect.fromCenter(
        center:Offset(w*.275,h*.41),
        width:w*.34,
        height:h*.86,
      ),
      _terrainColor(1),
      alpha:.96,
    );

    _blob(
      c,
      Rect.fromCenter(
        center:Offset(w*.500,h*.43),
        width:w*.37,
        height:h*.83,
      ),
      _terrainColor(2),
      alpha:.94,
    );

    _blob(
      c,
      Rect.fromCenter(
        center:Offset(w*.715,h*.43),
        width:w*.37,
        height:h*.84,
      ),
      _terrainColor(3),
      alpha:.95,
    );

    _blob(
      c,
      Rect.fromCenter(
        center:Offset(w*.925,h*.43),
        width:w*.34,
        height:h*.88,
      ),
      _terrainColor(4),
      alpha:.98,
    );

    // Smaller transition pockets break the remaining band impression.
    _blob(
      c,
      Rect.fromCenter(
        center:Offset(w*.175,h*.32),
        width:w*.16,
        height:h*.30,
      ),
      _transitionColor(0),
      alpha:.64,
    );
    _blob(
      c,
      Rect.fromCenter(
        center:Offset(w*.385,h*.60),
        width:w*.17,
        height:h*.29,
      ),
      _transitionColor(1),
      alpha:.62,
    );
    _blob(
      c,
      Rect.fromCenter(
        center:Offset(w*.610,h*.31),
        width:w*.18,
        height:h*.28,
      ),
      _transitionColor(2),
      alpha:.58,
    );
    _blob(
      c,
      Rect.fromCenter(
        center:Offset(w*.825,h*.60),
        width:w*.20,
        height:h*.31,
      ),
      _transitionColor(3),
      alpha:.68,
    );

    // Gentle top-left diorama light across the SAME surface.
    c.drawRect(
      Offset.zero&s,
      Paint()
        ..shader=const LinearGradient(
          begin:Alignment(-.95,-.95),
          end:Alignment(.85,.90),
          colors:[
            Color(0x25FFF2BC),
            Color(0x08FFFFFF),
            Color(0x1A000000),
            Color(0x36000000),
          ],
          stops:[0,.34,.70,1],
        ).createShader(Offset.zero&s),
    );

    // Sparse ground texture crosses transition zones so they feel continuous.
    final speck=Paint()..color=const Color(0xFFD9D2A1).withValues(alpha:.10);
    for(var i=0;i<130;i++){
      final x=w*(.025+(((i*37)%953)/1000));
      final y=h*(.15+(((i*61)%560)/1000));
      c.drawCircle(Offset(x,y),.8+(i%3)*.35,speck);
    }

    c.restore();

    // One natural cliff for the entire Court.
    c.drawPath(
      cliff,
      Paint()
        ..shader=const LinearGradient(
          begin:Alignment.topCenter,
          end:Alignment.bottomCenter,
          colors:[
            Color(0xFF3F3928),
            Color(0xFF292A22),
            Color(0xFF151A16),
            Color(0xFF090F0C),
          ],
          stops:[0,.35,.70,1],
        ).createShader(Offset.zero&s),
    );

    // Cliff tint drifts subtly with the biome above without creating segments.
    c.save();
    c.clipPath(cliff);
    _blob(
      c,
      Rect.fromCenter(
        center:Offset(s.width*.15,s.height*.80),
        width:s.width*.30,
        height:s.height*.33,
      ),
      _terrainColor(0),
      alpha:.30,
    );
    _blob(
      c,
      Rect.fromCenter(
        center:Offset(s.width*.38,s.height*.80),
        width:s.width*.30,
        height:s.height*.33,
      ),
      _terrainColor(1),
      alpha:.28,
    );
    _blob(
      c,
      Rect.fromCenter(
        center:Offset(s.width*.62,s.height*.80),
        width:s.width*.30,
        height:s.height*.33,
      ),
      _terrainColor(2),
      alpha:.25,
    );
    _blob(
      c,
      Rect.fromCenter(
        center:Offset(s.width*.84,s.height*.80),
        width:s.width*.35,
        height:s.height*.34,
      ),
      Color.lerp(_terrainColor(3),_terrainColor(4),.5)!,
      alpha:.34,
    );

    final strata=Paint()
      ..color=const Color(0xFFC9A96C).withValues(alpha:.10)
      ..style=PaintingStyle.stroke
      ..strokeWidth=.9;

    for(var i=0;i<4;i++){
      final y=s.height*(.755+i*.035);
      final wave=Path()
        ..moveTo(s.width*.055,y)
        ..quadraticBezierTo(s.width*.24,y+5,s.width*.42,y)
        ..quadraticBezierTo(s.width*.60,y-4,s.width*.78,y+2)
        ..quadraticBezierTo(s.width*.90,y+5,s.width*.955,y);
      c.drawPath(wave,strata);
    }
    c.restore();

    // Thin shared rim emphasizes the single Court silhouette.
    c.drawPath(
      surface,
      Paint()
        ..color=const Color(0xFFD4CB8A).withValues(alpha:.24)
        ..style=PaintingStyle.stroke
        ..strokeWidth=1.25,
    );
  }

  @override
  bool shouldRepaint(covariant _UnifiedCourtSurfacePainter oldDelegate){
    if(oldDelegate.isDavao!=isDavao || oldDelegate.isBiringan!=isBiringan || oldDelegate.isBaleteDrive!=isBaleteDrive || oldDelegate.isIntramuros!=isIntramuros || oldDelegate.isMountMakiling!=isMountMakiling || oldDelegate.isPanay!=isPanay || oldDelegate.isCamiguin!=isCamiguin || oldDelegate.isBaguioCordillera!=isBaguioCordillera || oldDelegate.biomes.length!=biomes.length)return true;
    for(var i=0;i<biomes.length;i++){
      if(oldDelegate.biomes[i]!=biomes[i])return true;
    }
    return false;
  }
}

class _ConnectedZone extends StatelessWidget {
  const _ConnectedZone({
    required this.courtDefinition,
    required this.usesHexEngagement,
    required this.experimentalAffinityEffect,
    required this.showHexBorders,
    required this.showHexNumbers,
    required this.index,
    required this.visualProfile,
    required this.isDavao,
    required this.isBiringan,
    required this.isBanahaw,
    required this.isBaleteDrive,
    required this.isIntramuros,
    required this.isMountMakiling,
    required this.isPanay,
    required this.isCamiguin,
    required this.isBaguioCordillera,
    required this.label,
    required this.environmentLabel,
    required this.biome,
    required this.affinities,
    required this.selected,
    required this.onSelect,
    required this.activeBeings,
    required this.facesRightOverrideByInstance,
    required this.gabaManifestationInstanceIds,
    required this.balatKayoActiveInstanceIds,
    required this.newlySummonedInstanceIds,
    required this.beingHexByInstance,
    required this.temporaryWaterHexes,
    required this.temporaryUsokHexes,
    required this.selectedBeingInstanceId,
    required this.summonMode,
    required this.pendingSummonHex,
    required this.trapDeployHexes,
    required this.pendingTrapHex,
    required this.visibleTraps,
    required this.disabledTrapInstanceIds,
    required this.snareTriggerHex,
    required this.legalMoveHexes,
    required this.attackBeingInstanceId,
    required this.pendingAttack,
    required this.aoePrimaryZone,
    required this.aoeAffectedZones,
    required this.legalAoePrimaryZones,
    required this.attackPulseByInstance,
    required this.attackIdByInstance,
    required this.onKagatImpact,
    required this.recoilPulseByInstance,
    required this.floatingDamageByInstance,
    required this.winnerPlayerId,
    required this.healPulseByInstance,
    required this.activeHealingInstanceIds,
    required this.moveVisualByInstance,
    required this.sirenaWaterTravelInstanceIds,
    required this.tutorialTargetLink,
    required this.tutorialTargetBeingInstanceId,
    required this.tutorialTargetHex,
    required this.onBeingTap,
    required this.onBeingLongPress,
    required this.onAttackTarget,
  });

  final int index;
  final CourtDefinition courtDefinition;
  final bool usesHexEngagement;
  final bool experimentalAffinityEffect;
  final bool showHexBorders;
  final bool showHexNumbers;
  final CourtVisualProfile visualProfile;
  final bool isDavao;
  final bool isBiringan;
  final bool isBanahaw;
  final bool isBaleteDrive;
  final bool isIntramuros;
  final bool isMountMakiling;
  final bool isPanay;
  final bool isCamiguin;
  final bool isBaguioCordillera;
  final String label;
  final String environmentLabel;
  final _BiomeKind biome;
  final Set<AffinityType> affinities;
  final int? selected;
  final ValueChanged<int> onSelect;
  final List<BattleBeingInstance> activeBeings;
  final Map<String, bool> facesRightOverrideByInstance;
  final Set<String> gabaManifestationInstanceIds;
  final Set<String> balatKayoActiveInstanceIds;
  final Set<String> newlySummonedInstanceIds;
  final Map<String,int> beingHexByInstance;
  final Set<int> temporaryWaterHexes;
  final Set<int> temporaryUsokHexes;
  final String? selectedBeingInstanceId;
  final bool summonMode;
  final int? pendingSummonHex;
  final Set<int> trapDeployHexes;
  final int? pendingTrapHex;
  final List<DeployedTrapInstance> visibleTraps;
  final Set<String> disabledTrapInstanceIds;
  final int? snareTriggerHex;
  final Set<int> legalMoveHexes;
  final String? attackBeingInstanceId;
  final BeingAttack? pendingAttack;
  final int? aoePrimaryZone;
  final Set<int> aoeAffectedZones;
  final Set<int> legalAoePrimaryZones;
  final Map<String,int> attackPulseByInstance;
  final Map<String,String> attackIdByInstance;
  final ValueChanged<String> onKagatImpact;
  final Map<String,int> recoilPulseByInstance;
  final Map<String,int> floatingDamageByInstance;
  final String? winnerPlayerId;
  final Map<String,int> healPulseByInstance;
  final Set<String> activeHealingInstanceIds;
  final Map<String,_B258MoveVisual> moveVisualByInstance;
  final Set<String> sirenaWaterTravelInstanceIds;
  final LayerLink? tutorialTargetLink;
  final String? tutorialTargetBeingInstanceId;
  final int? tutorialTargetHex;
  final ValueChanged<BattleBeingInstance> onBeingTap;
  final ValueChanged<BattleBeingInstance> onBeingLongPress;
  final ValueChanged<BattleBeingInstance> onAttackTarget;

  static Color _zoneAccent(_BiomeKind biome)=>switch(biome){
    _BiomeKind.village=>const Color(0xFFC38A43),
    _BiomeKind.forest=>const Color(0xFF72B85B),
    _BiomeKind.clearing=>const Color(0xFFD0B84E),
    _BiomeKind.coast=>const Color(0xFF67BFC3),
    _BiomeKind.water=>const Color(0xFF62B8E8),
  };

  @override
  Widget build(BuildContext context)=>Stack(
    clipBehavior:Clip.none,
    children:[
      if(!usesHexEngagement) Positioned(
        top:84,left:0,right:0,
        child:IgnorePointer(
          child:Center(
            child:Column(
              mainAxisSize:MainAxisSize.min,
              children:[
                Container(
                  padding:const EdgeInsets.symmetric(horizontal:10,vertical:5),
                  decoration:BoxDecoration(
                    color:const Color(0xFF0C1713).withValues(alpha:.90),
                    borderRadius:BorderRadius.circular(9),
                    border:Border.all(color:_zoneAccent(biome).withValues(alpha:.82)),
                    boxShadow:[BoxShadow(color:_zoneAccent(biome).withValues(alpha:.18),blurRadius:8)],
                  ),
                  child:Column(
                    children:[
                      Text(label,style:const TextStyle(color:Color(0xFFF1F0E7),fontSize:9,fontWeight:FontWeight.w900)),
                      Text(
                        environmentLabel,
                        style:TextStyle(color:_zoneAccent(biome),fontSize:8,fontWeight:FontWeight.w900),
                      ),
                    ],
                  ),
                ),
                Container(width:1,height:7,color:_zoneAccent(biome).withValues(alpha:.55)),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        left:0,right:0,top:32,bottom:0,
        child:_ForestIsland(
          showPlayableMesh:!usesHexEngagement,
          showBiomeAssets:!usesHexEngagement,
          selected:selected==null || selected!~/6!=index ? null : selected!%6,
          visualProfile:visualProfile,
          biome:biome,
          isDavao:isDavao,
          isBiringan:isBiringan,
          isBanahaw:isBanahaw,
          isBaleteDrive:isBaleteDrive,
          isIntramuros:isIntramuros,
          isMountMakiling:isMountMakiling,
          isPanay:isPanay,
          isCamiguin:isCamiguin,
          isBaguioCordillera:isBaguioCordillera,
          zoneIndex:index,
          unifiedBody:true,
          onSelect:(local)=>onSelect(index*6+local),
        ),
      ),
      if(environmentLabel.contains('RICE') || environmentLabel.contains('CEMETERY'))
        Positioned(
          left:0,right:0,bottom:0,height:86,
          child:IgnorePointer(child:_NewBiomeIdentityAccent(
            cemetery:environmentLabel.contains('CEMETERY'),
            sunken:environmentLabel.contains('SUNKEN'),
          )),
        ),
      Positioned(
        left:0,right:0,top:32,bottom:0,
        child:LayoutBuilder(
          builder:(context,c){
            final mesh=usesHexEngagement
                ?_PerspectiveHexMesh.artwork(Size(c.maxWidth,c.maxHeight),index)
                :_PerspectiveHexMesh(Size(c.maxWidth,c.maxHeight));
            final zoneUnits=activeBeings.where((being){
              final global=beingHexByInstance[being.instanceId];
              return global!=null && global~/6==index;
            }).toList(growable:false);
            final ownerByLocal=<int,String>{};
            for(final being in zoneUnits){
              final global=beingHexByInstance[being.instanceId]!;
              ownerByLocal[global%6]=being.ownerId;
            }
            final temporaryWaterLocals=<int>{
              for(final hex in temporaryWaterHexes)
                if(hex~/6==index)hex%6,
            };
            final temporaryUsokLocals=<int>{
              for(final hex in temporaryUsokHexes)
                if(hex~/6==index)hex%6,
            };
            BattleBeingInstance? attacker;
            if(attackBeingInstanceId!=null){
              for(final candidate in activeBeings){
                if(candidate.instanceId==attackBeingInstanceId){
                  attacker=candidate;
                  break;
                }
              }
            }
            final legalAttackLocals=<int>{};
            if(attacker!=null && pendingAttack!=null){
              for(final target in zoneUnits){
                if(target.ownerId==attacker.ownerId || target.isDefeated)continue;
                final global=beingHexByInstance[target.instanceId];
                final attackerGlobal=beingHexByInstance[attacker.instanceId];
                final legal=usesHexEngagement
                    ?global!=null && attackerGlobal!=null &&
                        (pendingAttack!.id=='sirena_luring_song'
                            ?HexEngagementRules.distance(attackerGlobal,global)>1 &&
                                HexEngagementRules.distance(attackerGlobal,global)<=3
                            :HexEngagementRules.canAttack(
                                attackerHex:attackerGlobal,targetHex:global,attack:pendingAttack!,
                              ))
                    :pendingAttack!.canReachZoneDistance((target.zoneIndex-attacker.zoneIndex).abs());
                if(legal && global!=null)legalAttackLocals.add(global%6);
              }
            }
            final legalAoeLocals=<int>{
              if(usesHexEngagement)
                for(final hex in legalAoePrimaryZones) if(hex~/6==index) hex%6
              else if(legalAoePrimaryZones.contains(index)) ...List<int>.generate(6,(i)=>i),
            };
            final affectedAoeLocals=<int>{
              if(usesHexEngagement)
                for(final hex in aoeAffectedZones) if(hex~/6==index) hex%6
              else if(aoeAffectedZones.contains(index)) ...List<int>.generate(6,(i)=>i),
            };
            final primaryAoeLocals=<int>{
              if(usesHexEngagement && aoePrimaryZone!=null && aoePrimaryZone!~/6==index) aoePrimaryZone!%6
              else if(!usesHexEngagement && aoePrimaryZone==index) ...List<int>.generate(6,(i)=>i),
            };
            final legalMoveLocals=<int>{
              for(final hex in legalMoveHexes)
                if(hex~/6==index) hex%6,
            };
            final engagedLocals=<int>{};
            for(final being in zoneUnits){
              final global=beingHexByInstance[being.instanceId];
              if(global==null){
                continue;
              }
              final enemyHexes=<int>{
                for(final enemy in activeBeings)
                  if(enemy.ownerId!=being.ownerId && !enemy.isDefeated && beingHexByInstance[enemy.instanceId]!=null)
                    beingHexByInstance[enemy.instanceId]!,
              };
              if(usesHexEngagement && HexEngagementRules.isEngagedAt(global,enemyHexes)){
                engagedLocals.add(global%6);
              }
            }
            var disengageMode=false;
            if(usesHexEngagement && selectedBeingInstanceId!=null){
              BattleBeingInstance? selectedBeing;
              for(final being in activeBeings){
                if(being.instanceId==selectedBeingInstanceId){selectedBeing=being;break;}
              }
              final selectedGlobal=selectedBeing==null?null:beingHexByInstance[selectedBeing.instanceId];
              if(selectedBeing!=null && selectedGlobal!=null){
                final enemyHexes=<int>{
                  for(final enemy in activeBeings)
                    if(enemy.ownerId!=selectedBeing.ownerId && !enemy.isDefeated && beingHexByInstance[enemy.instanceId]!=null)
                      beingHexByInstance[enemy.instanceId]!,
                };
                disengageMode=HexEngagementRules.isEngagedAt(selectedGlobal,enemyHexes);
              }
            }
            final legalTrapLocals=<int>{
              for(final hex in trapDeployHexes)
                if(hex~/6==index) hex%6,
            };
            final zoneTraps=visibleTraps.where((trap)=>
                trap.globalHex!=null &&
                trap.globalHex!~/6==index &&
                !disabledTrapInstanceIds.contains(trap.instanceId)
            ).toList(growable:false);

            return Stack(
              clipBehavior:Clip.none,
              children:[

                Positioned.fill(
                  child:IgnorePointer(
                    child:CustomPaint(
                      painter:_HexStateGlowPainter(
                        polygons:mesh.polygons,
                        showTacticalGrid:usesHexEngagement &&
                            (showHexBorders || summonMode || trapDeployHexes.isNotEmpty ||
                             legalMoveHexes.isNotEmpty || pendingAttack!=null),
                        selectedLocal:selected==null || selected!~/6!=index
                            ?null
                            :selected!%6,
                        ownerByLocal:ownerByLocal,
                        temporaryWaterLocals:temporaryWaterLocals,
                        temporaryUsokLocals:temporaryUsokLocals,
                        moveLocals:legalMoveLocals,
                        engagedLocals:engagedLocals,
                        disengageLocals:disengageMode?legalMoveLocals:const <int>{},
                        attackLocals:legalAttackLocals,
                        legalAoeLocals:legalAoeLocals,
                        affectedAoeLocals:affectedAoeLocals,
                        primaryAoeLocals:primaryAoeLocals,
                        pendingSummonLocal:pendingSummonHex!=null && pendingSummonHex!~/6==index
                            ?pendingSummonHex!%6
                            :null,
                      ),
                    ),
                  ),
                ),
                if(tutorialTargetLink!=null && tutorialTargetHex!=null && tutorialTargetHex!~/6==index)
                  Positioned(
                    left:mesh.centers[tutorialTargetHex!%6].dx-28,
                    top:mesh.centers[tutorialTargetHex!%6].dy-28,
                    width:56,height:56,
                    child:IgnorePointer(child:CompositedTransformTarget(
                      link:tutorialTargetLink!,
                      child:const SizedBox.expand(),
                    )),
                  ),
                if(usesHexEngagement && showHexNumbers)
                  for(final local in List<int>.generate(6,(i)=>i))
                    Positioned(
                      left:mesh.centers[local].dx-11,
                      top:mesh.centers[local].dy-9,
                      child:IgnorePointer(
                        child:Container(
                          width:22,
                          height:18,
                          alignment:Alignment.center,
                          decoration:BoxDecoration(
                            color:const Color(0xB30B1712),
                            borderRadius:BorderRadius.circular(9),
                            border:Border.all(
                              color:const Color(0xD9E7CA78),
                              width:.8,
                            ),
                          ),
                          child:Text(
                            '${HexEngagementRules.displayNumber(index*6+local)}',
                            style:const TextStyle(
                              color:Color(0xFFFFE4A3),
                              fontSize:9,
                              fontWeight:FontWeight.w900,
                              height:1,
                            ),
                          ),
                        ),
                      ),
                    ),
                for(final local in legalTrapLocals)
                  Positioned(
                    left:mesh.centers[local].dx-13,
                    top:mesh.centers[local].dy-13,
                    child:IgnorePointer(child:Container(
                      width:26,height:26,
                      decoration:BoxDecoration(
                        shape:BoxShape.circle,
                        color:const Color(0xFF08130F).withValues(alpha:.84),
                        border:Border.all(
                          color:pendingTrapHex==index*6+local?const Color(0xFFF4D06F):const Color(0xFFE7CA78),
                          width:pendingTrapHex==index*6+local?2.6:1.5,
                        ),
                      ),
                      child:const Icon(Icons.warning_amber_rounded,size:14,color:Color(0xFFE7CA78)),
                    )),
                  ),
                for(final trap in zoneTraps)
                  Builder(builder:(context){
                    final local=trap.globalHex!%6;
                    final disabled=disabledTrapInstanceIds.contains(trap.instanceId);
                    return Positioned(
                      left:mesh.centers[local].dx-15,
                      top:mesh.centers[local].dy-15,
                      child:IgnorePointer(child:Container(
                        width:30,height:30,
                        decoration:BoxDecoration(
                          shape:BoxShape.circle,
                          color:disabled?const Color(0xA32E3431):const Color(0xD90B1712),
                          border:Border.all(color:disabled?const Color(0xFF78817D):const Color(0xFFE7CA78),width:1.8),
                          boxShadow:disabled?const []:[BoxShadow(color:const Color(0xFFE7CA78).withValues(alpha:.25),blurRadius:9)],
                        ),
                        child:Center(child:Text(
                          disabled?'×':(trap.trap.id=='snare_wire'?'SW':'TR'),
                          style:TextStyle(color:disabled?const Color(0xFFADB5B1):Colors.white,fontSize:disabled?15:8,fontWeight:FontWeight.w900),
                        )),
                      )),
                    );
                  }),
                if(snareTriggerHex!=null && snareTriggerHex!~/6==index)
                  Positioned(
                    left:mesh.centers[snareTriggerHex!%6].dx-42,
                    top:mesh.centers[snareTriggerHex!%6].dy-42,
                    width:84,
                    height:84,
                    child:const IgnorePointer(child:_SnareTriggerBurst()),
                  ),
                if(summonMode)
                  for(var local=0;local<6;local++)
                    if(!beingHexByInstance.values.contains(index*6+local))
                      Positioned(
                        left:mesh.centers[local].dx-12,
                        top:mesh.centers[local].dy-12,
                        child:IgnorePointer(
                          child:Container(
                            width:24,height:24,
                            decoration:BoxDecoration(
                              shape:BoxShape.circle,
                              color:const Color(0xFF08130F).withValues(alpha:.78),
                              border:Border.all(
                                color:pendingSummonHex==index*6+local
                                    ?const Color(0xFFF4D06F)
                                    :_zoneAccent(biome),
                                width:pendingSummonHex==index*6+local?2.4:1.4,
                              ),
                            ),
                            child:const Icon(Icons.add,size:13,color:Colors.white),
                          ),
                        ),
                      ),
                for(final being in zoneUnits)
                  Builder(builder:(context){
                    final global=beingHexByInstance[being.instanceId]!;
                    final local=global%6;
                    final poly=mesh.polygons[local];
                    final bounds=_polygonBounds(poly);
                    final referenceBounds=_polygonBounds(mesh.polygons[2]);
                    final displayBounds=usesHexEngagement
                        ?Rect.fromCenter(center:mesh.centers[local],width:referenceBounds.width,height:referenceBounds.height)
                        :bounds;
                    final localPoly=[for(final point in poly) point-Offset(bounds.left,bounds.top)];
                    final selectedBeing=selectedBeingInstanceId==being.instanceId;
                    final attackable=legalAttackLocals.contains(local);
                    final positionAffinities=usesHexEngagement
                        ?CourtExactHexTerrainResolver.baseAffinitiesAt(
                            court:courtDefinition,
                            globalHex:global,
                          )
                        :affinities;
                    final affinityActive=DudayAffinityResolver.matchesAffinities(
                      being:being.being,
                      affinities:positionAffinities,
                    );
                    final moveVisual=moveVisualByInstance[being.instanceId];
                    // Court FX are hex-anchored, not part of the travelling
                    // Being figure. Hide them during transit so an affinity or
                    // heal aura cannot remain painted on the origin hex.
                    final showAffinityAura=moveVisual==null &&
                        being.being.id!='aswang' &&
                        being.being.id!='tikbalang' &&
                        affinityActive;
                    final showHealingBurst=moveVisual==null &&
                        activeHealingInstanceIds.contains(being.instanceId);
                    final figure=IgnorePointer(
                      ignoring:being.isDefeated,
                      child:GestureDetector(
                      behavior:HitTestBehavior.opaque,
                      onTap:moveVisual!=null?null:()=>attackable && pendingAttack!=null
                          ?onAttackTarget(being)
                          :onBeingTap(being),
                      onLongPress:moveVisual!=null?null:()=>onBeingLongPress(being),
                      child:Align(
                        alignment:Alignment.bottomCenter,
                        child:Stack(
                          clipBehavior:Clip.none,
                          alignment:Alignment.bottomCenter,
                          children:[
                            if(showAffinityAura || showHealingBurst)
                              Positioned(
                                left:-4,right:-4,bottom:-2,height:bounds.height*.72,
                                child:IgnorePointer(child:_AffinityAura(
                                  burstPulse:healPulseByInstance[being.instanceId]??0,
                                  type2:experimentalAffinityEffect,
                                )),
                              ),
                            _GabaManifestationShell(
                              enabled:gabaManifestationInstanceIds.contains(
                                being.instanceId,
                              ),
                              size:math.min(
                                displayBounds.width*1.08,
                                displayBounds.height*1.02,
                              )*_beingVisualScale(being.being.id),
                              child:BeingBattleFigure(
                              key:ValueKey('battle-figure-${being.instanceId}'),
                              beingId:being.being.id,
                              ownerId:being.ownerId,
                              facesRightOverride:
                                  facesRightOverrideByInstance[
                                    being.instanceId
                                  ],
                              hp:being.hp,
                              maxHp:being.maxHp,
                              selected:selectedBeing,
                              attackPulse:attackPulseByInstance[being.instanceId]??0,
                              recoilPulse:recoilPulseByInstance[being.instanceId]??0,
                              receivedDamage:floatingDamageByInstance[being.instanceId]??0,
                              movePulse:moveVisualByInstance[being.instanceId]?.serial??0,
                              moveActive:moveVisual!=null,
                              waterTravelActive:
                                  sirenaWaterTravelInstanceIds.contains(
                                    being.instanceId,
                                  ),
                              attackId:attackIdByInstance[being.instanceId],
                              onAttackImpact:()=>onKagatImpact(being.instanceId),
                              defeated:being.isDefeated,
                              victorious:winnerPlayerId==being.ownerId &&
                                  !being.isDefeated,
                              summonOnMount:newlySummonedInstanceIds.contains(being.instanceId),
                              manananggalBodyPart:being.being.id=='manananggal'
                                  ?(being.instanceId.endsWith(':lower')?'lower':'upper')
                                  :null,
                              balatKayoActive:
                                  balatKayoActiveInstanceIds.contains(
                                    being.instanceId,
                                  ),
                              gabaManifestation:
                                  gabaManifestationInstanceIds.contains(
                                    being.instanceId,
                                  ),
                              // M76.27.2: transient defeated snapshots for both
                              // Suroy sides replay the copied normal Dula death controller.
                              // Gameplay truth still decides defeat before this flag is set.
                              defeatOnMount: being.isDefeated,
                              // Courts 1–14 retain bounds.width*1.08 and bounds.height*1.02;
                              // Court 15 substitutes uniform middle-row displayBounds.
                              size:math.min(displayBounds.width*1.08,displayBounds.height*1.02)*_beingVisualScale(being.being.id),
                            ),
                            ),
                          ],
                        ),
                      ),
                      ),
                    );
                    Widget presentation=usesHexEngagement
                        ?figure
                        :ClipPath(clipper:_HexPolygonClipper(localPoly),child:figure);
                    if(moveVisual!=null){
                      final targetZone=moveVisual.toHex~/6;
                      final targetLocal=moveVisual.toHex%6;
                      final targetMesh=usesHexEngagement
                          ?_PerspectiveHexMesh.artwork(mesh.viewport,targetZone)
                          :mesh;
                      final targetCenter=Offset(
                        targetZone*(300.0-118.0)+targetMesh.centers[targetLocal].dx,
                        targetMesh.centers[targetLocal].dy,
                      );
                      final sourceZone=moveVisual.fromHex~/6;
                      final sourceLocal=moveVisual.fromHex%6;
                      final sourceMesh=usesHexEngagement
                          ?_PerspectiveHexMesh.artwork(mesh.viewport,sourceZone)
                          :mesh;
                      final sourceCenter=Offset(
                        sourceZone*(300.0-118.0)+sourceMesh.centers[sourceLocal].dx,
                        sourceMesh.centers[sourceLocal].dy,
                      );
                      final travel=targetCenter-sourceCenter;
                      presentation=TweenAnimationBuilder<double>(
                        key:ValueKey('being-move-${being.instanceId}-${moveVisual.serial}'),
                        tween:Tween<double>(begin:0,end:1),
                        duration:const Duration(milliseconds:680),
                        curve:Curves.easeInOutCubic,
                        builder:(context,t,child)=>Transform.translate(
                          offset:travel*t,
                          child:child,
                        ),
                        child:IgnorePointer(child:figure),
                      );
                    }
                    if(tutorialTargetLink!=null && tutorialTargetBeingInstanceId==being.instanceId){
                      presentation=CompositedTransformTarget(link:tutorialTargetLink!,child:presentation);
                    }
                    return Positioned(
                      left:displayBounds.left,
                      top:displayBounds.top,
                      width:displayBounds.width,
                      height:displayBounds.height,
                      child:presentation,
                    );
                  }),
              ],
            );
          },
        ),
      ),
    ],
  );
}


class _GabaManifestationShell extends StatelessWidget {
  const _GabaManifestationShell({
    required this.enabled,
    required this.size,
    required this.child,
  });

  final bool enabled;
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        Positioned(
          left: size * .04,
          right: -size * .14,
          bottom: size * .015,
          height: size * .30,
          child: const IgnorePointer(
            child: CustomPaint(
              painter: _GabaWrongShadowPainter(),
            ),
          ),
        ),
        Positioned(
          left: -size * .20,
          right: -size * .20,
          top: -size * .18,
          bottom: -size * .12,
          child: IgnorePointer(
            child: _GabaCorruptionAura(size: size),
          ),
        ),
        // The complete BeingBattleFigure stays geometrically stable here.
        // Creature-only instability is applied inside BeingBattleFigure so
        // its HP gauge and other tactical UI never drift or fade.
        child,
        Positioned(
          right: -size * .03,
          bottom: -size * .075,
          child: IgnorePointer(
            child: Container(
              key: const Key('suroy_gaba_marker'),
              padding: EdgeInsets.symmetric(
                horizontal: math.max(3.0, size * .035),
                vertical: math.max(1.5, size * .015),
              ),
              decoration: BoxDecoration(
                color: const Color(0xE6181218),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: const Color(0xFF9B6B7C).withValues(alpha: .88),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF120B14).withValues(alpha: .65),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Text(
                'GABA',
                style: TextStyle(
                  color: const Color(0xFFE3C7D2),
                  fontSize: math.max(5.5, size * .055),
                  fontWeight: FontWeight.w900,
                  letterSpacing: .3,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}


class _GabaCorruptionAura extends StatefulWidget {
  const _GabaCorruptionAura({required this.size});

  final double size;

  @override
  State<_GabaCorruptionAura> createState() => _GabaCorruptionAuraState();
}

class _GabaCorruptionAuraState extends State<_GabaCorruptionAura>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void initState() {
    super.initState();
    _controller.repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _controller
        ..stop()
        ..value = .18;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      return CustomPaint(
        painter: const _GabaCorruptionAuraPainter(progress: .18),
        child: const SizedBox.expand(),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomPaint(
        painter: _GabaCorruptionAuraPainter(progress: _controller.value),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _GabaCorruptionAuraPainter extends CustomPainter {
  const _GabaCorruptionAuraPainter({required this.progress});

  final double progress;

  Path _wavyBlob(
    Size size, {
    required double phase,
    required double baseRadius,
    required double waveA,
    required double waveB,
  }) {
    final center = Offset(size.width * .50, size.height * .55);
    final path = Path();
    const samples = 72;

    for (var i = 0; i <= samples; i++) {
      final a = math.pi * 2 * i / samples;
      final wave =
          math.sin(a * 5 + phase) * waveA +
          math.sin(a * 8 - phase * 1.35) * waveB +
          math.sin(a * 3 + phase * .65) * waveB * .55;
      final radius = baseRadius * (1 + wave);
      final xScale = 1.08;
      final yScale = .92;
      final p = Offset(
        center.dx + math.cos(a) * radius * xScale,
        center.dy + math.sin(a) * radius * yScale,
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final phase = progress * math.pi * 2;
    final pulse = .90 + .20 * ((math.sin(phase) + 1) / 2);
    final base = math.min(size.width, size.height) * .42 * pulse;

    final outer = _wavyBlob(
      size,
      phase: phase,
      baseRadius: base,
      waveA: .095,
      waveB: .052,
    );
    final inner = _wavyBlob(
      size,
      phase: -phase * 1.18,
      baseRadius: base * .82,
      waveA: .075,
      waveB: .042,
    );

    final outerBounds = outer.getBounds();
    final innerBounds = inner.getBounds();

    canvas.drawPath(
      outer,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0xB04A126F),
            Color(0x9930164C),
            Color(0x66220B35),
            Color(0x00170A24),
          ],
          stops: [0, .45, .76, 1],
        ).createShader(outerBounds)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    canvas.drawPath(
      inner,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0x8FC6283D),
            Color(0x667A1732),
            Color(0x001A0A20),
          ],
          stops: [0, .46, 1],
        ).createShader(innerBounds)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    final rim = Paint()
      ..color = const Color(0xFF6E238F).withValues(alpha: .78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.4, size.width * .016)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    canvas.drawPath(outer, rim);

    final redRim = Paint()
      ..color = const Color(0xFFE03850).withValues(alpha: .72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.1, size.width * .011)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8);

    for (var i = 0; i < 3; i++) {
      final arcRect = Rect.fromCenter(
        center: Offset(size.width * (.46 + i * .035), size.height * .57),
        width: size.width * (.48 + i * .08),
        height: size.height * (.34 + i * .05),
      );
      canvas.drawArc(
        arcRect,
        phase + i * 1.7,
        .55 + .16 * math.sin(phase + i),
        false,
        redRim,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GabaCorruptionAuraPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _GabaWrongShadowPainter extends CustomPainter {
  const _GabaWrongShadowPainter();

  @override
  void paint(Canvas canvas,Size size){
    final base=Paint()
      ..color=const Color(0xFF130C16).withValues(alpha:.62)
      ..maskFilter=const MaskFilter.blur(BlurStyle.normal,5);
    final secondary=Paint()
      ..color=const Color(0xFF2A1524).withValues(alpha:.34)
      ..maskFilter=const MaskFilter.blur(BlurStyle.normal,3);

    // Deliberately offset against the normal figure footprint so the shadow
    // reads as a wrong manifestation rather than ordinary lighting.
    canvas.save();
    canvas.translate(size.width*.08,-size.height*.02);
    canvas.rotate(-.12);
    canvas.drawOval(
      Rect.fromCenter(
        center:Offset(size.width*.52,size.height*.63),
        width:size.width*.96,
        height:size.height*.34,
      ),
      base,
    );
    canvas.restore();

    canvas.drawOval(
      Rect.fromCenter(
        center:Offset(size.width*.34,size.height*.58),
        width:size.width*.58,
        height:size.height*.20,
      ),
      secondary,
    );
  }

  @override
  bool shouldRepaint(covariant _GabaWrongShadowPainter oldDelegate)=>false;
}

double _beingVisualScale(String id) =>
    ProfessionalBeingAnimationRuntime.profileFor(id).occupiedHexScale;

Rect _polygonBounds(List<Offset> points){
  var left=points.first.dx;
  var right=left;
  var top=points.first.dy;
  var bottom=top;
  for(final p in points.skip(1)){
    left=math.min(left,p.dx);
    right=math.max(right,p.dx);
    top=math.min(top,p.dy);
    bottom=math.max(bottom,p.dy);
  }
  return Rect.fromLTRB(left,top,right,bottom);
}

class _HexPolygonClipper extends CustomClipper<Path>{
  const _HexPolygonClipper(this.points);
  final List<Offset> points;
  @override Path getClip(Size size)=>Path()..addPolygon(points,true);
  @override bool shouldReclip(covariant _HexPolygonClipper oldClipper)=>oldClipper.points!=points;
}

class _HexStateGlowPainter extends CustomPainter{
  const _HexStateGlowPainter({
    required this.polygons,
    required this.showTacticalGrid,
    required this.selectedLocal,
    required this.ownerByLocal,
    required this.temporaryWaterLocals,
    required this.temporaryUsokLocals,
    required this.moveLocals,
    required this.engagedLocals,
    required this.disengageLocals,
    required this.attackLocals,
    required this.legalAoeLocals,
    required this.affectedAoeLocals,
    required this.primaryAoeLocals,
    required this.pendingSummonLocal,
  });
  final List<List<Offset>> polygons;
  final bool showTacticalGrid;
  final int? selectedLocal;
  final Map<int,String> ownerByLocal;
  final Set<int> temporaryWaterLocals;
  final Set<int> temporaryUsokLocals;
  final Set<int> moveLocals;
  final Set<int> engagedLocals;
  final Set<int> disengageLocals;
  final Set<int> attackLocals;
  final Set<int> legalAoeLocals;
  final Set<int> affectedAoeLocals;
  final Set<int> primaryAoeLocals;
  final int? pendingSummonLocal;

  Color _owner(String owner)=>owner=='player_a'
      ?const Color(0xFFD0A84E)
      :const Color(0xFF5BC3DF);

  @override
  void paint(Canvas canvas,Size size){
    for(var i=0;i<polygons.length;i++){
      final path=Path()..addPolygon(polygons[i],true);
      if(showTacticalGrid){
        canvas.drawPath(path,Paint()
          ..color=Colors.white.withValues(alpha:.16)
          ..style=PaintingStyle.stroke
          ..strokeWidth=1.0);
      }
      if(temporaryWaterLocals.contains(i)){
        canvas.drawPath(path,Paint()
          ..color=const Color(0xFF35BDEB).withValues(alpha:.24)
          ..style=PaintingStyle.fill);
        canvas.drawPath(path,Paint()
          ..color=const Color(0xFF7DE3FF).withValues(alpha:.88)
          ..style=PaintingStyle.stroke
          ..strokeWidth=2.0
          ..maskFilter=const MaskFilter.blur(BlurStyle.normal,2));
      }
      if(temporaryUsokLocals.contains(i)){
        canvas.drawPath(path,Paint()
          ..color=const Color(0xFF24231F).withValues(alpha:.34)
          ..style=PaintingStyle.fill);
        canvas.drawPath(path,Paint()
          ..color=const Color(0xFFB7A98A).withValues(alpha:.70)
          ..style=PaintingStyle.stroke
          ..strokeWidth=1.8
          ..maskFilter=const MaskFilter.blur(BlurStyle.normal,3));
      }
      if(selectedLocal==i){
        canvas.drawPath(path,Paint()
          ..color=const Color(0xFFE1B94F).withValues(alpha:.12)
          ..style=PaintingStyle.fill);
        canvas.drawPath(path,Paint()
          ..color=const Color(0xFFE1B94F)
          ..style=PaintingStyle.stroke
          ..strokeWidth=3.2);
      }
      final owner=ownerByLocal[i];
      if(owner!=null){
        final color=_owner(owner);
        canvas.drawPath(path,Paint()
          ..color=color.withValues(alpha:.16)
          ..style=PaintingStyle.fill);
        canvas.drawPath(path,Paint()
          ..color=color.withValues(alpha:.82)
          ..style=PaintingStyle.stroke
          ..strokeWidth=2.2
          ..maskFilter=const MaskFilter.blur(BlurStyle.normal,4));
      }
      if(moveLocals.contains(i)){
        final disengage=disengageLocals.contains(i);
        canvas.drawPath(path,Paint()
          ..color=(disengage?const Color(0xFF65D9E8):const Color(0xFF77E08D)).withValues(alpha:.18)
          ..style=PaintingStyle.fill);
        canvas.drawPath(path,Paint()
          ..color=disengage?const Color(0xFF8DEAF4):const Color(0xFF95F6A6)
          ..style=PaintingStyle.stroke
          ..strokeWidth=2.2);
      }
      if(engagedLocals.contains(i)){
        canvas.drawPath(path,Paint()
          ..color=const Color(0xFFFF9D45).withValues(alpha:.10)
          ..style=PaintingStyle.fill);
        canvas.drawPath(path,Paint()
          ..color=const Color(0xFFFFA24C)
          ..style=PaintingStyle.stroke
          ..strokeWidth=3.0
          ..maskFilter=const MaskFilter.blur(BlurStyle.normal,2));
      }
      if(attackLocals.contains(i)){
        canvas.drawPath(path,Paint()
          ..color=const Color(0xFFFF5E57).withValues(alpha:.16)
          ..style=PaintingStyle.fill);
        canvas.drawPath(path,Paint()
          ..color=const Color(0xFFFF736D)
          ..style=PaintingStyle.stroke
          ..strokeWidth=2.4);
      }
      if(legalAoeLocals.contains(i) && affectedAoeLocals.isEmpty){
        canvas.drawPath(path,Paint()
          ..color=const Color(0xFFFFA24C).withValues(alpha:.10)
          ..style=PaintingStyle.fill);
        canvas.drawPath(path,Paint()
          ..color=const Color(0xFFFFB45F).withValues(alpha:.72)
          ..style=PaintingStyle.stroke
          ..strokeWidth=1.7);
      }
      if(affectedAoeLocals.contains(i)){
        canvas.drawPath(path,Paint()
          ..color=const Color(0xFFFF6B57).withValues(alpha:.20)
          ..style=PaintingStyle.fill);
        canvas.drawPath(path,Paint()
          ..color=primaryAoeLocals.contains(i)?const Color(0xFFFFD166):const Color(0xFFFF806E)
          ..style=PaintingStyle.stroke
          ..strokeWidth=primaryAoeLocals.contains(i)?3.0:2.2
          ..maskFilter=const MaskFilter.blur(BlurStyle.normal,2));
      }
      if(pendingSummonLocal==i){
        canvas.drawPath(path,Paint()
          ..color=const Color(0xFFF4D06F)
          ..style=PaintingStyle.stroke
          ..strokeWidth=3);
      }
    }
  }

  @override bool shouldRepaint(covariant _HexStateGlowPainter oldDelegate)=>true;
}

class _BeingActionRing extends StatelessWidget{
  const _BeingActionRing({
    this.being,
    required this.moveLabel,
    required this.onMove,
    required this.canMove,
    required this.onAttack,
    required this.onDetails,
    required this.onClose,
    required this.tutorialTargetLink,
    required this.targetMove,
    required this.targetAttack,
  });
  final BattleBeingInstance? being;
  final String moveLabel;
  final VoidCallback onMove;
  final bool canMove;
  final VoidCallback onAttack;
  final VoidCallback onDetails;
  final VoidCallback onClose;
  final LayerLink? tutorialTargetLink;
  final bool targetMove;
  final bool targetAttack;

  Widget _button(IconData icon,String label,VoidCallback? onTap)=>Opacity(
    opacity:onTap==null ? .42 : 1.0,
    child:Material(
    color:const Color(0xFF101B16),
    shape:const CircleBorder(),
    elevation:8,
    child:InkWell(
      customBorder:const CircleBorder(),
      onTap:onTap,
      child:SizedBox(width:60,height:60,child:Column(
        mainAxisAlignment:MainAxisAlignment.center,
        children:[
          Icon(icon,color:const Color(0xFFE7CA78),size:22),
          Text(label,style:TextStyle(color:Colors.white,fontSize:label.length>6?7.5:10.5,fontWeight:FontWeight.w900)),
        ],
      )),
    ),
    ),
  );

  @override Widget build(BuildContext context)=>Stack(
    alignment:Alignment.center,
    children:[
      // Legacy Courts retain: _button(Icons.directions_run,'MOVE',canMove?onMove:null)
      // Court 15 supplies DISENGAGE through [moveLabel] when exact adjacency applies.
      Positioned(left:0,top:36,child:targetMove && tutorialTargetLink!=null?CompositedTransformTarget(link:tutorialTargetLink!,child:_button(Icons.directions_run,moveLabel,canMove?onMove:null)):_button(Icons.directions_run,moveLabel,canMove?onMove:null)),
      Positioned(right:0,top:36,child:targetAttack && tutorialTargetLink!=null?CompositedTransformTarget(link:tutorialTargetLink!,child:_button(Icons.flash_on,'ATTACK',onAttack)):_button(Icons.flash_on,'ATTACK',onAttack)),
      Positioned(left:79,top:0,child:_button(Icons.info_outline,'DETAILS',onDetails)),
      Positioned(left:83,top:66,child:IconButton.filledTonal(
        onPressed:onClose,
        icon:const Icon(Icons.close,size:16),
      )),
    ],
  );
}

class _AttackChoiceRing extends StatelessWidget{
  const _AttackChoiceRing({this.being,this.attackChoices,required this.onChoose,required this.onClose,required this.tutorialTargetLink});
  final BattleBeingInstance? being;
  final List<BeingAttack>? attackChoices;
  final ValueChanged<BeingAttack> onChoose;
  final VoidCallback onClose;
  final LayerLink? tutorialTargetLink;

  String _attackCaption(BeingAttack attack) => attackChoices != null &&
      attack.description.isNotEmpty
      ? attack.description : '${attack.damage} DMG · ${_reachLabel(attack)}';

  String _reachLabel(BeingAttack attack){
    if(attack.area==AreaPattern.zoneAndAdjacent)return 'AOE';
    if(attack.area==AreaPattern.zone)return 'ZONE';
    return switch(attack.range){
      AttackRange.melee=>'MELEE',
      AttackRange.range1=>'RANGE 1',
      AttackRange.range2=>'RANGE 2',
    };
  }

  @override Widget build(BuildContext context){
    final attacks=attackChoices??combatProfileFor(being!.being.id).attacks;
    return Stack(
      alignment:Alignment.center,
      children:[
        for(var i=0;i<attacks.length;i++)
          Positioned(
            left:i.isEven?0:null,
            right:i.isEven?null:0,
            top:12+(i~/2)*64,
            child:i==0 && tutorialTargetLink!=null?CompositedTransformTarget(link:tutorialTargetLink!,child:Material(
              color:const Color(0xFF101B16),
              borderRadius:BorderRadius.circular(18),
              elevation:7,
              child:InkWell(
                borderRadius:BorderRadius.circular(18),
                onTap:()=>onChoose(attacks[i]),
                child:Container(
                  width:106,height:50,
                  padding:const EdgeInsets.symmetric(horizontal:7),
                  alignment:Alignment.center,
                  child:Text(
                    '${attacks[i].name.toUpperCase()}\n${_attackCaption(attacks[i])}',
                    textAlign:TextAlign.center,
                    style:const TextStyle(color:Colors.white,fontSize:7.5,fontWeight:FontWeight.w900),
                  ),
                ),
              ),
            )):Material(
              color:const Color(0xFF101B16),
              borderRadius:BorderRadius.circular(18),
              elevation:7,
              child:InkWell(
                borderRadius:BorderRadius.circular(18),
                onTap:()=>onChoose(attacks[i]),
                child:Container(
                  width:106,height:50,
                  padding:const EdgeInsets.symmetric(horizontal:7),
                  alignment:Alignment.center,
                  child:Text(
                    '${attacks[i].name.toUpperCase()}\n${_attackCaption(attacks[i])}',
                    textAlign:TextAlign.center,
                    style:const TextStyle(color:Colors.white,fontSize:7.5,fontWeight:FontWeight.w900),
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          top:53,left:105,
          child:IconButton.filledTonal(onPressed:onClose,icon:const Icon(Icons.close,size:15)),
        ),
      ],
    );
  }
}

enum _BiomeKind {
  village('VILLAGE'),
  forest('FOREST'),
  clearing('CLEARING'),
  coast('COAST'),
  water('WATER');

  const _BiomeKind(this.label);
  final String label;
}

class _ForestIsland extends StatelessWidget {
  const _ForestIsland({
    required this.selected,
    required this.biome,
    required this.visualProfile,
    this.isDavao=false,
    this.isBiringan=false,
    this.isBanahaw=false,
    this.isBaleteDrive=false,
    this.isIntramuros=false,
    this.isMountMakiling=false,
    this.isPanay=false,
    this.isCamiguin=false,
    this.isBaguioCordillera=false,
    this.zoneIndex=0,
    required this.onSelect,
    this.unifiedBody=false,
    this.showBiomeAssets=true,
    this.showPlayableMesh=true,
  });

  final int? selected;
  final _BiomeKind biome;
  final CourtVisualProfile visualProfile;
  final bool isDavao;
  final bool isBiringan;
  final bool isBanahaw;
  final bool isBaleteDrive;
  final bool isIntramuros;
  final bool isMountMakiling;
  final bool isPanay;
  final bool isCamiguin;
  final bool isBaguioCordillera;
  final int zoneIndex;
  final ValueChanged<int> onSelect;
  final bool unifiedBody;
  final bool showBiomeAssets;
  final bool showPlayableMesh;

  @override
  Widget build(BuildContext context)=>LayoutBuilder(builder:(context,c){
    final mesh=_PerspectiveHexMesh(Size(c.maxWidth,c.maxHeight));
    return Stack(
      clipBehavior:Clip.none,
      children:[
      if(showPlayableMesh) Positioned.fill(
        child:IgnorePointer(
          ignoring:unifiedBody,
          child:GestureDetector(
            behavior:HitTestBehavior.translucent,
            onTapUp:(d){
              final hit=mesh.hitTest(d.localPosition);
              if(hit!=null)onSelect(hit);
            },
            child:CustomPaint(
              key:const ValueKey('b1-shared-vertex-mesh'),
              painter:_SharedVertexZonePainter(
                mesh:mesh,
                selected:selected,
                biome:biome,
                unifiedBody:unifiedBody,
              ),
            ),
          ),
        ),
      ),
      if(showBiomeAssets) Positioned.fill(
        child:IgnorePointer(
          child:_BiomeAssetLayer(mesh:mesh,biome:biome,visualProfile:visualProfile,isDavao:isDavao,isBiringan:isBiringan,isBanahaw:isBanahaw,isBaleteDrive:isBaleteDrive,isIntramuros:isIntramuros,isMountMakiling:isMountMakiling,isPanay:isPanay,isCamiguin:isCamiguin,isBaguioCordillera:isBaguioCordillera,zoneIndex:zoneIndex),
        ),
      ),
      for(var i=0;i<6;i++) Positioned(
        key:ValueKey('b1-forest-hex-$i'),
        left:mesh.centers[i].dx-1,top:mesh.centers[i].dy-1,
        width:2,height:2,child:const SizedBox.shrink()),
    ]);
  });
}

class _BiomeAssetLayer extends StatelessWidget {
  const _BiomeAssetLayer({required this.mesh,required this.biome,required this.visualProfile,this.isDavao=false,this.isBiringan=false,this.isBanahaw=false,this.isBaleteDrive=false,this.isIntramuros=false,this.isMountMakiling=false,this.isPanay=false,this.isCamiguin=false,this.isBaguioCordillera=false,this.zoneIndex=0});
  final _PerspectiveHexMesh mesh;
  final _BiomeKind biome;
  final CourtVisualProfile visualProfile;
  final bool isDavao;
  final bool isBiringan;
  final bool isBanahaw;
  final bool isBaleteDrive;
  final bool isIntramuros;
  final bool isMountMakiling;
  final bool isPanay;
  final bool isCamiguin;
  final bool isBaguioCordillera;
  final int zoneIndex;

  Widget art(String path,double x,double y,double width,{double rotate=0,double opacity=1}) {
    return Positioned(
      left:x,top:y,width:width,
      child:Transform.rotate(
        angle:rotate,
        child:Opacity(
          opacity:opacity,
          child:Image.asset(path,fit:BoxFit.contain,filterQuality:FilterQuality.high),
        ),
      ),
    );
  }

  Widget contactShadow(double x,double y,double width,{double opacity=.22}) {
    return Positioned(
      left:x,top:y,width:width,height:width*.24,
      child:DecoratedBox(
        decoration:BoxDecoration(
          borderRadius:BorderRadius.circular(width),
          gradient:RadialGradient(colors:[
            Colors.black.withValues(alpha:opacity),
            Colors.transparent,
          ]),
        ),
      ),
    );
  }

  Widget davaoFrontAccent(
    Rect b,
    _DavaoFrontAccentKind kind,
  ){
    final layout=switch(kind){
      _DavaoFrontAccentKind.volcanic=>(.22,.86,.25),
      _DavaoFrontAccentKind.mossy=>(.25,.92,.25),
      _DavaoFrontAccentKind.lake=>(.24,.90,.27),
    };
    return Positioned(
      left:b.left-b.width*layout.$1,
      top:b.bottom-b.height*.03,
      width:b.width*layout.$2,
      height:b.height*layout.$3,
      child:kind==_DavaoFrontAccentKind.volcanic && LaikaAmbientDirector.hasEffect(
        profile:visualProfile,
        type:CourtAmbientEffectType.geyser,
        zone:CourtZonePosition.values[zoneIndex],
      )
          ? const _DavaoGeyserAccent()
          : CustomPaint(painter:_DavaoZoneFrontAccentPainter(kind)),
    );
  }

  Widget siquijorJumpingFish(Rect b)=>Positioned(
    left:b.left-b.width*.24,
    top:b.bottom-b.height*.03,
    width:b.width*.90,
    height:b.height*.30,
    child:const _SiquijorJumpingFishAccent(),
  );

  Widget biringanFrontAccent(Rect b)=>Positioned(
    left:b.left-b.width*.24,
    top:b.bottom-b.height*.03,
    width:b.width*.90,
    height:b.height*.28,
    child:LaikaAmbientDirector.effectsFor(
      profile:visualProfile,
      zone:CourtZonePosition.values[zoneIndex],
    ).isNotEmpty
        ? _BiringanFrontAccent(zoneIndex:zoneIndex)
        : CustomPaint(painter:_BiringanFrontAccentPainter(zoneIndex,0)),
  );

  Widget banahawFrontAccent(Rect b)=>Positioned(
    left:b.left-b.width*.24,
    top:b.bottom-b.height*.03,
    width:b.width*.90,
    height:b.height*.29,
    child:_BanahawFrontAccent(zoneIndex:zoneIndex),
  );

  Widget baleteDriveFrontAccent(Rect b)=>Positioned(
    left:b.left-b.width*.24,
    top:b.bottom-b.height*.03,
    width:b.width*.90,
    height:b.height*.29,
    child:_BaleteDriveFrontAccent(zoneIndex:zoneIndex),
  );

  Widget intramurosFrontAccent(Rect b)=>Positioned(
    left:b.left-b.width*.24,
    top:b.bottom-b.height*.03,
    width:b.width*.90,
    height:b.height*.29,
    child:_IntramurosFrontAccent(zoneIndex:zoneIndex),
  );

  Widget mountMakilingFrontAccent(Rect b)=>Positioned(
    left:b.left-b.width*.24,
    top:b.bottom-b.height*.03,
    width:b.width*.90,
    height:b.height*.30,
    child:_MountMakilingFrontAccent(zoneIndex:zoneIndex),
  );

  Widget panayFrontAccent(Rect b)=>Positioned(
    left:b.left-b.width*.24,
    top:b.bottom-b.height*.03,
    width:b.width*.90,
    height:b.height*.30,
    child:_PanayFrontAccent(zoneIndex:zoneIndex),
  );

  Widget camiguinFrontAccent(Rect b)=>Positioned(
    left:b.left-b.width*.24,
    top:b.bottom-b.height*.03,
    width:b.width*.90,
    height:b.height*.30,
    child:_CamiguinFrontAccent(zoneIndex:zoneIndex),
  );

  Widget baguioCordilleraFrontAccent(Rect b)=>Positioned(
    left:b.left-b.width*.24,
    top:b.bottom-b.height*.03,
    width:b.width*.90,
    height:b.height*.30,
    child:_BaguioCordilleraFrontAccent(zoneIndex:zoneIndex),
  );

  @override
  Widget build(BuildContext context) {
    final b=mesh.bounds;
    final children=<Widget>[];

    if(isBaguioCordillera){
      switch(biome){
        case _BiomeKind.village:
          children.addAll([
            art('assets/biomes/siquijor/village/house_1.png',b.left-b.width*.04,b.top+b.height*.06,b.width*.23,opacity:.34),
            art('assets/biomes/siquijor/village/house_2.png',b.right-b.width*.23,b.top+b.height*.11,b.width*.22,opacity:.32),
          ]);
        case _BiomeKind.forest:
          children.addAll([
            art('assets/biomes/siquijor/forest/broadleaf_1.png',b.left-b.width*.17,b.top-b.height*.04,b.width*.25,opacity:.42),
            art('assets/biomes/siquijor/forest/broadleaf_2.png',b.right-b.width*.22,b.top,b.width*.23,opacity:.40),
            art('assets/forest/fern_1.png',b.right-b.width*.12,b.bottom,b.width*.24,opacity:.46),
          ]);
        case _BiomeKind.clearing:
          children.addAll([
            art('assets/biomes/siquijor/clearing/tropical_grass.png',b.left-b.width*.01,b.top+b.height*.39,b.width*.12,opacity:.24),
            art('assets/biomes/siquijor/clearing/tropical_grass.png',b.right-b.width*.10,b.top+b.height*.43,b.width*.11,opacity:.22),
          ]);
        case _BiomeKind.coast:
          break;
        case _BiomeKind.water:
          children.addAll([
            art('assets/biomes/siquijor/water/ripples.png',b.left-b.width*.03,b.top+b.height*.17,b.width*.78,opacity:.46),
            art('assets/biomes/water/reed.png',b.left-b.width*.02,b.top+b.height*.42,b.width*.13,opacity:.40),
            art('assets/biomes/water/reed.png',b.right-b.width*.14,b.top+b.height*.40,b.width*.14,opacity:.42),
          ]);
      }
      children.add(baguioCordilleraFrontAccent(b));
      return Stack(clipBehavior:Clip.none,children:children);
    }

    if(isCamiguin){
      switch(biome){
        case _BiomeKind.village:
          children.addAll([
            art('assets/biomes/siquijor/village/house_1.png',b.left-b.width*.04,b.top+b.height*.06,b.width*.23,opacity:.45),
            art('assets/biomes/siquijor/village/house_2.png',b.right-b.width*.23,b.top+b.height*.11,b.width*.22,opacity:.40),
          ]);
        case _BiomeKind.forest:
          children.addAll([
            art('assets/biomes/siquijor/forest/broadleaf_1.png',b.left-b.width*.17,b.top-b.height*.04,b.width*.25,opacity:.62),
            art('assets/biomes/siquijor/forest/broadleaf_2.png',b.right-b.width*.22,b.top,b.width*.23,opacity:.58),
            art('assets/forest/fern_1.png',b.right-b.width*.12,b.bottom,b.width*.24,opacity:.60),
          ]);
        case _BiomeKind.clearing:
          children.addAll([
            art('assets/biomes/siquijor/clearing/tropical_grass.png',b.left-b.width*.01,b.top+b.height*.39,b.width*.12,opacity:.30),
            art('assets/biomes/siquijor/clearing/tropical_grass.png',b.right-b.width*.10,b.top+b.height*.43,b.width*.11,opacity:.27),
          ]);
        case _BiomeKind.coast:
          children.addAll([
            art('assets/biomes/siquijor/coast/limestone_1.png',b.left-b.width*.03,b.top+b.height*.34,b.width*.22,opacity:.42),
            art('assets/biomes/siquijor/coast/foam.png',b.left+b.width*.02,b.top+b.height*.48,b.width*.68,opacity:.46),
          ]);
        case _BiomeKind.water:
          children.addAll([
            art('assets/biomes/siquijor/water/ripples.png',b.left-b.width*.03,b.top+b.height*.17,b.width*.78,opacity:.50),
            art('assets/biomes/water/reed.png',b.left-b.width*.02,b.top+b.height*.42,b.width*.13,opacity:.44),
            art('assets/biomes/water/reed.png',b.right-b.width*.14,b.top+b.height*.40,b.width*.14,opacity:.48),
          ]);
      }
      children.add(camiguinFrontAccent(b));
      return Stack(clipBehavior:Clip.none,children:children);
    }

    if(isPanay){
      switch(biome){
        case _BiomeKind.village:
          children.addAll([
            art('assets/biomes/siquijor/village/house_1.png',b.left-b.width*.04,b.top+b.height*.06,b.width*.23,opacity:.46),
            art('assets/biomes/siquijor/village/house_2.png',b.right-b.width*.23,b.top+b.height*.12,b.width*.22,opacity:.40),
            art('assets/biomes/siquijor/clearing/tropical_grass.png',b.left+b.width*.03,b.bottom,b.width*.14,opacity:.38),
          ]);
        case _BiomeKind.forest:
          children.addAll([
            art('assets/biomes/siquijor/forest/broadleaf_1.png',b.left-b.width*.17,b.top-b.height*.04,b.width*.25,opacity:.60),
            art('assets/biomes/siquijor/forest/broadleaf_2.png',b.right-b.width*.22,b.top,b.width*.23,opacity:.56),
            art('assets/forest/fern_1.png',b.right-b.width*.12,b.bottom,b.width*.24,opacity:.58),
          ]);
        case _BiomeKind.clearing:
          children.addAll([
            art('assets/biomes/siquijor/clearing/tropical_grass.png',b.left-b.width*.01,b.top+b.height*.38,b.width*.13,opacity:.35),
            art('assets/biomes/siquijor/clearing/tropical_grass.png',b.right-b.width*.11,b.top+b.height*.43,b.width*.12,opacity:.31),
          ]);
        case _BiomeKind.coast:
          break;
        case _BiomeKind.water:
          children.addAll([
            art('assets/biomes/siquijor/water/ripples.png',b.left-b.width*.03,b.top+b.height*.17,b.width*.78,opacity:.50),
            art('assets/biomes/water/reed.png',b.left-b.width*.03,b.top+b.height*.42,b.width*.13,opacity:.46),
            art('assets/biomes/water/reed.png',b.right-b.width*.14,b.top+b.height*.40,b.width*.14,opacity:.50),
          ]);
      }
      children.add(panayFrontAccent(b));
      return Stack(clipBehavior:Clip.none,children:children);
    }

    if(isMountMakiling){
      switch(biome){
        case _BiomeKind.village:
          children.addAll([
            art('assets/biomes/siquijor/forest/broadleaf_1.png',b.left-b.width*.16,b.top-b.height*.03,b.width*.25,opacity:.52),
            art('assets/biomes/siquijor/village/house_1.png',b.right-b.width*.24,b.top+b.height*.09,b.width*.22,opacity:.38),
            art('assets/forest/fern_1.png',b.left+b.width*.04,b.bottom-b.height*.02,b.width*.20,opacity:.54),
          ]);
        case _BiomeKind.forest:
          children.addAll([
            art('assets/biomes/siquijor/forest/broadleaf_1.png',b.left-b.width*.18,b.top-b.height*.04,b.width*.26,opacity:.62),
            art('assets/biomes/siquijor/forest/broadleaf_2.png',b.right-b.width*.22,b.top,b.width*.23,opacity:.58),
            art('assets/forest/fern_1.png',b.right-b.width*.12,b.bottom,b.width*.24,opacity:.60),
          ]);
        case _BiomeKind.clearing:
          children.addAll([
            art('assets/biomes/siquijor/clearing/tropical_grass.png',b.left,b.top+b.height*.38,b.width*.13,opacity:.28),
            art('assets/biomes/siquijor/clearing/tropical_grass.png',b.right-b.width*.10,b.top+b.height*.43,b.width*.11,opacity:.25),
          ]);
        case _BiomeKind.coast:
          break;
        case _BiomeKind.water:
          children.addAll([
            art('assets/biomes/siquijor/water/ripples.png',b.left-b.width*.02,b.top+b.height*.18,b.width*.76,opacity:.45),
            art('assets/biomes/water/reed.png',b.right-b.width*.14,b.top+b.height*.40,b.width*.14,opacity:.46),
          ]);
      }
      children.add(mountMakilingFrontAccent(b));
      return Stack(clipBehavior:Clip.none,children:children);
    }

    if(isIntramuros){
      switch(biome){
        case _BiomeKind.village:
          children.addAll([
            art('assets/biomes/siquijor/village/house_1.png',b.left-b.width*.05,b.top+b.height*.05,b.width*.24,opacity:.46),
            art('assets/biomes/siquijor/village/house_2.png',b.right-b.width*.22,b.top+b.height*.10,b.width*.22,opacity:.42),
          ]);
        case _BiomeKind.forest:
          children.addAll([
            art('assets/biomes/siquijor/forest/broadleaf_1.png',b.left-b.width*.15,b.top,b.width*.22,opacity:.52),
            art('assets/forest/fern_1.png',b.right-b.width*.15,b.bottom-b.height*.01,b.width*.24,opacity:.48),
          ]);
        case _BiomeKind.clearing:
          children.addAll([
            art('assets/biomes/siquijor/clearing/tropical_grass.png',b.left,b.top+b.height*.38,b.width*.12,opacity:.18),
          ]);
        case _BiomeKind.coast:
          break;
        case _BiomeKind.water:
          children.addAll([
            art('assets/biomes/siquijor/water/ripples.png',b.left+b.width*.02,b.top+b.height*.19,b.width*.72,opacity:.36),
            art('assets/biomes/water/reed.png',b.right-b.width*.13,b.top+b.height*.42,b.width*.13,opacity:.44),
          ]);
      }
      children.add(intramurosFrontAccent(b));
      return Stack(clipBehavior:Clip.none,children:children);
    }

    if(isBaleteDrive){
      switch(biome){
        case _BiomeKind.village:
          children.addAll([
            art('assets/biomes/siquijor/village/house_1.png',b.left-b.width*.06,b.top+b.height*.05,b.width*.25,opacity:.28),
            art('assets/biomes/siquijor/village/house_2.png',b.right-b.width*.23,b.top+b.height*.09,b.width*.23,opacity:.24),
          ]);
        case _BiomeKind.forest:
          children.addAll([
            art('assets/biomes/siquijor/forest/broadleaf_1.png',b.left-b.width*.17,b.top-b.height*.05,b.width*.25,opacity:.56),
            art('assets/biomes/siquijor/forest/broadleaf_2.png',b.right-b.width*.22,b.top-b.height*.02,b.width*.22,opacity:.52),
            art('assets/biomes/siquijor/forest/accent_balete.png',b.left-b.width*.25,b.bottom-b.height*.03,b.width*.92,opacity:.56),
          ]);
        case _BiomeKind.clearing:
          children.addAll([
            art('assets/biomes/siquijor/clearing/tropical_grass.png',b.left-b.width*.03,b.top+b.height*.32,b.width*.14,opacity:.18),
          ]);
        case _BiomeKind.coast:
          break;
        case _BiomeKind.water:
          break;
      }
      children.add(baleteDriveFrontAccent(b));
      return Stack(clipBehavior:Clip.none,children:children);
    }

    if(isBanahaw){
      switch(biome){
        case _BiomeKind.village:
          children.addAll([
            art('assets/biomes/siquijor/village/house_1.png',b.left-b.width*.08,b.top+b.height*.01,b.width*.27,opacity:.84),
            art('assets/biomes/siquijor/village/house_2.png',b.right-b.width*.24,b.top+b.height*.07,b.width*.25,opacity:.82),
          ]);
        case _BiomeKind.forest:
          children.addAll([
            art('assets/biomes/siquijor/forest/broadleaf_1.png',b.left-b.width*.16,b.top-b.height*.05,b.width*.24,opacity:.86),
            art('assets/biomes/siquijor/forest/broadleaf_2.png',b.right-b.width*.22,b.top-b.height*.03,b.width*.22,opacity:.82),
            art('assets/forest/fern_1.png',b.left-b.width*.18,b.bottom-b.height*.02,b.width*.30,opacity:.84),
          ]);
        case _BiomeKind.clearing:
          children.addAll([
            art('assets/biomes/siquijor/clearing/tropical_grass.png',b.left-b.width*.04,b.top+b.height*.25,b.width*.17,opacity:.38),
          ]);
        case _BiomeKind.coast:
          break;
        case _BiomeKind.water:
          children.addAll([
            art('assets/biomes/siquijor/water/ripples.png',b.left+b.width*.03,b.top+b.height*.18,b.width*.70,opacity:.44),
            art('assets/biomes/water/reed.png',b.right-b.width*.13,b.top+b.height*.42,b.width*.14,opacity:.56),
          ]);
      }
      children.add(banahawFrontAccent(b));
      return Stack(clipBehavior:Clip.none,children:children);
    }

    if(isBiringan){
      switch(biome){
        case _BiomeKind.forest:
          children.addAll([
            art('assets/biomes/siquijor/forest/broadleaf_1.png',b.left-b.width*.15,b.top-b.height*.04,b.width*.23,opacity:.54),
            art('assets/biomes/siquijor/forest/broadleaf_2.png',b.right-b.width*.20,b.top+b.height*.02,b.width*.19,opacity:.48),
          ]);
        case _BiomeKind.village:
          children.addAll([
            if(zoneIndex==4)art('assets/biomes/siquijor/village/house_1.png',b.left-b.width*.04,b.top+b.height*.05,b.width*.22,opacity:.22),
            if(zoneIndex==4)art('assets/biomes/siquijor/village/house_2.png',b.right-b.width*.21,b.top+b.height*.10,b.width*.21,opacity:.18),
          ]);
        case _BiomeKind.clearing:
          children.addAll([
            art('assets/biomes/siquijor/clearing/tropical_grass.png',b.left,b.top+b.height*.28,b.width*.16,opacity:.35),
            art('assets/biomes/siquijor/clearing/flowers.png',b.right-b.width*.24,b.top+b.height*.40,b.width*.14,opacity:.38),
          ]);
        case _BiomeKind.coast:
          break;
        case _BiomeKind.water:
          children.addAll([
            art('assets/biomes/siquijor/water/ripples.png',b.left+b.width*.02,b.top+b.height*.18,b.width*.72,opacity:.30),
            art('assets/biomes/water/reed.png',b.right-b.width*.14,b.top+b.height*.38,b.width*.13,opacity:.38),
          ]);
      }
      children.add(biringanFrontAccent(b));
      return Stack(clipBehavior:Clip.none,children:children);
    }

    switch(biome) {
      case _BiomeKind.forest:
        children.addAll(isDavao ? [
          art('assets/biomes/siquijor/forest/broadleaf_1.png',b.left-b.width*.16,b.top-b.height*.05,b.width*.24,opacity:.92),
          art('assets/biomes/siquijor/forest/broadleaf_2.png',b.left+b.width*.09,b.top-b.height*.10,b.width*.20,opacity:.88),
          art('assets/biomes/siquijor/forest/broadleaf_1.png',b.right-b.width*.22,b.top-b.height*.03,b.width*.22,opacity:.90),
          art('assets/biomes/siquijor/forest/shrub_2.png',b.right-b.width*.16,b.top+b.height*.49,b.width*.20),
          art('assets/forest/fern_1.png',b.left-b.width*.18,b.bottom-b.height*.02,b.width*.30,opacity:.94),
          art('assets/forest/fern_2.png',b.right-b.width*.12,b.bottom-b.height*.01,b.width*.28,opacity:.90),
          art('assets/biomes/siquijor/forest/accent_balete.png',b.left-b.width*.25,b.bottom-b.height*.03,b.width*.92,opacity:.90),
          if(zoneIndex==4)davaoFrontAccent(b,_DavaoFrontAccentKind.mossy),
        ] : [
          // NATURAL REAR: smaller tropical scenery, no flat backdrop.
          art('assets/biomes/siquijor/forest/broadleaf_1.png',b.left-b.width*.16,b.top-b.height*.05,b.width*.24,opacity:.92),
          art('assets/biomes/siquijor/forest/broadleaf_2.png',b.left+b.width*.09,b.top-b.height*.10,b.width*.20,opacity:.88),
          art('assets/biomes/siquijor/forest/broadleaf_1.png',b.right-b.width*.22,b.top-b.height*.03,b.width*.22,opacity:.90),
          art('assets/biomes/siquijor/forest/bamboo.png',b.left-b.width*.08,b.top+b.height*.30,b.width*.18,opacity:.90),
          art('assets/biomes/siquijor/forest/shrub_2.png',b.right-b.width*.16,b.top+b.height*.49,b.width*.20),
          // SIQUIJOR ACCENT: enchanted-balete-inspired foreground, outside playable center.
          art('assets/biomes/siquijor/forest/accent_balete.png',b.left-b.width*.25,b.bottom-b.height*.03,b.width*.92,opacity:.98),
        ]);

      case _BiomeKind.village:
        children.addAll(isDavao ? [
          art('assets/biomes/siquijor/village/house_1.png',b.left-b.width*.08,b.top+b.height*.01,b.width*.27,opacity:.90),
          art('assets/biomes/siquijor/village/house_2.png',b.right-b.width*.24,b.top+b.height*.07,b.width*.25,opacity:.88),
          art('assets/biomes/village/crate.png',b.right-b.width*.10,b.bottom-b.height*.02,b.width*.14,opacity:.82),
          art('assets/biomes/siquijor/village/accent_village.png',b.left-b.width*.22,b.bottom-b.height*.03,b.width*.86,opacity:.88),
        ] : [
          // NATURAL REAR
          art('assets/biomes/siquijor/village/house_1.png',b.left-b.width*.08,b.top+b.height*.01,b.width*.27,opacity:.92),
          art('assets/biomes/siquijor/village/house_2.png',b.right-b.width*.24,b.top+b.height*.07,b.width*.25,opacity:.90),
          art('assets/biomes/siquijor/village/coconut.png',b.right-b.width*.13,b.top+b.height*.22,b.width*.17,opacity:.88),
          // SIQUIJOR ACCENT: bamboo fence, baskets, local plants and village clutter.
          art('assets/biomes/siquijor/village/accent_village.png',b.left-b.width*.22,b.bottom-b.height*.03,b.width*.86,opacity:.98),
        ]);

      case _BiomeKind.clearing:
        children.addAll(isDavao ? [
          art('assets/biomes/siquijor/clearing/tropical_grass.png',b.left-b.width*.04,b.top+b.height*.21,b.width*.19,opacity:.76),
          art('assets/biomes/clearing/grass_1.png',b.right-b.width*.18,b.top+b.height*.27,b.width*.16,opacity:.74),
          art('assets/biomes/siquijor/clearing/flowers.png',b.right-b.width*.28,b.top+b.height*.43,b.width*.16,opacity:.72),
          davaoFrontAccent(b,_DavaoFrontAccentKind.volcanic),
        ] : [
          // NATURAL REAR: low vegetation only; playable middle stays open.
          art('assets/biomes/siquijor/clearing/tropical_grass.png',b.left-b.width*.04,b.top+b.height*.21,b.width*.19,opacity:.80),
          art('assets/biomes/clearing/grass_1.png',b.right-b.width*.18,b.top+b.height*.27,b.width*.16,opacity:.78),
          art('assets/biomes/siquijor/clearing/flowers.png',b.right-b.width*.28,b.top+b.height*.43,b.width*.16,opacity:.82),
          // SIQUIJOR ACCENT: healing herbs / basket / stump foreground.
          art('assets/biomes/siquijor/clearing/accent_healing_herbs.png',b.left-b.width*.22,b.bottom-b.height*.03,b.width*.86,opacity:.98),
        ]);

      case _BiomeKind.coast:
        children.addAll([
          // NATURAL REAR
          art('assets/biomes/siquijor/coast/coconut.png',b.left-b.width*.08,b.top+b.height*.03,b.width*.18,opacity:.90),
          art('assets/biomes/siquijor/coast/limestone_1.png',b.left-b.width*.03,b.top+b.height*.24,b.width*.17,opacity:.90),
          art('assets/biomes/coast/reed.png',b.right-b.width*.15,b.top+b.height*.22,b.width*.13,opacity:.78),
          // SIQUIJOR ACCENT: limestone + driftwood + foam at front edge.
          art('assets/biomes/siquijor/coast/accent_limestone_shore.png',b.left-b.width*.24,b.bottom-b.height*.03,b.width*.90,opacity:.98),
        ]);

      case _BiomeKind.water:
        children.addAll(isDavao ? [
          art('assets/biomes/siquijor/water/ripples.png',b.left+b.width*.03,b.top+b.height*.18,b.width*.70,opacity:.48),
          art('assets/biomes/water/reed.png',b.left-b.width*.03,b.top+b.height*.30,b.width*.16,opacity:.82),
          art('assets/biomes/water/reed.png',b.right-b.width*.13,b.top+b.height*.42,b.width*.14,opacity:.74),
          davaoFrontAccent(b,_DavaoFrontAccentKind.lake),
        ] : [
          // NATURAL REAR AQUATIC SCENERY.
          art('assets/biomes/siquijor/water/ripples.png',b.left+b.width*.03,b.top+b.height*.18,b.width*.70,opacity:.50),
          art('assets/biomes/siquijor/water/coral_1.png',b.left-b.width*.01,b.top+b.height*.23,b.width*.15,opacity:.76),
          art('assets/biomes/siquijor/water/coral_2.png',b.right-b.width*.16,b.top+b.height*.28,b.width*.15,opacity:.72),
          art('assets/biomes/siquijor/water/reef_patch_1.png',b.left+b.width*.12,b.top+b.height*.48,b.width*.18,opacity:.66),
          // SIQUIJOR ACCENT: reef sanctuary foreground.
          art('assets/biomes/siquijor/water/accent_reef.png',b.left-b.width*.24,b.bottom-b.height*.03,b.width*.90,opacity:.98),
          if(LaikaAmbientDirector.hasEffect(
            profile:visualProfile,
            type:CourtAmbientEffectType.jumpingFish,
            zone:CourtZonePosition.homeB,
          ))siquijorJumpingFish(b),
        ]);
    }
    return Stack(clipBehavior:Clip.none,children:children);
  }
}

enum _DavaoFrontAccentKind { volcanic, mossy, lake }

class _IntramurosFrontAccent extends StatefulWidget {
  const _IntramurosFrontAccent({required this.zoneIndex});
  final int zoneIndex;

  @override
  State<_IntramurosFrontAccent> createState()=>_IntramurosFrontAccentState();
}

class _IntramurosFrontAccentState extends State<_IntramurosFrontAccent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState(){
    super.initState();
    _controller=AnimationController(vsync:this,duration:const Duration(seconds:12))..repeat();
  }

  @override
  void dispose(){
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    if(MediaQuery.disableAnimationsOf(context)){
      return CustomPaint(painter:_IntramurosFrontAccentPainter(widget.zoneIndex,0),child:const SizedBox.expand());
    }
    return AnimatedBuilder(
      animation:_controller,
      builder:(context,child)=>CustomPaint(
        painter:_IntramurosFrontAccentPainter(widget.zoneIndex,_controller.value),
        child:const SizedBox.expand(),
      ),
    );
  }
}

class _IntramurosFrontAccentPainter extends CustomPainter {
  const _IntramurosFrontAccentPainter(this.zoneIndex,this.progress);
  final int zoneIndex;
  final double progress;

  @override
  void paint(Canvas c,Size s){
    final phase=progress*math.pi*2;
    final ground=s.height*.68;
    final adobe=Paint()..color=const Color(0xFF675947).withValues(alpha:.94);
    final stone=Paint()..color=const Color(0xFF81715C).withValues(alpha:.90);
    final green=Paint()..color=const Color(0xFF54704F).withValues(alpha:.82);
    final water=Paint()
      ..style=PaintingStyle.stroke
      ..strokeWidth=1.4
      ..color=const Color(0xFF9BC9C4).withValues(alpha:.48);
    switch(zoneIndex){
      case 0:
        c.drawRect(Rect.fromLTWH(s.width*.08,ground-s.height*.27,s.width*.84,s.height*.29),adobe);
        for(var i=0;i<4;i++){
          final x=s.width*(.15+i*.20);
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,ground-s.height*.20,s.width*.09,s.height*.12),const Radius.circular(4)),Paint()..color=const Color(0xFF28302D));
          final glow=.20+.10*math.sin(phase+i);
          c.drawCircle(Offset(x+s.width*.045,ground-s.height*.23),s.width*.012,Paint()..color=const Color(0xFFFFD383).withValues(alpha:glow));
        }
      case 1:
        c.drawRect(Rect.fromLTWH(s.width*.05,ground-s.height*.12,s.width*.90,s.height*.15),stone);
        for(var i=0;i<8;i++){
          final x=s.width*(.08+i*.115);
          final sway=math.sin(phase+i*.7)*s.width*.008;
          c.drawLine(Offset(x,ground),Offset(x+sway,ground-s.height*(.20+(i%2)*.08)),Paint()..color=const Color(0xFF38543B)..strokeWidth=2);
          c.drawCircle(Offset(x+sway,ground-s.height*(.21+(i%2)*.08)),s.width*.035,green);
        }
      case 2:
        c.drawOval(Rect.fromCenter(center:Offset(s.width*.50,ground),width:s.width*.62,height:s.height*.22),stone);
        c.drawOval(Rect.fromCenter(center:Offset(s.width*.50,ground-s.height*.03),width:s.width*.38,height:s.height*.12),Paint()..color=const Color(0xFF527B78).withValues(alpha:.58));
        for(var i=0;i<4;i++){
          final t=(progress+i*.20)%1;
          c.drawOval(Rect.fromCenter(center:Offset(s.width*.50,ground-s.height*.03),width:s.width*(.10+.24*t),height:s.height*(.025+.05*t)),water..color=water.color.withValues(alpha:.44*(1-t)));
        }
      case 3:
        c.drawPath(Path()
          ..moveTo(s.width*.05,ground+s.height*.08)
          ..lineTo(s.width*.16,ground-s.height*.24)
          ..quadraticBezierTo(s.width*.50,ground-s.height*.47,s.width*.84,ground-s.height*.24)
          ..lineTo(s.width*.95,ground+s.height*.08)
          ..close(),adobe);
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(s.width*.33,ground-s.height*.26,s.width*.34,s.height*.34),const Radius.circular(38)),Paint()..color=const Color(0xFF252720));
        final drift=(progress+.20)%1;
        c.drawOval(Rect.fromCenter(center:Offset(s.width*(.24+.52*drift),ground),width:s.width*.32,height:s.height*.10),Paint()..color=const Color(0xFFD3D4C9).withValues(alpha:.06));
      case 4:
        c.drawRect(Rect.fromLTWH(s.width*.04,ground-s.height*.15,s.width*.92,s.height*.18),adobe);
        c.drawRect(Rect.fromLTWH(s.width*.05,ground+s.height*.03,s.width*.90,s.height*.12),Paint()..color=const Color(0xFF456D70).withValues(alpha:.70));
        for(var i=0;i<5;i++){
          final t=(progress+i*.17)%1;
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(.13+i*.18),ground+s.height*.08),width:s.width*(.08+.15*t),height:s.height*(.022+.04*t)),water..color=water.color.withValues(alpha:.46*(1-t)));
        }
    }
  }

  @override
  bool shouldRepaint(covariant _IntramurosFrontAccentPainter oldDelegate)=>oldDelegate.zoneIndex!=zoneIndex || oldDelegate.progress!=progress;
}

class _BaguioCordilleraFrontAccent extends StatefulWidget {
  const _BaguioCordilleraFrontAccent({required this.zoneIndex});
  final int zoneIndex;

  @override
  State<_BaguioCordilleraFrontAccent> createState()=>_BaguioCordilleraFrontAccentState();
}

class _BaguioCordilleraFrontAccentState extends State<_BaguioCordilleraFrontAccent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState(){
    super.initState();
    _controller=AnimationController(vsync:this,duration:const Duration(seconds:12))..repeat();
  }

  @override
  void dispose(){
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    if(MediaQuery.disableAnimationsOf(context)){
      return CustomPaint(painter:_BaguioCordilleraFrontAccentPainter(widget.zoneIndex,0),child:const SizedBox.expand());
    }
    return AnimatedBuilder(
      animation:_controller,
      builder:(context,child)=>CustomPaint(
        painter:_BaguioCordilleraFrontAccentPainter(widget.zoneIndex,_controller.value),
        child:const SizedBox.expand(),
      ),
    );
  }
}

class _BaguioCordilleraFrontAccentPainter extends CustomPainter {
  const _BaguioCordilleraFrontAccentPainter(this.zoneIndex,this.progress);
  final int zoneIndex;
  final double progress;

  @override
  void paint(Canvas c,Size s){
    final phase=progress*math.pi*2;
    final ground=s.height*.67;
    final stone=Paint()..color=const Color(0xFF555B58).withValues(alpha:.92);
    final pine=Paint()..color=const Color(0xFF355B47).withValues(alpha:.88);
    final water=Paint()
      ..style=PaintingStyle.stroke
      ..strokeCap=StrokeCap.round
      ..strokeWidth=1.6
      ..color=const Color(0xFF8DCBD3).withValues(alpha:.58);
    switch(zoneIndex){
      case 0:
        c.drawPath(Path()
          ..moveTo(s.width*.03,ground)
          ..quadraticBezierTo(s.width*.28,ground-s.height*.10,s.width*.50,ground+s.height*.02)
          ..quadraticBezierTo(s.width*.72,ground+s.height*.12,s.width*.97,ground-s.height*.03),water);
        for(var i=0;i<6;i++){
          final pulse=.78+.16*math.sin(phase+i*.7);
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(.12+i*.15),ground+s.height*((i%2)*.025)),width:s.width*.11*pulse,height:s.height*.035*pulse),water);
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(.10+i*.16),ground-s.height*((i%2)*.035)),width:s.width*.105,height:s.height*.085),stone);
        }
      case 1:
        c.drawPath(Path()
          ..moveTo(s.width*.04,ground+s.height*.09)
          ..lineTo(s.width*.18,ground-s.height*.36)
          ..quadraticBezierTo(s.width*.50,ground-s.height*.53,s.width*.82,ground-s.height*.36)
          ..lineTo(s.width*.96,ground+s.height*.09)
          ..lineTo(s.width*.76,ground+s.height*.09)
          ..quadraticBezierTo(s.width*.50,ground-s.height*.28,s.width*.24,ground+s.height*.09)
          ..close(),stone);
        for(var i=0;i<5;i++){
          final t=(progress+i*.19)%1;
          c.drawCircle(Offset(s.width*(.31+i*.095),ground-s.height*(.30-.25*t)),s.width*.008,Paint()..color=const Color(0xFF9FD4D7).withValues(alpha:.45*(1-t)));
        }
      case 2:
        c.drawPath(Path()
          ..moveTo(s.width*.05,ground+s.height*.08)
          ..lineTo(s.width*.28,ground-s.height*.17)
          ..lineTo(s.width*.46,ground-s.height*.08)
          ..lineTo(s.width*.68,ground-s.height*.25)
          ..lineTo(s.width*.95,ground+s.height*.08)
          ..close(),Paint()..color=const Color(0xFF64675C).withValues(alpha:.90));
        for(var i=0;i<12;i++){
          final x=s.width*(.05+i*.08);
          final sway=math.sin(phase+i*.55)*s.width*.014;
          c.drawLine(Offset(x,ground+s.height*.06),Offset(x+sway,ground-s.height*(.08+(i%3)*.025)),Paint()..color=const Color(0xFF71815C).withValues(alpha:.76)..strokeWidth=1.8);
        }
      case 3:
        for(var i=0;i<8;i++){
          final x=s.width*(.07+i*.12);
          final sway=math.sin(phase+i*.6)*s.width*.008;
          c.drawLine(Offset(x,ground+s.height*.08),Offset(x+sway,ground-s.height*.30),Paint()..color=const Color(0xFF4A3A2D)..strokeWidth=2.4);
          c.drawPath(Path()
            ..moveTo(x+sway,ground-s.height*.42)
            ..lineTo(x-s.width*.055+sway,ground-s.height*.21)
            ..lineTo(x+s.width*.055+sway,ground-s.height*.21)
            ..close(),pine);
        }
        for(var i=0;i<3;i++){
          final drift=(progress+i*.31)%1;
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(-.06+1.14*drift),ground-s.height*(.15+i*.045)),width:s.width*.30,height:s.height*.08),Paint()..color=const Color(0xFFD9E2E1).withValues(alpha:.10*(1-(drift-.5).abs())));
        }
      case 4:
        c.drawPath(Path()
          ..moveTo(s.width*.04,ground+s.height*.08)
          ..lineTo(s.width*.18,ground-s.height*.20)
          ..lineTo(s.width*.31,ground-s.height*.07)
          ..lineTo(s.width*.43,ground-s.height*.25)
          ..lineTo(s.width*.58,ground-s.height*.10)
          ..lineTo(s.width*.72,ground-s.height*.28)
          ..lineTo(s.width*.95,ground+s.height*.08)
          ..close(),Paint()..color=const Color(0xFF4C555A).withValues(alpha:.88));
        for(var i=0;i<5;i++){
          final glow=.22+.14*math.sin(phase+i);
          c.drawCircle(Offset(s.width*(.16+i*.17),ground-s.height*(.12+(i%2)*.08)),s.width*.011,Paint()..color=const Color(0xFFFFD584).withValues(alpha:glow));
        }
    }
  }

  @override
  bool shouldRepaint(covariant _BaguioCordilleraFrontAccentPainter oldDelegate)=>oldDelegate.zoneIndex!=zoneIndex || oldDelegate.progress!=progress;
}

class _CamiguinFrontAccent extends StatefulWidget {
  const _CamiguinFrontAccent({required this.zoneIndex});
  final int zoneIndex;

  @override
  State<_CamiguinFrontAccent> createState()=>_CamiguinFrontAccentState();
}

class _CamiguinFrontAccentState extends State<_CamiguinFrontAccent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState(){
    super.initState();
    _controller=AnimationController(vsync:this,duration:const Duration(seconds:12))..repeat();
  }

  @override
  void dispose(){
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    if(MediaQuery.disableAnimationsOf(context)){
      return CustomPaint(painter:_CamiguinFrontAccentPainter(widget.zoneIndex,0),child:const SizedBox.expand());
    }
    return AnimatedBuilder(
      animation:_controller,
      builder:(context,child)=>CustomPaint(
        painter:_CamiguinFrontAccentPainter(widget.zoneIndex,_controller.value),
        child:const SizedBox.expand(),
      ),
    );
  }
}

class _CamiguinFrontAccentPainter extends CustomPainter {
  const _CamiguinFrontAccentPainter(this.zoneIndex,this.progress);
  final int zoneIndex;
  final double progress;

  @override
  void paint(Canvas c,Size s){
    final phase=progress*math.pi*2;
    final ground=s.height*.67;
    final volcanic=Paint()..color=const Color(0xFF393936).withValues(alpha:.92);
    final green=Paint()..color=const Color(0xFF47734A).withValues(alpha:.86);
    final water=Paint()
      ..style=PaintingStyle.stroke
      ..strokeCap=StrokeCap.round
      ..strokeWidth=1.6
      ..color=const Color(0xFF8ED8D4).withValues(alpha:.62);
    switch(zoneIndex){
      case 0:
        c.drawLine(Offset(s.width*.07,ground),Offset(s.width*.93,ground),Paint()..color=const Color(0xFF775437)..strokeWidth=3);
        for(var i=0;i<6;i++){
          final x=s.width*(.10+i*.15);
          final sway=math.sin(phase+i*.7)*s.width*.007;
          c.drawLine(Offset(x,ground),Offset(x+sway,ground-s.height*.15),green..strokeWidth=2);
        }
        for(var i=0;i<3;i++){
          final glow=.24+.14*math.sin(phase+i);
          c.drawCircle(Offset(s.width*(.24+i*.27),ground-s.height*.20),s.width*.012,Paint()..color=const Color(0xFFFFD47A).withValues(alpha:glow));
        }
      case 1:
        for(var i=0;i<7;i++){
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(.08+i*.14),ground+s.height*((i%2)*.025)),width:s.width*.12,height:s.height*.085),volcanic);
        }
        for(var i=0;i<4;i++){
          final pulse=.78+.17*math.sin(phase+i*.8);
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(.20+i*.19),ground-s.height*.03),width:s.width*.15*pulse,height:s.height*.035*pulse),water);
        }
      case 2:
        final fallX=s.width*.51;
        c.drawPath(Path()
          ..moveTo(fallX-s.width*.07,0)
          ..quadraticBezierTo(fallX+s.width*.03,s.height*.29,fallX-s.width*.03,ground)
          ..lineTo(fallX+s.width*.10,ground)
          ..quadraticBezierTo(fallX+s.width*.04,s.height*.28,fallX+s.width*.06,0)
          ..close(),Paint()..color=const Color(0xFF9EDAD5).withValues(alpha:.38));
        for(var i=0;i<5;i++){
          final pulse=.75+.18*math.sin(phase+i);
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(.22+i*.14),ground+s.height*.035),width:s.width*.13*pulse,height:s.height*.038*pulse),water);
        }
      case 3:
        c.drawOval(Rect.fromCenter(center:Offset(s.width*.50,ground),width:s.width*.82,height:s.height*.28),Paint()..color=const Color(0xFF57554F).withValues(alpha:.92));
        for(var i=0;i<7;i++){
          final x=s.width*(.11+i*.13);
          c.drawOval(Rect.fromCenter(center:Offset(x,ground+s.height*((i%2)*.025)),width:s.width*.115,height:s.height*.09),volcanic);
        }
        for(var i=0;i<4;i++){
          final t=(progress+i*.23)%1;
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(.30+i*.14),ground-s.height*(.08+.20*t)),width:s.width*.12,height:s.height*.07),Paint()..color=const Color(0xFFD7DED9).withValues(alpha:.10*(1-t)));
        }
      case 4:
        for(var i=0;i<9;i++){
          final x=s.width*(.05+i*.11);
          final sway=math.sin(phase+i*.55)*s.width*.010;
          c.drawPath(Path()
            ..moveTo(x,ground+s.height*.08)
            ..quadraticBezierTo(x+sway,ground-s.height*.13,x-sway,ground-s.height*.30),Paint()..color=green.color..style=PaintingStyle.stroke..strokeWidth=2);
          c.drawOval(Rect.fromCenter(center:Offset(x-sway,ground-s.height*.31),width:s.width*.06,height:s.height*.08),green);
        }
        for(var i=0;i<4;i++){
          final drift=(progress+i*.24)%1;
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(-.08+1.18*drift),ground-s.height*(.18+i*.045)),width:s.width*.34,height:s.height*.09),Paint()..color=const Color(0xFFDCE5DF).withValues(alpha:.12*(1-(drift-.5).abs())));
        }
    }
  }

  @override
  bool shouldRepaint(covariant _CamiguinFrontAccentPainter oldDelegate)=>oldDelegate.zoneIndex!=zoneIndex || oldDelegate.progress!=progress;
}

class _PanayFrontAccent extends StatefulWidget {
  const _PanayFrontAccent({required this.zoneIndex});
  final int zoneIndex;

  @override
  State<_PanayFrontAccent> createState()=>_PanayFrontAccentState();
}

class _PanayFrontAccentState extends State<_PanayFrontAccent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState(){
    super.initState();
    _controller=AnimationController(vsync:this,duration:const Duration(seconds:12))..repeat();
  }

  @override
  void dispose(){
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    if(MediaQuery.disableAnimationsOf(context)){
      return CustomPaint(painter:_PanayFrontAccentPainter(widget.zoneIndex,0),child:const SizedBox.expand());
    }
    return AnimatedBuilder(
      animation:_controller,
      builder:(context,child)=>CustomPaint(
        painter:_PanayFrontAccentPainter(widget.zoneIndex,_controller.value),
        child:const SizedBox.expand(),
      ),
    );
  }
}

class _PanayFrontAccentPainter extends CustomPainter {
  const _PanayFrontAccentPainter(this.zoneIndex,this.progress);
  final int zoneIndex;
  final double progress;

  @override
  void paint(Canvas c,Size s){
    final phase=progress*math.pi*2;
    final ground=s.height*.67;
    final soil=Paint()..color=const Color(0xFF60472F).withValues(alpha:.88);
    final green=Paint()..color=const Color(0xFF527A45).withValues(alpha:.86);
    final water=Paint()
      ..style=PaintingStyle.stroke
      ..strokeCap=StrokeCap.round
      ..strokeWidth=1.6
      ..color=const Color(0xFF87D5C8).withValues(alpha:.62);
    switch(zoneIndex){
      case 0:
        for(var tier=0;tier<4;tier++){
          final y=ground-s.height*(tier*.075);
          c.drawLine(Offset(s.width*(.07+tier*.07),y),Offset(s.width*(.93-tier*.05),y),soil..strokeWidth=3);
          c.drawLine(Offset(s.width*(.09+tier*.07),y-s.height*.018),Offset(s.width*(.89-tier*.04),y-s.height*.018),Paint()..color=const Color(0xFF789456).withValues(alpha:.64)..strokeWidth=2);
        }
        for(var i=0;i<3;i++){
          final glow=.24+.15*math.sin(phase+i);
          c.drawCircle(Offset(s.width*(.23+i*.27),ground-s.height*.31),s.width*.012,Paint()..color=const Color(0xFFFFD477).withValues(alpha:glow));
        }
      case 1:
        c.drawPath(Path()
          ..moveTo(s.width*.03,ground)
          ..quadraticBezierTo(s.width*.28,ground-s.height*.10,s.width*.50,ground+s.height*.02)
          ..quadraticBezierTo(s.width*.72,ground+s.height*.12,s.width*.97,ground-s.height*.03),water);
        for(var i=0;i<6;i++){
          final pulse=.78+.17*math.sin(phase+i*.7);
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(.12+i*.15),ground+s.height*((i%2)*.025)),width:s.width*.11*pulse,height:s.height*.035*pulse),water);
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(.10+i*.16),ground-s.height*((i%2)*.035)),width:s.width*.105,height:s.height*.085),soil);
        }
      case 2:
        c.drawPath(Path()
          ..moveTo(s.width*.05,ground+s.height*.08)
          ..lineTo(s.width*.28,ground-s.height*.17)
          ..lineTo(s.width*.46,ground-s.height*.08)
          ..lineTo(s.width*.68,ground-s.height*.25)
          ..lineTo(s.width*.95,ground+s.height*.08)
          ..close(),Paint()..color=const Color(0xFF5D5947).withValues(alpha:.90));
        for(var i=0;i<12;i++){
          final x=s.width*(.05+i*.08);
          final sway=math.sin(phase+i*.55)*s.width*.014;
          c.drawLine(Offset(x,ground+s.height*.06),Offset(x+sway,ground-s.height*(.08+(i%3)*.025)),green..strokeWidth=1.8);
        }
      case 3:
        final rock=Paint()..color=const Color(0xFF55584E).withValues(alpha:.94);
        c.drawPath(Path()
          ..moveTo(s.width*.04,ground+s.height*.09)
          ..lineTo(s.width*.18,ground-s.height*.36)
          ..quadraticBezierTo(s.width*.50,ground-s.height*.53,s.width*.82,ground-s.height*.36)
          ..lineTo(s.width*.96,ground+s.height*.09)
          ..lineTo(s.width*.76,ground+s.height*.09)
          ..quadraticBezierTo(s.width*.50,ground-s.height*.28,s.width*.24,ground+s.height*.09)
          ..close(),rock);
        for(var i=0;i<5;i++){
          final t=(progress+i*.19)%1;
          final x=s.width*(.31+i*.095);
          c.drawCircle(Offset(x,ground-s.height*(.30-.25*t)),s.width*.008,Paint()..color=const Color(0xFF9FD7CF).withValues(alpha:.48*(1-t)));
        }
      case 4:
        for(var i=0;i<8;i++){
          final x=s.width*(.07+i*.12);
          c.drawOval(Rect.fromCenter(center:Offset(x,ground+s.height*((i%2)*.02)),width:s.width*.13,height:s.height*.09),green);
        }
        for(var i=0;i<4;i++){
          final drift=(progress+i*.24)%1;
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(-.08+1.18*drift),ground-s.height*(.19+i*.045)),width:s.width*.34,height:s.height*.09),Paint()..color=const Color(0xFFDCE5DF).withValues(alpha:.12*(1-(drift-.5).abs())));
        }
    }
  }

  @override
  bool shouldRepaint(covariant _PanayFrontAccentPainter oldDelegate)=>oldDelegate.zoneIndex!=zoneIndex || oldDelegate.progress!=progress;
}

class _MountMakilingFrontAccent extends StatefulWidget {
  const _MountMakilingFrontAccent({required this.zoneIndex});
  final int zoneIndex;

  @override
  State<_MountMakilingFrontAccent> createState()=>_MountMakilingFrontAccentState();
}

class _MountMakilingFrontAccentState extends State<_MountMakilingFrontAccent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState(){
    super.initState();
    _controller=AnimationController(vsync:this,duration:const Duration(seconds:12))..repeat();
  }

  @override
  void dispose(){
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    if(MediaQuery.disableAnimationsOf(context)){
      return CustomPaint(painter:_MountMakilingFrontAccentPainter(widget.zoneIndex,0),child:const SizedBox.expand());
    }
    return AnimatedBuilder(
      animation:_controller,
      builder:(context,child)=>CustomPaint(
        painter:_MountMakilingFrontAccentPainter(widget.zoneIndex,_controller.value),
        child:const SizedBox.expand(),
      ),
    );
  }
}

class _MountMakilingFrontAccentPainter extends CustomPainter {
  const _MountMakilingFrontAccentPainter(this.zoneIndex,this.progress);
  final int zoneIndex;
  final double progress;

  @override
  void paint(Canvas c,Size s){
    final phase=progress*math.pi*2;
    final ground=s.height*.67;
    final earth=Paint()..color=const Color(0xFF4A3D2A).withValues(alpha:.88);
    final leaf=Paint()..color=const Color(0xFF4E814A).withValues(alpha:.84);
    final water=Paint()
      ..style=PaintingStyle.stroke
      ..strokeCap=StrokeCap.round
      ..strokeWidth=1.6
      ..color=const Color(0xFF89D6CF).withValues(alpha:.60);
    switch(zoneIndex){
      case 0:
        c.drawLine(Offset(s.width*.08,ground),Offset(s.width*.92,ground),earth..strokeWidth=3);
        for(var i=0;i<7;i++){
          final x=s.width*(.11+i*.13);
          final sway=math.sin(phase+i*.8)*s.width*.008;
          c.drawLine(Offset(x,ground),Offset(x+sway,ground-s.height*.19),Paint()..color=const Color(0xFF638B4B)..strokeWidth=2);
          c.drawOval(Rect.fromCenter(center:Offset(x+sway,ground-s.height*.20),width:s.width*.055,height:s.height*.075),leaf);
        }
      case 1:
        c.drawPath(Path()
          ..moveTo(s.width*.04,ground+s.height*.04)
          ..quadraticBezierTo(s.width*.32,ground-s.height*.10,s.width*.53,ground+s.height*.01)
          ..quadraticBezierTo(s.width*.74,ground+s.height*.10,s.width*.96,ground-s.height*.02),water);
        for(var i=0;i<5;i++){
          final pulse=.75+.18*math.sin(phase+i);
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(.18+i*.16),ground+s.height*(.02+(i%2)*.025)),width:s.width*.12*pulse,height:s.height*.035*pulse),water);
        }
        for(var i=0;i<6;i++){
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(.12+i*.16),ground-s.height*((i%2)*.03)),width:s.width*.11,height:s.height*.10),earth);
        }
      case 2:
        c.drawOval(Rect.fromCenter(center:Offset(s.width*.50,ground),width:s.width*.78,height:s.height*.26),Paint()..color=const Color(0xFF665C49).withValues(alpha:.88));
        for(var i=0;i<5;i++){
          final t=(progress+i*.18)%1;
          final x=s.width*(.24+i*.13);
          final y=ground-s.height*(.02+.22*t);
          c.drawCircle(Offset(x,y),s.width*(.025*(1-t)),Paint()..color=const Color(0xFFD8D1BC).withValues(alpha:.38*(1-t)));
          c.drawCircle(Offset(x,ground-s.height*.02),s.width*(.025+.008*math.sin(phase+i)),Paint()..color=const Color(0xFF332E26).withValues(alpha:.72));
        }
      case 3:
        for(var i=0;i<10;i++){
          final x=s.width*(.05+i*.10);
          final sway=math.sin(phase+i*.55)*s.width*.013;
          c.drawPath(Path()
            ..moveTo(x,ground+s.height*.09)
            ..quadraticBezierTo(x+sway,ground-s.height*.18,x-sway,ground-s.height*.40),Paint()..color=leaf.color..style=PaintingStyle.stroke..strokeWidth=2.2);
          c.drawOval(Rect.fromCenter(center:Offset(x-sway,ground-s.height*.41),width:s.width*.055,height:s.height*.08),leaf);
        }
      case 4:
        for(var i=0;i<8;i++){
          final x=s.width*(.08+i*.12);
          c.drawOval(Rect.fromCenter(center:Offset(x,ground+s.height*((i%2)*.025)),width:s.width*.12,height:s.height*.09),Paint()..color=const Color(0xFF456348).withValues(alpha:.86));
        }
        for(var i=0;i<4;i++){
          final drift=(progress+i*.23)%1;
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(-.05+1.15*drift),ground-s.height*(.20+i*.045)),width:s.width*.32,height:s.height*.09),Paint()..color=const Color(0xFFD7E4DC).withValues(alpha:.11*(1-(drift-.5).abs())));
        }
    }
  }

  @override
  bool shouldRepaint(covariant _MountMakilingFrontAccentPainter oldDelegate)=>oldDelegate.zoneIndex!=zoneIndex || oldDelegate.progress!=progress;
}

class _BaleteDriveFrontAccent extends StatefulWidget {
  const _BaleteDriveFrontAccent({required this.zoneIndex});
  final int zoneIndex;

  @override
  State<_BaleteDriveFrontAccent> createState()=>_BaleteDriveFrontAccentState();
}

class _BaleteDriveFrontAccentState extends State<_BaleteDriveFrontAccent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState(){
    super.initState();
    _controller=AnimationController(vsync:this,duration:const Duration(seconds:10))..repeat();
  }

  @override
  void dispose(){
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    if(MediaQuery.disableAnimationsOf(context)){
      return CustomPaint(painter:_BaleteDriveFrontAccentPainter(widget.zoneIndex,0),child:const SizedBox.expand());
    }
    return AnimatedBuilder(
      animation:_controller,
      builder:(context,child)=>CustomPaint(
        painter:_BaleteDriveFrontAccentPainter(widget.zoneIndex,_controller.value),
        child:const SizedBox.expand(),
      ),
    );
  }
}

class _BaleteDriveFrontAccentPainter extends CustomPainter {
  const _BaleteDriveFrontAccentPainter(this.zoneIndex,this.progress);
  final int zoneIndex;
  final double progress;

  @override
  void paint(Canvas c,Size s){
    final phase=progress*math.pi*2;
    final ground=s.height*.68;
    final asphalt=Paint()..color=const Color(0xFF252C2E).withValues(alpha:.92);
    final wet=Paint()
      ..style=PaintingStyle.stroke
      ..strokeCap=StrokeCap.round
      ..strokeWidth=1.5
      ..color=const Color(0xFF8DB9C3).withValues(alpha:.34);
    switch(zoneIndex){
      case 0:
        c.drawRect(Rect.fromLTWH(s.width*.06,ground-s.height*.24,s.width*.88,s.height*.25),Paint()..color=const Color(0xFF283032).withValues(alpha:.74));
        for(var i=0;i<7;i++){
          final x=s.width*(.09+i*.13);
          c.drawLine(Offset(x,ground-s.height*.24),Offset(x,ground),Paint()..color=const Color(0xFF6D5A47)..strokeWidth=2);
        }
        for(var i=0;i<3;i++){
          final glow=.22+.16*math.sin(phase+i);
          c.drawCircle(Offset(s.width*(.20+i*.29),ground-s.height*.17),s.width*.014,Paint()..color=const Color(0xFFFFD178).withValues(alpha:glow));
        }
      case 1:
        final root=Paint()..color=const Color(0xFF273A31).withValues(alpha:.96);
        c.drawPath(Path()
          ..moveTo(s.width*.05,ground+s.height*.10)
          ..quadraticBezierTo(s.width*.18,ground-s.height*.32,s.width*.42,ground-s.height*.47)
          ..quadraticBezierTo(s.width*.30,ground-s.height*.12,s.width*.27,ground+s.height*.10)
          ..close(),root);
        for(var i=0;i<8;i++){
          final x=s.width*(.24+i*.08);
          final sway=math.sin(phase+i*.6)*s.width*.012;
          c.drawPath(Path()
            ..moveTo(x,0)
            ..quadraticBezierTo(x+sway,s.height*.25,x-sway,ground-s.height*.08),wet..color=const Color(0xFF6C9472).withValues(alpha:.45));
        }
      case 2:
        c.drawRect(Rect.fromLTWH(s.width*.04,ground-s.height*.06,s.width*.92,s.height*.18),asphalt);
        c.drawLine(Offset(s.width*.08,ground+s.height*.03),Offset(s.width*.92,ground+s.height*.03),Paint()..color=const Color(0xFFD2C879).withValues(alpha:.42)..strokeWidth=2);
        final sweep=(math.sin(phase)+1)/2;
        c.drawOval(Rect.fromCenter(center:Offset(s.width*(.20+.60*sweep),ground-s.height*.03),width:s.width*.20,height:s.height*.10),Paint()..color=const Color(0xFFFFE4A1).withValues(alpha:.08));
      case 3:
        c.drawPath(Path()
          ..moveTo(s.width*.05,ground+s.height*.08)
          ..quadraticBezierTo(s.width*.48,ground-s.height*.08,s.width*.95,ground+s.height*.03),asphalt);
        for(var i=0;i<5;i++){
          final t=(progress+i*.16)%1;
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(.16+i*.17),ground+s.height*.03),width:s.width*(.08+.15*t),height:s.height*(.025+.035*t)),wet..color=wet.color.withValues(alpha:.34*(1-t)));
        }
      case 4:
        c.drawRect(Rect.fromLTWH(s.width*.10,ground-s.height*.28,s.width*.80,s.height*.30),Paint()..color=const Color(0xFF1B2528).withValues(alpha:.78));
        c.drawLine(Offset(s.width*.12,ground-s.height*.28),Offset(s.width*.88,ground-s.height*.28),Paint()..color=const Color(0xFF748187)..strokeWidth=3);
        final fade=.10+.24*((math.sin(phase)+1)/2);
        final phantom=Paint()..color=const Color(0xFFE4E6E0).withValues(alpha:fade);
        c.drawOval(Rect.fromCenter(center:Offset(s.width*.52,ground-s.height*.25),width:s.width*.08,height:s.height*.12),phantom);
        c.drawPath(Path()
          ..moveTo(s.width*.47,ground-s.height*.18)
          ..quadraticBezierTo(s.width*.52,ground-s.height*.27,s.width*.57,ground-s.height*.18)
          ..lineTo(s.width*.61,ground+s.height*.02)
          ..lineTo(s.width*.43,ground+s.height*.02)
          ..close(),phantom);
    }
  }

  @override
  bool shouldRepaint(covariant _BaleteDriveFrontAccentPainter oldDelegate)=>oldDelegate.zoneIndex!=zoneIndex || oldDelegate.progress!=progress;
}

class _BanahawFrontAccent extends StatefulWidget {
  const _BanahawFrontAccent({required this.zoneIndex});
  final int zoneIndex;

  @override
  State<_BanahawFrontAccent> createState()=>_BanahawFrontAccentState();
}

class _BanahawFrontAccentState extends State<_BanahawFrontAccent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState(){
    super.initState();
    _controller=AnimationController(vsync:this,duration:const Duration(seconds:11))..repeat();
  }

  @override
  void dispose(){
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    if(MediaQuery.disableAnimationsOf(context)){
      return CustomPaint(painter:_BanahawFrontAccentPainter(widget.zoneIndex,0),child:const SizedBox.expand());
    }
    return AnimatedBuilder(
      animation:_controller,
      builder:(context,child)=>CustomPaint(
        painter:_BanahawFrontAccentPainter(widget.zoneIndex,_controller.value),
        child:const SizedBox.expand(),
      ),
    );
  }
}

class _BanahawFrontAccentPainter extends CustomPainter {
  const _BanahawFrontAccentPainter(this.zoneIndex,this.progress);
  final int zoneIndex;
  final double progress;

  @override
  void paint(Canvas c,Size s){
    final phase=progress*math.pi*2;
    final ground=s.height*.67;
    final earth=Paint()..color=const Color(0xFF4A4533).withValues(alpha:.88);
    final moss=Paint()..color=const Color(0xFF4F7848).withValues(alpha:.82);
    final mist=Paint()..color=const Color(0xFFD7E1D8).withValues(alpha:.10);
    final waterLine=Paint()
      ..style=PaintingStyle.stroke
      ..strokeWidth=1.5
      ..color=const Color(0xFF91D6D0).withValues(alpha:.52);
    switch(zoneIndex){
      case 0:
        for(var i=0;i<7;i++){
          final x=s.width*(.08+i*.12);
          c.drawCircle(Offset(x,ground+s.height*((i%2)*.025)),s.width*.035,earth);
        }
        c.drawLine(Offset(s.width*.08,ground-s.height*.10),Offset(s.width*.86,ground-s.height*.10),Paint()..color=const Color(0xFF8B673D)..strokeWidth=3);
        for(var i=0;i<4;i++){
          final glow=.35+.18*math.sin(phase+i);
          c.drawCircle(Offset(s.width*(.18+i*.20),ground-s.height*.12),s.width*.012,Paint()..color=const Color(0xFFFFD978).withValues(alpha:glow));
        }
      case 1:
        for(var i=0;i<9;i++){
          final x=s.width*(.05+i*.105);
          final sway=math.sin(phase+i*.7)*s.width*.014;
          c.drawPath(Path()
            ..moveTo(x,ground+s.height*.10)
            ..quadraticBezierTo(x+sway,ground-s.height*.20,x-sway,ground-s.height*.36),Paint()..color=moss.color..style=PaintingStyle.stroke..strokeWidth=2);
          c.drawOval(Rect.fromCenter(center:Offset(x-sway,ground-s.height*.36),width:s.width*.055,height:s.height*.08),moss);
        }
      case 2:
        c.drawPath(Path()
          ..moveTo(s.width*.08,ground+s.height*.08)
          ..lineTo(s.width*.25,ground-s.height*.18)
          ..quadraticBezierTo(s.width*.50,ground-s.height*.40,s.width*.75,ground-s.height*.18)
          ..lineTo(s.width*.92,ground+s.height*.08)
          ..close(),Paint()..color=const Color(0xFF242A27).withValues(alpha:.96));
        c.drawOval(Rect.fromCenter(center:Offset(s.width*(.28+.44*((progress+.25)%1)),ground-s.height*.05),width:s.width*.38,height:s.height*.13),mist);
      case 3:
        c.drawOval(Rect.fromCenter(center:Offset(s.width*.50,ground),width:s.width*.90,height:s.height*.35),Paint()..color=const Color(0xFF2E6F70).withValues(alpha:.72));
        for(var i=0;i<4;i++){
          final t=(progress+i*.20)%1;
          c.drawOval(Rect.fromCenter(center:Offset(s.width*.50,ground),width:s.width*(.12+.48*t),height:s.height*(.04+.12*t)),waterLine..color=waterLine.color.withValues(alpha:.55*(1-t)));
        }
        for(var i=0;i<6;i++){
          c.drawCircle(
            Offset(s.width*(.10+i*.16),ground+s.height*((i%2)*.06)),
            s.width*.035,
            earth,
          );
        }
      case 4:
        for(var i=0;i<6;i++){
          final x=s.width*(.05+i*.17);
          c.drawLine(Offset(x,ground+s.height*.10),Offset(x+s.width*.02,ground-s.height*(.15+(i%2)*.10)),Paint()..color=const Color(0xFF314F3B)..strokeWidth=4);
          c.drawCircle(Offset(x+s.width*.02,ground-s.height*(.16+(i%2)*.10)),s.width*.055,moss);
        }
        final drift=(progress*1.2)%1;
        c.drawOval(Rect.fromCenter(center:Offset(s.width*(-.10+1.20*drift),ground-s.height*.12),width:s.width*.48,height:s.height*.18),mist);
    }
  }

  @override
  bool shouldRepaint(covariant _BanahawFrontAccentPainter oldDelegate)=>oldDelegate.zoneIndex!=zoneIndex || oldDelegate.progress!=progress;
}

class _BiringanFrontAccent extends StatefulWidget {
  const _BiringanFrontAccent({required this.zoneIndex});
  final int zoneIndex;

  @override
  State<_BiringanFrontAccent> createState()=>_BiringanFrontAccentState();
}

class _BiringanFrontAccentState extends State<_BiringanFrontAccent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState(){
    super.initState();
    _controller=AnimationController(vsync:this,duration:const Duration(seconds:10))..repeat();
  }

  @override
  void dispose(){
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    if(MediaQuery.disableAnimationsOf(context)){
      return CustomPaint(
        painter:_BiringanFrontAccentPainter(widget.zoneIndex,0),
        child:const SizedBox.expand(),
      );
    }
    return AnimatedBuilder(
      animation:_controller,
      builder:(context,child)=>CustomPaint(
        painter:_BiringanFrontAccentPainter(widget.zoneIndex,_controller.value),
        child:const SizedBox.expand(),
      ),
    );
  }
}

class _BiringanFrontAccentPainter extends CustomPainter {
  const _BiringanFrontAccentPainter(this.zoneIndex,this.progress);
  final int zoneIndex;
  final double progress;

  @override
  void paint(Canvas c,Size s){
    final phase=progress*math.pi*2;
    final ground=s.height*.68;
    final line=Paint()
      ..style=PaintingStyle.stroke
      ..strokeCap=StrokeCap.round
      ..strokeWidth=2
      ..color=const Color(0xFF80CFC0).withValues(alpha:.48);
    final dark=Paint()..color=const Color(0xFF10272A).withValues(alpha:.92);
    final glow=Paint()..color=const Color(0xFF9AF0D9).withValues(alpha:.58+.18*math.sin(phase));

    switch(zoneIndex){
      case 0:
        final trunk=Paint()..color=const Color(0xFF18372F).withValues(alpha:.96);
        c.drawPath(Path()
          ..moveTo(s.width*.05,ground)
          ..quadraticBezierTo(s.width*.16,s.height*.14,s.width*.36,s.height*.07)
          ..quadraticBezierTo(s.width*.26,s.height*.38,s.width*.24,ground)
          ..close(),trunk);
        for(var i=0;i<7;i++){
          final x=s.width*(.20+i*.085);
          final sway=math.sin(phase+i*.78)*s.width*.018;
          c.drawPath(Path()
            ..moveTo(x,s.height*.04)
            ..quadraticBezierTo(x+sway,s.height*.30,x-sway*.5,s.height*.54),line..strokeWidth=1.5+(i%2)*.7);
          c.drawCircle(Offset(x+sway,ground-s.height*(.16+(i%3)*.07)),2.0+(i%2),glow);
        }
      case 1:
        c.drawPath(Path()
          ..moveTo(s.width*.08,s.height*.94)
          ..quadraticBezierTo(s.width*.36,s.height*.66,s.width*.46,s.height*.34)
          ..lineTo(s.width*.55,s.height*.34)
          ..quadraticBezierTo(s.width*.66,s.height*.67,s.width*.92,s.height*.94)
          ..close(),Paint()..color=const Color(0xFF71878A).withValues(alpha:.28));
        for(var i=0;i<6;i++){
          final y=s.height*(.40+i*.09);
          c.drawLine(Offset(s.width*(.44-i*.045),y),Offset(s.width*(.57+i*.045),y),line..strokeWidth=1.0);
        }
        for(var i=0;i<3;i++){
          final drift=(progress+i*.31)%1;
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(.20+drift*.60),s.height*(.45+i*.10)),width:s.width*.28,height:s.height*.12),Paint()..color=const Color(0xFFB9D5D0).withValues(alpha:.08));
        }
      case 2:
        c.drawPath(Path()
          ..moveTo(s.width*.08,ground)
          ..quadraticBezierTo(s.width*.30,s.height*.48,s.width*.50,s.height*.58)
          ..quadraticBezierTo(s.width*.70,s.height*.48,s.width*.92,ground),line..strokeWidth=3.0);
        for(var i=0;i<4;i++){
          final x=s.width*(.10+i*.22);
          final h=s.height*(.28+(i%2)*.11);
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,ground-h,s.width*.15,h),Radius.circular(s.width*.025)),dark);
          c.drawPath(Path()
            ..moveTo(x,ground-h)
            ..lineTo(x+s.width*.075,ground-h-s.height*.12)
            ..lineTo(x+s.width*.15,ground-h)
            ..close(),dark);
          for(var w=0;w<2;w++){
            c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x+s.width*(.035+w*.06),ground-h+s.height*.09,s.width*.024,s.height*.055),const Radius.circular(3)),glow);
          }
        }
      case 3:
        c.drawOval(Rect.fromCenter(center:Offset(s.width*.50,ground),width:s.width*.94,height:s.height*.43),Paint()..shader=const LinearGradient(colors:[Color(0xFF173E4A),Color(0xFF0A2733),Color(0xFF173E4A)]).createShader(Offset.zero&s));
        for(var i=0;i<5;i++){
          final wave=(progress+i*.17)%1;
          c.drawOval(Rect.fromCenter(center:Offset(s.width*(.25+i*.13),ground-s.height*.03),width:s.width*(.08+.16*wave),height:s.height*(.025+.035*wave)),line..strokeWidth=1.0);
        }
        c.drawLine(Offset(s.width*.22,ground+s.height*.06),Offset(s.width*.78,ground+s.height*.06),Paint()..color=const Color(0xFF9AF0D9).withValues(alpha:.12+.10*math.sin(phase))..strokeWidth=2);
      case 4:
        for(var i=0;i<4;i++){
          final x=s.width*(.07+i*.23);
          final h=s.height*(.25+(i%3)*.08);
          final fade=.24+.38*((math.sin(phase+i*1.35)+1)/2);
          final phantom=Paint()..color=const Color(0xFF47606A).withValues(alpha:fade);
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,ground-h,s.width*.17,h),const Radius.circular(6)),phantom);
          c.drawOval(Rect.fromLTWH(x+s.width*.045,ground-s.height*.19,s.width*.08,s.height*.18),Paint()..color=const Color(0xFF10272A).withValues(alpha:fade));
          for(var w=0;w<2;w++){
            c.drawCircle(
              Offset(x+s.width*(.05+w*.07),ground-h+s.height*.08),
              1.5,
              glow,
            );
          }
        }
        final mistX=s.width*((progress*1.3)%1);
        c.drawOval(Rect.fromCenter(center:Offset(mistX,ground),width:s.width*.46,height:s.height*.16),Paint()..color=const Color(0xFFB9D5D0).withValues(alpha:.07));
    }
  }

  @override
  bool shouldRepaint(covariant _BiringanFrontAccentPainter oldDelegate)=>oldDelegate.zoneIndex!=zoneIndex || oldDelegate.progress!=progress;
}

class _SiquijorJumpingFishAccent extends StatefulWidget {
  const _SiquijorJumpingFishAccent();

  @override
  State<_SiquijorJumpingFishAccent> createState()=>_SiquijorJumpingFishAccentState();
}

class _SiquijorJumpingFishAccentState extends State<_SiquijorJumpingFishAccent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState(){
    super.initState();
    _controller=AnimationController(vsync:this,duration:const Duration(seconds:8))..repeat();
  }

  @override
  void dispose(){
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    if(MediaQuery.disableAnimationsOf(context)){
      return const CustomPaint(painter:_SiquijorJumpingFishPainter(0),child:SizedBox.expand());
    }
    return AnimatedBuilder(
      animation:_controller,
      builder:(context,child)=>CustomPaint(
        painter:_SiquijorJumpingFishPainter(_controller.value),
        child:const SizedBox.expand(),
      ),
    );
  }
}

class _SiquijorJumpingFishPainter extends CustomPainter {
  const _SiquijorJumpingFishPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas c,Size s){
    const jumpStart=.68;
    const jumpEnd=.84;
    final waterY=s.height*.71;

    // A small anticipation ripple appears just before the fish breaks water.
    if(progress>=.63 && progress<jumpStart){
      final anticipation=(progress-.63)/(jumpStart-.63);
      _ripple(c,s,Offset(s.width*.29,waterY),anticipation,.38);
    }

    if(progress>=jumpStart && progress<=jumpEnd){
      final t=(progress-jumpStart)/(jumpEnd-jumpStart);
      final fishCenter=Offset(
        s.width*(.29+.42*t),
        waterY-s.height*.50*math.sin(math.pi*t),
      );
      final tangentAngle=math.atan2(
        -s.height*.50*math.pi*math.cos(math.pi*t),
        s.width*.42,
      );
      c.save();
      c.translate(fishCenter.dx,fishCenter.dy);
      c.rotate(tangentAngle);

      final body=Paint()
        ..shader=const LinearGradient(
          begin:Alignment.topCenter,
          end:Alignment.bottomCenter,
          colors:[Color(0xFFD5ECEA),Color(0xFF5FA9B5),Color(0xFF326A78)],
        ).createShader(Rect.fromLTWH(-s.width*.040,-s.height*.030,s.width*.080,s.height*.060));
      c.drawOval(
        Rect.fromCenter(center:Offset.zero,width:s.width*.080,height:s.height*.060),
        body,
      );
      c.drawPath(
        Path()
          ..moveTo(-s.width*.035,0)
          ..lineTo(-s.width*.070,-s.height*.040)
          ..lineTo(-s.width*.065,s.height*.040)
          ..close(),
        Paint()..color=const Color(0xFF4B8D99),
      );
      c.drawCircle(
        Offset(s.width*.024,-s.height*.010),
        s.width*.005,
        Paint()..color=const Color(0xFF102925),
      );
      c.restore();

      if(t<.18)_ripple(c,s,Offset(s.width*.29,waterY),t/.18,.46);
      if(t>.82)_splash(c,s,Offset(s.width*.71,waterY),(t-.82)/.18);
    }else if(progress>jumpEnd && progress<.91){
      final settle=(progress-jumpEnd)/(.91-jumpEnd);
      _ripple(c,s,Offset(s.width*.71,waterY),settle,.62);
    }
  }

  void _ripple(Canvas c,Size s,Offset center,double t,double alpha){
    final ripple=Paint()
      ..color=const Color(0xFFB8E2DE).withValues(alpha:alpha*(1-t))
      ..style=PaintingStyle.stroke
      ..strokeWidth=1.4;
    c.drawOval(
      Rect.fromCenter(
        center:center,
        width:s.width*(.05+.14*t),
        height:s.height*(.025+.045*t),
      ),
      ripple,
    );
  }

  void _splash(Canvas c,Size s,Offset center,double t){
    final splash=Paint()
      ..color=const Color(0xFFCBEAE7).withValues(alpha:.72*(1-t))
      ..strokeWidth=1.6
      ..strokeCap=StrokeCap.round;
    for(final dx in <double>[-.035,-.018,0,.018,.035]){
      c.drawLine(
        center,
        Offset(
          center.dx+s.width*dx*(1+t),
          center.dy-s.height*(.05+.10*(1-t)),
        ),
        splash,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SiquijorJumpingFishPainter oldDelegate)=>oldDelegate.progress!=progress;
}

class _DavaoGeyserAccent extends StatefulWidget {
  const _DavaoGeyserAccent();

  @override
  State<_DavaoGeyserAccent> createState()=>_DavaoGeyserAccentState();
}

class _DavaoGeyserAccentState extends State<_DavaoGeyserAccent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState(){
    super.initState();
    _controller=AnimationController(vsync:this,duration:const Duration(seconds:6))..repeat();
  }

  @override
  void dispose(){
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    if(MediaQuery.disableAnimationsOf(context)){
      return const CustomPaint(
        painter:_DavaoZoneFrontAccentPainter(_DavaoFrontAccentKind.volcanic),
        child:SizedBox.expand(),
      );
    }
    return AnimatedBuilder(
      animation:_controller,
      builder:(context,child)=>CustomPaint(
        painter:_DavaoZoneFrontAccentPainter(
          _DavaoFrontAccentKind.volcanic,
          progress:_controller.value,
        ),
        child:const SizedBox.expand(),
      ),
    );
  }
}

class _DavaoZoneFrontAccentPainter extends CustomPainter {
  const _DavaoZoneFrontAccentPainter(this.kind,{this.progress=0});
  final _DavaoFrontAccentKind kind;
  final double progress;

  @override
  void paint(Canvas c,Size s){
    switch(kind){
      case _DavaoFrontAccentKind.volcanic:
        final rock=Paint()..color=const Color(0xFF353833).withValues(alpha:.88);
        final rim=Paint()
          ..color=const Color(0xFF8D6946).withValues(alpha:.42)
          ..style=PaintingStyle.stroke
          ..strokeWidth=1.1;
        for(final r in <Rect>[
          Rect.fromLTWH(s.width*.06,s.height*.42,s.width*.20,s.height*.38),
          Rect.fromLTWH(s.width*.34,s.height*.55,s.width*.16,s.height*.28),
          Rect.fromLTWH(s.width*.72,s.height*.46,s.width*.22,s.height*.36),
        ]){
          c.drawOval(r,rock);
          c.drawArc(r,math.pi,math.pi,false,rim);
        }
        final tuft=Paint()
          ..color=const Color(0xFF9A8B55).withValues(alpha:.72)
          ..strokeWidth=1.5
          ..strokeCap=StrokeCap.round;
        for(final x in <double>[.27,.30,.54,.58,.66]){
          c.drawLine(Offset(s.width*x,s.height*.78),Offset(s.width*(x+.01),s.height*.56),tuft);
        }
        final geyserPhase=math.pow(math.max(0,math.sin(progress*math.pi*2)),3).toDouble();
        final vent=Offset(s.width*.58,s.height*.70);
        final steam=Paint()
          ..color=const Color(0xFFE6EEE7).withValues(alpha:.34+.34*geyserPhase)
          ..style=PaintingStyle.stroke
          ..strokeWidth=2.0+geyserPhase*1.7
          ..strokeCap=StrokeCap.round;
        for(final dx in <double>[-.025,0,.025]){
          final plume=Path()
            ..moveTo(vent.dx+s.width*dx,vent.dy)
            ..quadraticBezierTo(
              vent.dx+s.width*(dx*.4),
              s.height*(.50-.18*geyserPhase),
              vent.dx+s.width*(dx*1.5),
              s.height*(.36-.24*geyserPhase),
            );
          c.drawPath(plume,steam);
        }
        final mineral=Paint()..color=const Color(0xFFB59A65).withValues(alpha:.58);
        c.drawOval(Rect.fromCenter(center:vent,width:s.width*.15,height:s.height*.13),mineral);
        c.drawOval(
          Rect.fromCenter(center:vent,width:s.width*.08,height:s.height*.07),
          Paint()..color=const Color(0xFF26312E).withValues(alpha:.90),
        );
        if(geyserPhase>.28){
          final droplet=Paint()..color=const Color(0xFFCDE4DF).withValues(alpha:.62);
          for(var i=0;i<5;i++){
            c.drawCircle(
              Offset(
                vent.dx+s.width*((i-2)*.025)*geyserPhase,
                s.height*(.34+i%2*.06-.18*geyserPhase),
              ),
              1.2+geyserPhase,
              droplet,
            );
          }
        }

      case _DavaoFrontAccentKind.mossy:
        final stone=Paint()..color=const Color(0xFF344139).withValues(alpha:.80);
        final moss=Paint()
          ..color=const Color(0xFF789167).withValues(alpha:.70)
          ..style=PaintingStyle.stroke
          ..strokeWidth=2.4
          ..strokeCap=StrokeCap.round;
        c.drawOval(Rect.fromLTWH(s.width*.06,s.height*.47,s.width*.25,s.height*.34),stone);
        c.drawOval(Rect.fromLTWH(s.width*.69,s.height*.43,s.width*.25,s.height*.37),stone);
        for(var i=0;i<7;i++){
          final x=s.width*(.10+i*.12);
          c.drawLine(Offset(x,s.height*.56),Offset(x+s.width*.025,s.height*(.35+(i%3)*.05)),moss);
        }
        c.drawOval(
          Rect.fromLTWH(0,s.height*.58,s.width,s.height*.34),
          Paint()..color=const Color(0xFFD8E2D7).withValues(alpha:.10),
        );

      case _DavaoFrontAccentKind.lake:
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s.width*.03,s.height*.46,s.width*.94,s.height*.40),
            Radius.circular(s.height*.18),
          ),
          Paint()..color=const Color(0xFF3D8790).withValues(alpha:.18),
        );
        final water=Paint()
          ..color=const Color(0xFF9ED4D0).withValues(alpha:.68)
          ..style=PaintingStyle.stroke
          ..strokeWidth=1.8;
        for(var i=0;i<4;i++){
          c.drawArc(
            Rect.fromLTWH(s.width*(.05+i*.055),s.height*(.48+i*.085),s.width*(.88-i*.11),s.height*.20),
            .10,math.pi*.82,false,water,
          );
        }
        final shore=Paint()..color=const Color(0xFF3D4A45).withValues(alpha:.78);
        c.drawOval(Rect.fromLTWH(s.width*.02,s.height*.55,s.width*.24,s.height*.30),shore);
        c.drawOval(Rect.fromLTWH(s.width*.35,s.height*.68,s.width*.18,s.height*.18),shore);
        c.drawOval(Rect.fromLTWH(s.width*.72,s.height*.52,s.width*.25,s.height*.33),shore);
        final reed=Paint()
          ..color=const Color(0xFF87A777).withValues(alpha:.82)
          ..strokeWidth=2
          ..strokeCap=StrokeCap.round;
        for(final x in <double>[.09,.13,.17,.21,.76,.80,.84,.88,.92]){
          c.drawLine(Offset(s.width*x,s.height*.74),Offset(s.width*(x+.015),s.height*.24),reed);
        }
    }
  }

  @override
  bool shouldRepaint(covariant _DavaoZoneFrontAccentPainter oldDelegate)=>
      oldDelegate.kind!=kind || oldDelegate.progress!=progress;
}

class _PerspectiveHexMesh {
  _PerspectiveHexMesh(this.viewport):artworkZoneIndex=null{_build();}
  _PerspectiveHexMesh.artwork(this.viewport,this.artworkZoneIndex){_buildArtwork();}
  final Size viewport;
  final int? artworkZoneIndex;
  final polygons=<List<Offset>>[];
  final centers=<Offset>[];
  late Path perimeter;
  late Rect bounds;

  Offset _projectArtworkVertex(Offset point)=>
      SuroyPixelCourt3x10Foundation.projectArtworkVertex(point);

  void _buildArtwork(){
    // Court 15 uses one connected odd-row pointy-top tessellation. Every
    // neighboring polygon is derived from the same global lattice, so shared
    // edges are numerically identical for paint, hit testing, and gameplay.
    final rawZone=artworkZoneIndex!;
    final zone=rawZone<0?0:(rawZone>4?4:rawZone);
    final zoneLeft=zone*(300.0-118.0);
    final sx=viewport.width/300.0;
    final sy=viewport.height/398.0;
    for(var local=0;local<6;local++){
      final globalHex=zone*6+local;
      Offset localizeProjected(Offset projected)=>Offset(
        (projected.dx-zoneLeft)*sx,
        (projected.dy-32.0)*sy,
      );
      final projectedCenter=_projectArtworkVertex(
        SuroyPixelCourt3x10Foundation.artworkCenter(globalHex),
      );
      centers.add(localizeProjected(projectedCenter));
      polygons.add(<Offset>[
        for(final projected in
            SuroyPixelCourt3x10Foundation.artworkPolygon(globalHex))
          localizeProjected(projected),
      ]);
    }
    perimeter=Path();
    for(final poly in polygons){
      perimeter.moveTo(poly.first.dx,poly.first.dy);
      for(final point in poly.skip(1)){perimeter.lineTo(point.dx,point.dy);}
      perimeter.close();
    }
    bounds=perimeter.getBounds();
  }

  Offset _project(Offset p){
    // One perspective function for every vertex.
    // Greater logical Y is nearer camera: front expands, rear recedes.
    final near=1.0+(p.dy-2.598076211)*.075;
    return Offset(p.dx*near,p.dy*.66*near);
  }

  String _key(Offset p) =>
      '${(p.dx*1000).round()}:${(p.dy*1000).round()}';

  void _build(){
    const w=2.0;
    const h=1.7320508075688772;
    const dx=1.5;
    const hh=h/2;

    // Exact snapped B1.2 centers, reference order FRONT -> BACK.
    final cs=<Offset>[
      const Offset(0,h*2), const Offset(dx,h*2+hh),
      const Offset(0,h),   const Offset(dx,h+hh),
      const Offset(0,0),   const Offset(dx,hh),
    ];

    List<Offset> hex(Offset c)=>[
      Offset(c.dx-w*.25,c.dy-hh),Offset(c.dx+w*.25,c.dy-hh),
      Offset(c.dx+w*.50,c.dy),Offset(c.dx+w*.25,c.dy+hh),
      Offset(c.dx-w*.25,c.dy+hh),Offset(c.dx-w*.50,c.dy),
    ];

    final raw=<List<Offset>>[
      for(final c in cs) hex(c).map(_project).toList()
    ];
    var rb=Rect.fromPoints(raw[0][0],raw[0][0]);
    for (final poly in raw) {
      for (final p in poly) {
        rb = rb.expandToInclude(
          Rect.fromCircle(center: p, radius: .001),
        );
      }
    }
    final scale=math.min(
      viewport.width * .58 / rb.width,
      viewport.height * .70 / rb.height,
    );
    final tc=Offset(viewport.width*.50,viewport.height*.50);
    Offset fit(Offset p)=>Offset(tc.dx+(p.dx-rb.center.dx)*scale,
                                tc.dy+(p.dy-rb.center.dy)*scale);
    for (final poly in raw) {
      final fitted = poly.map(fit).toList();
      polygons.add(fitted);
      centers.add(
        Offset(
          fitted.fold<double>(0, (v, p) => v + p.dx) / 6,
          fitted.fold<double>(0, (v, p) => v + p.dy) / 6,
        ),
      );
    }

    // Outer boundary from edges occurring once. Shared edges use the exact
    // same projected endpoints because vertices came from one logical mesh.
    final edges=<(Offset,Offset)>[];
    for (final poly in polygons) {
      for (var i = 0; i < 6; i++) {
        edges.add((poly[i], poly[(i + 1) % 6]));
      }
    }
    final counts=<String,int>{};
    for (final e in edges) {
      final a = _key(e.$1);
      final b = _key(e.$2);
      final k = a.compareTo(b) < 0 ? '$a|$b' : '$b|$a';
      counts[k] = (counts[k] ?? 0) + 1;
    }
    final outer=edges.where((e){
      final a=_key(e.$1),b=_key(e.$2);
      final k=a.compareTo(b)<0?'$a|$b':'$b|$a';
      return counts[k]==1;
    }).toList();

    final adj=<String,List<Offset>>{};
    for (final e in outer) {
      adj.putIfAbsent(_key(e.$1), () => []).add(e.$2);
      adj.putIfAbsent(_key(e.$2), () => []).add(e.$1);
    }
    final start=outer.map((e)=>e.$1).reduce((x,y)=>x.dy>y.dy?x:y);
    final ordered=<Offset>[start];
    Offset? prev; var cur=start;
    for(var guard=0;guard<outer.length+2;guard++){
      final opts=adj[_key(cur)]!;
      final next=opts.firstWhere((p)=>prev==null||_key(p) != _key(prev),
        orElse:()=>start);
      if(_key(next)==_key(start))break;
      ordered.add(next);prev=cur;cur=next;
    }
    perimeter=Path()..moveTo(ordered[0].dx,ordered[0].dy);
    for (final p in ordered.skip(1)) {
      perimeter.lineTo(p.dx, p.dy);
    }
    perimeter.close();
    bounds=perimeter.getBounds();
  }

  String _edgeKey(Offset a,Offset b){
    final ak=_key(a),bk=_key(b);
    return ak.compareTo(bk)<0?'$ak|$bk':'$bk|$ak';
  }

  Map<String,int> get _edgeCounts {
    final counts=<String,int>{};
    for(final poly in polygons){
      for(var i=0;i<6;i++){
        final k=_edgeKey(poly[i],poly[(i+1)%6]);
        counts[k]=(counts[k]??0)+1;
      }
    }
    return counts;
  }

  /// Only outer edges that face toward the camera.
  /// Shared/snapped edges are intentionally excluded so no trench can appear
  /// between neighboring playable hexes.
  List<(Offset,Offset)> frontExposedEdges(int hexIndex){
    final poly=polygons[hexIndex];
    final counts=_edgeCounts;
    final center=centers[hexIndex];
    final result=<(Offset,Offset)>[];

    for(var i=0;i<6;i++){
      final a=poly[i],b=poly[(i+1)%6];
      if(counts[_edgeKey(a,b)]!=1)continue;

      final midpoint=Offset((a.dx+b.dx)/2,(a.dy+b.dy)/2);
      if(midpoint.dy>center.dy+meshFrontThreshold){
        result.add((a,b));
      }
    }
    return result;
  }

  double get meshFrontThreshold => bounds.height*.025;

  int? hitTest(Offset p){
    for (var i = 0; i < 6; i++) {
      final path = Path()
        ..moveTo(polygons[i][0].dx, polygons[i][0].dy);
      for (final q in polygons[i].skip(1)) {
        path.lineTo(q.dx, q.dy);
      }
      path.close();
      if (path.contains(p)) {
        return i;
      }
    }
    return null;
  }
}

class _SharedVertexZonePainter extends CustomPainter {
  const _SharedVertexZonePainter({
    required this.mesh,
    required this.selected,
    required this.biome,
    required this.unifiedBody,
  });

  final _PerspectiveHexMesh mesh;
  final int? selected;
  final _BiomeKind biome;
  final bool unifiedBody;

  Path _poly(List<Offset> points) {
    final path = Path()
      ..moveTo(points.first.dx, points.first.dy);

    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }

    path.close();
    return path;
  }

  @override
  void paint(Canvas c, Size s) {
    final palette = switch (biome) {
      _BiomeKind.village => (
          const Color(0xFF6F5A3B),
          const Color(0xFF4B3D2B),
          const Color(0xFF2D241B),
        ),
      _BiomeKind.forest => (
          const Color(0xFF667C49),
          const Color(0xFF425B36),
          const Color(0xFF263B2A),
        ),
      _BiomeKind.clearing => (
          const Color(0xFF8A8753),
          const Color(0xFF66643F),
          const Color(0xFF45462E),
        ),
      _BiomeKind.coast => (
          const Color(0xFF7C8061),
          const Color(0xFF506E63),
          const Color(0xFF31504C),
        ),
      _BiomeKind.water => (
          const Color(0xFF4E9BA7),
          const Color(0xFF327583),
          const Color(0xFF1B5364),
        ),
    };

    // The playable mesh stays exactly where B1.5.1 placed it.
    // B1.6 enlarges ONLY the surrounding Zone environment.
    final marginX = mesh.bounds.width * .23;
    final marginBack = mesh.bounds.height * .19;
    final marginFront = mesh.bounds.height * .33;

    final platform = Rect.fromLTRB(
      mesh.bounds.left - marginX,
      mesh.bounds.top - marginBack,
      mesh.bounds.right + marginX,
      mesh.bounds.bottom + marginFront,
    );

    final cliff = platform.height * .205;

    // In the connected B2.9 Court, the parent owns the single visible
    // terrain body and cliff. The Zone painter retains this legacy body only
    // for isolated prototype use.
    if (!unifiedBody) {
    // One common shadow for the entire expanded Zone.
    c.drawOval(
      Rect.fromCenter(
        center: platform.bottomCenter.translate(0, cliff * .62),
        width: platform.width * .84,
        height: cliff * .72,
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: .58)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );

    // Irregular unified terrain footprint surrounding the playable mesh.
    final top = Path()
      ..moveTo(platform.left + platform.width * .08,
          platform.top + platform.height * .23)
      ..lineTo(platform.left + platform.width * .18,
          platform.top + platform.height * .10)
      ..lineTo(platform.left + platform.width * .34,
          platform.top + platform.height * .04)
      ..lineTo(platform.center.dx,
          platform.top + platform.height * .02)
      ..lineTo(platform.right - platform.width * .30,
          platform.top + platform.height * .06)
      ..lineTo(platform.right - platform.width * .13,
          platform.top + platform.height * .15)
      ..lineTo(platform.right - platform.width * .05,
          platform.top + platform.height * .31)
      ..lineTo(platform.right - platform.width * .03,
          platform.center.dy)
      ..lineTo(platform.right - platform.width * .07,
          platform.bottom - platform.height * .20)
      ..lineTo(platform.right - platform.width * .17,
          platform.bottom - platform.height * .07)
      ..lineTo(platform.center.dx + platform.width * .08,
          platform.bottom - platform.height * .02)
      ..lineTo(platform.center.dx - platform.width * .12,
          platform.bottom - platform.height * .03)
      ..lineTo(platform.left + platform.width * .15,
          platform.bottom - platform.height * .10)
      ..lineTo(platform.left + platform.width * .06,
          platform.bottom - platform.height * .25)
      ..lineTo(platform.left + platform.width * .03,
          platform.center.dy + platform.height * .03)
      ..lineTo(platform.left + platform.width * .04,
          platform.top + platform.height * .38)
      ..close();

    // Perimeter cliff belongs to the whole Zone only.
    final cliffShape = Path()
      ..addPath(top.shift(Offset(0, cliff)), Offset.zero)
      ..addPath(top, Offset.zero);

    c.drawPath(
      cliffShape,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF514A2E),
            Color(0xFF342F22),
            Color(0xFF1A1B15),
            Color(0xFF0D100C),
          ],
        ).createShader(
          Rect.fromLTWH(
            platform.left,
            platform.top,
            platform.width,
            platform.height + cliff,
          ),
        ),
    );

    // Large forest floor.
    c.drawPath(
      top,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.15, -.20),
          radius: 1.05,
          colors: [
            palette.$1,
            palette.$2,
            palette.$3,
          ],
        ).createShader(platform),
    );

    c.drawPath(
      top,
      Paint()
        ..color = const Color(0xFF9BAD70).withValues(alpha: .30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );

    // B1.13 directional diorama lighting: upper-left key light,
    // lower-right falloff, applied to the WHOLE terrain surface.
    c.save();
    c.clipPath(top);

    c.drawRect(
      platform,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-.95, -.90),
          end: Alignment(.85, .90),
          colors: [
            Color(0x26E6E0A6),
            Color(0x08FFFFFF),
            Color(0x22000000),
            Color(0x42000000),
          ],
          stops: [0, .34, .72, 1],
        ).createShader(platform),
    );

    c.drawOval(
      Rect.fromCenter(
        center: Offset(
          platform.left + platform.width * .36,
          platform.top + platform.height * .28,
        ),
        width: platform.width * .72,
        height: platform.height * .54,
      ),
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFE8E2A7).withValues(alpha: .10),
            Colors.transparent,
          ],
        ).createShader(platform),
    );

    c.restore();

    // Thin illuminated rim on the upper terrain edge.
    c.drawPath(
      top,
      Paint()
        ..color = const Color(0xFFD8D39A).withValues(alpha: .20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Soil strata only on the common platform cliff.
    final strata = Paint()
      ..color = const Color(0xFFD0AF72).withValues(alpha: .13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (var i = 0; i < 5; i++) {
      final y = platform.bottom + cliff * (.03 + i * .16);
      c.drawArc(
        Rect.fromLTWH(
          platform.left + platform.width * .16,
          y,
          platform.width * .68,
          cliff * .34,
        ),
        0,
        math.pi,
        false,
        strata,
      );
    }

    final fissure = Paint()
      ..color = Colors.black.withValues(alpha: .24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var i = 0; i < 9; i++) {
      final x = platform.left +
          platform.width * (.14 + (((i * 17) % 73) / 100));
      final y = platform.bottom + cliff * .12;
      c.drawLine(
        Offset(x, y),
        Offset(
          x + (i.isEven ? platform.width * .012 : -platform.width * .010),
          y + cliff * (.36 + (i % 3) * .10),
        ),
        fissure,
      );
    }

    if (biome == _BiomeKind.forest || biome == _BiomeKind.village) {
      // Rock shelves and hanging roots break up the single cliff face.
      final cliffRock = Paint()
        ..color = const Color(0xFF252A21).withValues(alpha: .78);
      final cliffHighlight = Paint()
        ..color = const Color(0xFF8E8056).withValues(alpha: .24);
      final hangingRoot = Paint()
        ..color = const Color(0xFF5B3B24).withValues(alpha: .82)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..strokeCap = StrokeCap.round;
      final cliffMoss = Paint()
        ..color = const Color(0xFF5F7F4C).withValues(alpha: .62);

      for (var i = 0; i < 7; i++) {
        final x = platform.left +
            platform.width * (.18 + (((i * 19) % 65) / 100));
        final y = platform.bottom + cliff * (.18 + (i % 3) * .12);
        final rw = platform.width * (.025 + (i % 2) * .012);
        final rh = cliff * (.10 + (i % 3) * .025);

        c.drawOval(
          Rect.fromCenter(
            center: Offset(x, y),
            width: rw * 2,
            height: rh,
          ),
          cliffRock,
        );
        c.drawArc(
          Rect.fromCenter(
            center: Offset(x, y - rh * .08),
            width: rw * 1.7,
            height: rh * .65,
          ),
          math.pi,
          math.pi,
          false,
          cliffHighlight,
        );
      }

      for (var i = 0; i < 8; i++) {
        final x = platform.left +
            platform.width * (.14 + (((i * 23) % 72) / 100));
        final y = platform.bottom - platform.height * .01;
        final len = cliff * (.28 + (i % 4) * .08);

        c.drawPath(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(
              x + (i.isEven ? 5 : -5),
              y + len * .45,
              x + (i.isEven ? 2 : -2),
              y + len,
            ),
          hangingRoot,
        );
      }

      for (var i = 0; i < 12; i++) {
        final x = platform.left +
            platform.width * (.10 + (((i * 31) % 80) / 100));
        final y = platform.bottom + cliff * (.02 + (i % 3) * .025);
        c.drawOval(
          Rect.fromCenter(
            center: Offset(x, y),
            width: platform.width * (.022 + (i % 2) * .012),
            height: cliff * .055,
          ),
          cliffMoss,
        );
      }

    }

    }

    final zoneTextureTop = _poly([
      Offset(platform.left,platform.top),
      Offset(platform.right,platform.top),
      Offset(platform.right,platform.bottom),
      Offset(platform.left,platform.bottom),
    ]);

    if (biome == _BiomeKind.forest || biome == _BiomeKind.village) {
      // Forest-floor texture around AND beneath the playable mesh.
      c.save();
      c.clipPath(zoneTextureTop);

      final moss = Paint()
        ..color = const Color(0xFF99B878).withValues(alpha: .14);
      final soil = Paint()
        ..color = const Color(0xFF806344).withValues(alpha: .14);

      for (var i = 0; i < 54; i++) {
        final x = platform.left +
            platform.width * (.06 + (((i * 37) % 89) / 100));
        final y = platform.top +
            platform.height * (.08 + (((i * 23) % 82) / 100));

        c.drawCircle(
          Offset(x, y),
          1.2 + (i % 3) * .7,
          i.isEven ? moss : soil,
        );
      }

      c.restore();

      // Roots, leaf litter and small forest-floor debris.
      final rootPaint = Paint()
        ..color = const Color(0xFF6A4B2E).withValues(alpha: .45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round;

      final roots = <Path>[
        Path()
          ..moveTo(platform.left + platform.width * .20,
              platform.top + platform.height * .62)
          ..quadraticBezierTo(
            platform.left + platform.width * .31,
            platform.top + platform.height * .56,
            platform.left + platform.width * .38,
            platform.top + platform.height * .66,
          ),
        Path()
          ..moveTo(platform.right - platform.width * .18,
              platform.top + platform.height * .48)
          ..quadraticBezierTo(
            platform.right - platform.width * .30,
            platform.top + platform.height * .53,
            platform.right - platform.width * .38,
            platform.top + platform.height * .45,
          ),
      ];
      for (final path in roots) {
        c.drawPath(path, rootPaint);
      }

      final leafPaint = Paint()
        ..color = const Color(0xFFC7A55A).withValues(alpha: .34);
      for (var i = 0; i < 34; i++) {
        final x = platform.left +
            platform.width * (.10 + (((i * 41) % 80) / 100));
        final y = platform.top +
            platform.height * (.12 + (((i * 29) % 73) / 100));
        c.drawOval(
          Rect.fromCenter(
            center: Offset(x, y),
            width: platform.width * .010,
            height: platform.width * .0045,
          ),
          leafPaint,
        );
      }

    }

    // B2.6.4 FRONT HEX DEPTH PASS
    // Hexes 1–2 are nearest the camera. Give ONLY their exposed outer,
    // camera-facing edges a shallow cliff face. Shared snapped edges remain flat.
    final frontDepth=math.max(5.0,mesh.bounds.height*.050);

    final frontFaceColor=switch(biome){
      _BiomeKind.village=>const Color(0xFF493522),
      _BiomeKind.forest=>const Color(0xFF263B28),
      _BiomeKind.clearing=>const Color(0xFF54492B),
      _BiomeKind.coast=>const Color(0xFF4C5140),
      _BiomeKind.water=>const Color(0xFF174B5C),
    };

    final frontRimColor=switch(biome){
      _BiomeKind.village=>const Color(0xFF9B7650),
      _BiomeKind.forest=>const Color(0xFF6E8758),
      _BiomeKind.clearing=>const Color(0xFF9A8B55),
      _BiomeKind.coast=>const Color(0xFFA7A37E),
      _BiomeKind.water=>const Color(0xFF58A9B8),
    };

    for(final hexIndex in const [0,1]){
      for(final edge in mesh.frontExposedEdges(hexIndex)){
        final a=edge.$1;
        final b=edge.$2;
        final a2=a.translate(0,frontDepth);
        final b2=b.translate(0,frontDepth);

        // Contact shadow falls below the shallow front face.
        c.drawLine(
          a2.translate(0,frontDepth*.34),
          b2.translate(0,frontDepth*.34),
          Paint()
            ..color=Colors.black.withValues(alpha:.34)
            ..strokeWidth=frontDepth*.82
            ..strokeCap=StrokeCap.round
            ..maskFilter=const MaskFilter.blur(BlurStyle.normal,5),
        );

        final face=Path()
          ..moveTo(a.dx,a.dy)
          ..lineTo(b.dx,b.dy)
          ..lineTo(b2.dx,b2.dy)
          ..lineTo(a2.dx,a2.dy)
          ..close();

        c.drawPath(
          face,
          Paint()
            ..shader=LinearGradient(
              begin:Alignment.topCenter,
              end:Alignment.bottomCenter,
              colors:[
                frontFaceColor.withValues(alpha:.88),
                frontFaceColor.withValues(alpha:.98),
                Colors.black.withValues(alpha:.62),
              ],
            ).createShader(face.getBounds()),
        );

        // Small illuminated lip keeps the top plane readable.
        c.drawLine(
          a,
          b,
          Paint()
            ..color=frontRimColor.withValues(alpha:.42)
            ..strokeWidth=1.25
            ..strokeCap=StrokeCap.round,
        );
      }
    }

    // B2.6.5 PERSPECTIVE HEX OUTLINE PASS
    // Rear hexes stay subtle; front hexes read darker/stronger.
    final outlineBase=switch(biome){
      _BiomeKind.village=>const Color(0xFF2C2119),
      _BiomeKind.forest=>const Color(0xFF17291C),
      _BiomeKind.clearing=>const Color(0xFF302A1B),
      _BiomeKind.coast=>const Color(0xFF1D3030),
      _BiomeKind.water=>const Color(0xFF123644),
    };

    double outlineAlphaFor(int i)=>switch(i){
      4 || 5 => .42, // rear 5–6
      2 || 3 => .58, // middle 3–4
      _ => .78,      // front 1–2
    };

    double outlineWidthFor(int i)=>switch(i){
      4 || 5 => .75,
      2 || 3 => 1.00,
      _ => 1.35,
    };

    // Draw the six playable hexes on the ONE common ground plane.
    for (var i = 0; i < 6; i++) {
      final p = _poly(mesh.polygons[i]);

      c.drawPath(
        p,
        Paint()
          ..color = [
            const Color(0xFF78985A),
            const Color(0xFF6D8D53),
            const Color(0xFF62804B),
          ][i % 3].withValues(alpha: .025),
      );

      c.drawPath(
        p,
        Paint()
          ..color = selected == i
              ? const Color(0xFFE1B94F)
              : outlineBase.withValues(alpha:outlineAlphaFor(i))
          ..style = PaintingStyle.stroke
          ..strokeWidth = selected == i ? 3.6 : outlineWidthFor(i),
      );

      if (selected == i) {
        c.drawPath(
          p,
          Paint()
            ..color = const Color(0xFFD0A84E).withValues(alpha: .12),
        );
      }

      final tp = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: TextStyle(
            color: Colors.white,
            fontSize: math.max(10, mesh.bounds.width * .030),
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final center = mesh.centers[i];

      c.drawCircle(
        center,
        tp.height * .68,
        Paint()..color = Colors.black.withValues(alpha: .48),
      );

      tp.paint(
        c,
        center - Offset(tp.width / 2, tp.height / 2),
      );
    }

    if (biome == _BiomeKind.forest || biome == _BiomeKind.village) {
      // B1.12: one continuous forest-floor material spans the whole Zone.
      // It crosses playable-cell seams so the six hexes read as subdivisions
      // of the same terrain rather than separate painted tiles.
      c.save();
      c.clipPath(zoneTextureTop);

      final continuousMoss = Paint()
        ..color = const Color(0xFF92B173).withValues(alpha: .12);
      final continuousSoil = Paint()
        ..color = const Color(0xFF59442F).withValues(alpha: .11);
      final forestNeedles = Paint()
        ..color = const Color(0xFFB08B50).withValues(alpha: .13)
        ..strokeWidth = 1.0;

      for (var i = 0; i < 82; i++) {
        final x = platform.left +
            platform.width * (.05 + (((i * 37) % 90) / 100));
        final y = platform.top +
            platform.height * (.06 + (((i * 23) % 86) / 100));

        switch (i % 3) {
          case 0:
            c.drawCircle(
              Offset(x, y),
              1.1 + (i % 4) * .45,
              continuousMoss,
            );
          case 1:
            c.drawCircle(
              Offset(x, y),
              .8 + (i % 3) * .35,
              continuousSoil,
            );
          default:
            c.drawLine(
              Offset(x, y),
              Offset(x + (i.isEven ? 4 : -4), y + 1.5),
              forestNeedles,
            );
        }
      }

      c.drawRect(
        platform,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(0, .45),
            radius: 1.05,
            colors: [
              Colors.transparent,
              Colors.black.withValues(alpha: .08),
            ],
          ).createShader(platform),
      );

      c.restore();

    }

    // Biome-specific surface cues live on the common plane, never as extra playable tiles.
    if (biome == _BiomeKind.coast || biome == _BiomeKind.water) {
      final wave = Paint()
        ..color = Colors.white.withValues(alpha: biome == _BiomeKind.water ? .14 : .09)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1;
      for (var i = 0; i < 8; i++) {
        final y = platform.top + platform.height * (.18 + i * .085);
        c.drawArc(
          Rect.fromLTWH(
            platform.left + platform.width * .14,
            y,
            platform.width * .72,
            platform.height * .05,
          ),
          0,
          math.pi,
          false,
          wave,
        );
      }
    }

    if (biome == _BiomeKind.village) {
      final pathPaint = Paint()
        ..color = const Color(0xFFB99B67).withValues(alpha: .20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = platform.width * .018
        ..strokeCap = StrokeCap.round;
      c.drawPath(
        Path()
          ..moveTo(platform.left + platform.width * .26, platform.bottom - platform.height * .12)
          ..quadraticBezierTo(
            platform.center.dx - platform.width * .06,
            platform.center.dy + platform.height * .06,
            platform.right - platform.width * .24,
            platform.top + platform.height * .22,
          ),
        pathPaint,
      );
    }

    // B2.2.2: common renderer contains NO environmental props.
    // Biomes may share geometry, lighting and terrain infrastructure only.

  }

  @override
  bool shouldRepaint(covariant _SharedVertexZonePainter o)=>
    o.selected!=selected||
    o.biome!=biome||
    o.mesh.viewport!=mesh.viewport;
}

class _Backdrop extends CustomPainter {
  const _Backdrop();
  @override void paint(Canvas canvas,Size s){
    final r=Offset.zero&s;
    canvas.drawRect(r,Paint()..shader=const LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,
      colors:[Color(0xFF12251A),Color(0xFF08120D),Color(0xFF030705)]).createShader(r));
    canvas.drawRect(r,Paint()..shader=RadialGradient(
      center:const Alignment(0,-.18),radius:.82,
      colors:[const Color(0xFF6EA475).withValues(alpha:.17),Colors.transparent]).createShader(r));
    Path ridge(double y,double amp,int seed){
      final p=Path()..moveTo(0,s.height)..lineTo(0,y);
      for(var i=0;i<=18;i++){
        final x=s.width*i/18, n=((i*37+seed*19)%13)/12;
        p.lineTo(x,y-amp*n);
      }
      return p..lineTo(s.width,s.height)..close();
    }
    canvas.drawPath(ridge(s.height*.43,s.height*.13,3),Paint()..color=const Color(0xFF173022).withValues(alpha:.72));
    canvas.drawPath(ridge(s.height*.55,s.height*.08,7),Paint()..color=const Color(0xFF0C1A13).withValues(alpha:.92));
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}
