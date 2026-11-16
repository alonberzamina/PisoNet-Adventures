import '../../presentation/suroy_action_presentation_scope.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/accessibility_motion.dart';
import 'aswang_animation_runtime.dart';
import 'aswang_base_presentation.dart';
import 'aswang_kalmot_presentation.dart';
import 'professional_being_animation_runtime.dart';
import 'tiyanak_animation_runtime.dart';
import 'duwende_animation_runtime.dart';
import 'sirena_animation_runtime.dart';
import 'manananggal_animation_runtime.dart';
import 'manananggal_dagit_presentation.dart';
import 'manananggal_hagupit_presentation.dart';
import 'manananggal_pagaspas_presentation.dart';
import 'manananggal_hit_presentation.dart';
import 'manananggal_summon_presentation.dart';
import 'manananggal_defeat_presentation.dart';
import 'manananggal_victory_presentation.dart';
import 'tikbalang_animation_runtime.dart';
import 'kapre_animation_runtime.dart';
import 'kapre_hampas_presentation.dart';
import 'kapre_usok_presentation.dart';
import 'kapre_hit_presentation.dart';
import 'kapre_summon_presentation.dart';
import 'kapre_defeat_presentation.dart';
import 'kapre_victory_presentation.dart';
import 'tikbalang_sipa_presentation.dart';
import 'tikbalang_ikot_ikot_presentation.dart';
import 'tikbalang_hit_presentation.dart';
import 'tikbalang_summon_presentation.dart';
import 'tikbalang_defeat_presentation.dart';
import 'tikbalang_hagis_sanga_presentation.dart';
import 'tikbalang_victory_presentation.dart';

String beingBattleAsset(String beingId) => 'assets/beings/$beingId.png';

String beingBattleAssetForBody(String beingId, String? bodyPart) {
  if (beingId == 'manananggal') {
    if (bodyPart == 'upper') return 'assets/beings/manananggal_upper.png';
    if (bodyPart == 'lower') return 'assets/beings/manananggal_lower.png';
  }
  return beingBattleAsset(beingId);
}

const double tiyanakRightFrameOccupancyScale=1.28;
const Alignment tiyanakRightFramePivotAlignment=Alignment(0,.792);
const double tiyanakLeftFrameOccupancyScale=1.28;
const Alignment tiyanakLeftFramePivotAlignment=Alignment(0,.792);
const double tiyanakTaeRightFrameOccupancyScale=.93;
const double tiyanakTaeLeftFrameOccupancyScale=1.13;
// Atlas frames already enlarge their occupied transparent-canvas bounds.
// Counter-scale the complete Tiyanak presentation so the visible child
// remains at the roster-approved .60 Court proportion in every state.
const double tiyanakCourtProportionCorrection=.78;
const Key tiyanakTaeProjectileEffectKey=ValueKey('tiyanak_tae_projectile');
const Key tiyanakBakhoEffectKey=ValueKey('tiyanak_bakho_tears');
@Deprecated('Use tiyanakBakhoEffectKey; kept for test and plug-in compatibility.')
const Key tiyanakCryEffectKey=tiyanakBakhoEffectKey;
const Key tiyanakSummonEffectKey=ValueKey('tiyanak_summon_manifestation');
const Key tiyanakHitReactionEffectKey=ValueKey('tiyanak_hit_reaction');
const Key tiyanakDefeatEffectKey=ValueKey('tiyanak_folded_defeat');
const Key tiyanakVictoryEffectKey=ValueKey('tiyanak_victory_stillness');
const Key duwendePitikBatoEffectKey=ValueKey('duwende_pitik_bato_projectile');
const Key duwendePunsoEffectKey=ValueKey('duwende_punso_earth_surge');
const Key duwendeTabiTabiEffectKey=ValueKey('duwende_tabi_tabi_blessing');
const Key sirenaWaterTravelPoseKey=ValueKey('sirena_water_travel_pose');
const Key sirenaMovePoseKey=ValueKey('sirena_move_pose');
const Key manananggalMovePoseKey=ValueKey('manananggal_move_pose');
const Key tikbalangMovePoseKey = ValueKey('tikbalang_move_pose');
const Key kapreMovePoseKey = ValueKey('kapre_move_pose');
const Key kapreHampasEffectKey = ValueKey('kapre_hampas_effect');
const Key kapreHampasPoseKey = ValueKey('kapre_hampas_pose_sequence');
const Key kapreUsokPoseKey = ValueKey('kapre_usok_pose_sequence');
const Key kapreUsokEffectKey = ValueKey('kapre_usok_smoke_effect');
const Key kapreHitPoseKey = ValueKey('kapre_hit_pose_sequence');
const Key kapreHitEffectKey = ValueKey('kapre_hit_impact_effect');
const Key kapreProductionImageKey = ValueKey('kapre_production_image');
const Key kapreSummonEffectKey = ValueKey('kapre_summon_manifestation');
const Key kapreDefeatEffectKey = ValueKey('kapre_defeat_ground_fx');
const Key kapreVictoryEffectKey = ValueKey('kapre_victory_forest_fx');
const Key aswangProductionImageKey = ValueKey('aswang_production_image');
const Key aswangBalatKayoImageKey = ValueKey('aswang_balat_kayo_image');
const Key tikbalangSipaImpactEffectKey = ValueKey('tikbalang_sipa_impact');
const Key tikbalangIkotIkotEffectKey = ValueKey('tikbalang_ikot_ikot_effect');
const Key tikbalangHitEffectKey = ValueKey('tikbalang_hit_effect');
const Key tikbalangSummonEffectKey = ValueKey('tikbalang_summon_effect');
const Key tikbalangDefeatEffectKey = ValueKey('tikbalang_defeat_effect');
const Key tikbalangHagisSangaEffectKey = ValueKey('tikbalang_hagis_sanga_effect');
const Key tikbalangVictoryEffectKey = ValueKey('tikbalang_victory_effect');
const Key manananggalDagitEffectKey=ValueKey('manananggal_dagit_air_slash');
const Key manananggalHagupitEffectKey=ValueKey('manananggal_hagupit_lash_arc');
const Key manananggalPagaspasEffectKey=ValueKey('manananggal_pagaspas_wind_burst');
const Key manananggalHitEffectKey=ValueKey('manananggal_hit_production_fx');
const double manananggalLowerBodyCourtScale=.62;

class BeingBattleFigure extends StatefulWidget {
  const BeingBattleFigure({
    super.key,
    required this.beingId,
    required this.ownerId,
    this.facesRightOverride,
    required this.hp,
    required this.maxHp,
    this.selected = false,
    this.attackPulse = 0,
    this.recoilPulse = 0,
    this.receivedDamage = 0,
    this.movePulse = 0,
    this.moveActive = false,
    this.waterTravelActive = false,
    this.attackId,
    this.onAttackImpact,
    this.defeated = false,
    this.victorious = false,
    this.showHpGauge = true,
    this.summonOnMount = false,
    this.manananggalBodyPart,
    this.balatKayoActive = false,
    this.gabaManifestation = false,
    this.defeatOnMount = false,
    this.size = 74,
  });

  final String beingId;
  final String ownerId;
  /// Null keeps Dula's normal owner-based facing. Suroy may override only the
  /// presentation direction while reusing every existing left/right asset path.
  final bool? facesRightOverride;
  final int hp;
  final int maxHp;
  final bool selected;
  final int attackPulse;
  final int recoilPulse;
  final int receivedDamage;
  final int movePulse;
  final bool moveActive;
  final bool waterTravelActive;
  final String? attackId;
  final VoidCallback? onAttackImpact;
  final bool defeated;
  final bool victorious;
  final bool showHpGauge;
  final bool summonOnMount;
  final String? manananggalBodyPart;
  final bool balatKayoActive;
  /// Suroy-only hostile manifestation presentation.
  /// This affects only the creature artwork layer, never HP/UI or gameplay.
  final bool gabaManifestation;
  /// For a newly-mounted transient defeat snapshot, replay the same normal
  /// defeat controller from frame 0 instead of loading its final pose.
  final bool defeatOnMount;
  final double size;

  @override
  State<BeingBattleFigure> createState() => _BeingBattleFigureState();
}

class _BeingBattleFigureState extends State<BeingBattleFigure>
    with TickerProviderStateMixin {
  SuroyActionPresentationActivity? _actionActivity;
  List<AnimationController> get _finiteActionControllers => [
    _attackController, _recoilController, _defeatController,
    _moveController, _summonController,
  ];
  late final AnimationController _attackController;
  late final AnimationController _recoilController;
  late final AnimationController _idleController;
  late final AnimationController _defeatController;
  late final AnimationController _moveController;
  late final AnimationController _summonController;
  late final AnimationController _victoryController;
  late final Animation<double> _attackShift;
  late final Animation<double> _recoilShift;
  late final Animation<double> _idleWave;
  int _lastImpactPulse=-1;
  bool _motionDisabled=false;
  bool _summonPending=false;
  bool _defeatOnMountPending=false;
  bool _kapreHitFramesPrecached = false;
  bool _kapreSummonFramesPrecached = false;
  bool _kapreDefeatFramesPrecached = false;
  bool _kapreVictoryFramesPrecached = false;
  bool _aswangFramesPrecached = false;

  bool get _facesRight =>
      widget.facesRightOverride ?? widget.ownerId == 'player_a';
  Color get _ownerColor => _facesRight
      ? const Color(0xFFD0A84E)
      : const Color(0xFF5BC3DF);

  @override
  void initState() {
    super.initState();
    _attackController = AnimationController(
      vsync: this,
      duration: ProfessionalBeingAnimationRuntime.durationFor(
        widget.beingId,
        ProfessionalBeingMotion.attack,
      ),
    );
    _recoilController = AnimationController(
      vsync: this,
      duration: widget.beingId=='aswang'
          ?aswangAnimationContracts[AswangAnimationState.hit]!.duration
          :ProfessionalBeingAnimationRuntime.durationFor(
              widget.beingId,
              ProfessionalBeingMotion.hit,
            ),
    );
    _defeatController=AnimationController(
      vsync:this,
      duration:widget.beingId=='tiyanak'
          ?tiyanakAnimationContracts[TiyanakAnimationState.defeat]!.duration
          :widget.beingId=='aswang'
              ?aswangAnimationContracts[AswangAnimationState.defeat]!.duration
              :ProfessionalBeingAnimationRuntime.durationFor(
                  widget.beingId,
                  ProfessionalBeingMotion.defeat,
                ),
    );
    _moveController=AnimationController(
      vsync:this,
      duration:widget.beingId=='tiyanak'
          ?tiyanakAnimationContracts[TiyanakAnimationState.moveNormal]!.duration
          :widget.beingId=='aswang'
              ?aswangAnimationContracts[AswangAnimationState.move]!.duration
              :ProfessionalBeingAnimationRuntime.durationFor(
                  widget.beingId,
                  ProfessionalBeingMotion.move,
                ),
    );
    _summonController=AnimationController(
      vsync:this,
      duration:widget.beingId=='tiyanak'
          ?tiyanakAnimationContracts[TiyanakAnimationState.summon]!.duration
          :widget.beingId=='aswang'
              ?aswangAnimationContracts[AswangAnimationState.summon]!.duration
              :ProfessionalBeingAnimationRuntime.durationFor(
                  widget.beingId,
                  ProfessionalBeingMotion.summon,
                ),
    );
    _victoryController=AnimationController(
      vsync:this,
      duration:widget.beingId=='tiyanak'
          ?tiyanakAnimationContracts[TiyanakAnimationState.victory]!.duration
          :widget.beingId=='aswang'
              ?aswangAnimationContracts[AswangAnimationState.victory]!.duration
              :ProfessionalBeingAnimationRuntime.durationFor(
                  widget.beingId,
                  ProfessionalBeingMotion.victory,
                ),
    );
    _summonPending=widget.summonOnMount;
    _defeatOnMountPending=widget.defeated && widget.defeatOnMount;
    if(widget.defeated && !widget.defeatOnMount)_defeatController.value=1;
    if(widget.victorious){
      _victoryController.value=1;
    }
    final idleMs = widget.beingId=='tiyanak'
        ?tiyanakAnimationContracts[TiyanakAnimationState.idle]!.duration.inMilliseconds
        :widget.beingId=='aswang'
            ?aswangAnimationContracts[AswangAnimationState.idle]!.duration.inMilliseconds
            :ProfessionalBeingAnimationRuntime.durationFor(
                widget.beingId,
                ProfessionalBeingMotion.idle,
              ).inMilliseconds;
    _idleController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: idleMs),
    );
    if(!widget.defeated &&
        !widget.victorious){
      _idleController.repeat(reverse: true);
    }
    _attackShift = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 18), weight: 44),
      TweenSequenceItem(tween: Tween(begin: 18, end: 0), weight: 56),
    ]).animate(CurvedAnimation(parent: _attackController, curve: Curves.easeInOut));
    _recoilShift = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 8), weight: 42),
      TweenSequenceItem(tween: Tween(begin: 8, end: 0), weight: 58),
    ]).animate(CurvedAnimation(parent: _recoilController, curve: Curves.easeOut));
    _idleWave = CurvedAnimation(
      parent: _idleController,
      curve: Curves.easeInOutSine,
    );
    _attackController.addListener(_dispatchTiyanakImpact);
  }

  void _dispatchTiyanakImpact(){
    if(widget.beingId!='tiyanak' || widget.attackId!='tiyanak_kagat' ||
        _attackController.value<
            tiyanakAnimationContracts[TiyanakAnimationState.kagat]!.impactProgress! ||
        _lastImpactPulse==widget.attackPulse){
      return;
    }
    _lastImpactPulse=widget.attackPulse;
    widget.onAttackImpact?.call();
  }

  void _precacheAswangFrames() {
    if (_aswangFramesPrecached || widget.beingId != 'aswang') return;
    _aswangFramesPrecached = true;
    final frameDirection = _facesRight ? 'right' : 'left';
    for (var i = 0; i <= 8; i++) {
      precacheImage(
        AssetImage(
          'assets/beings/aswang_atlas/'
          'aswang_${frameDirection}_${i.toString().padLeft(2, '0')}.png',
        ),
        context,
      );
    }
    precacheImage(
      AssetImage('assets/beings/balat_kayo/balat_kayo_$frameDirection.png'),
      context,
    );
  }

  void _precacheKapreHitFrames() {
    if (_kapreHitFramesPrecached || widget.beingId != 'kapre') {
      return;
    }

    _kapreHitFramesPrecached = true;
    final frameDirection = _facesRight ? 'right' : 'left';

    for (var i = 1; i <= 3; i++) {
      precacheImage(
        AssetImage(
          'assets/beings/kapre_production_atlas/'
          'kapre_${frameDirection}_hit_$i.png',
        ),
        context,
      );
    }
  }

  void _precacheKapreSummonFrames() {
    if (_kapreSummonFramesPrecached || widget.beingId != 'kapre') {
      return;
    }

    _kapreSummonFramesPrecached = true;
    final frameDirection = _facesRight ? 'right' : 'left';

    for (var i = 1; i <= 3; i++) {
      precacheImage(
        AssetImage(
          'assets/beings/kapre_production_atlas/'
          'kapre_${frameDirection}_summon_$i.png',
        ),
        context,
      );
    }
  }

  void _precacheKapreDefeatFrames() {
    if (_kapreDefeatFramesPrecached || widget.beingId != 'kapre') {
      return;
    }

    _kapreDefeatFramesPrecached = true;
    final frameDirection = _facesRight ? 'right' : 'left';

    for (var i = 1; i <= 4; i++) {
      precacheImage(
        AssetImage(
          'assets/beings/kapre_production_atlas/'
          'kapre_${frameDirection}_defeat_$i.png',
        ),
        context,
      );
    }
  }

  void _precacheKapreVictoryFrames() {
    if (_kapreVictoryFramesPrecached || widget.beingId != 'kapre') {
      return;
    }

    _kapreVictoryFramesPrecached = true;
    final frameDirection = _facesRight ? 'right' : 'left';

    for (var i = 1; i <= 4; i++) {
      precacheImage(
        AssetImage(
          'assets/beings/kapre_production_atlas/'
          'kapre_${frameDirection}_victory_$i.png',
        ),
        context,
      );
    }
  }

  @override
  void didChangeDependencies(){
    final nextActivity = SuroyActionPresentationScope.of(context);
    if (!identical(nextActivity, _actionActivity)) {
      _actionActivity?.removeAll(_finiteActionControllers);
      _actionActivity = nextActivity;
      _actionActivity?.addAll(_finiteActionControllers);
    }
    _precacheKapreVictoryFrames();
    _precacheKapreDefeatFrames();
    _precacheKapreSummonFrames();
    _precacheKapreHitFrames();
    super.didChangeDependencies();
    _precacheAswangFrames();
    final disabled=AccessibilityMotion.reduce(context);
    if(disabled!=_motionDisabled){
      _motionDisabled=disabled;
      if(disabled){
        _idleController.stop();
        _idleController.value=0;
      }else if(!widget.defeated &&
          !widget.victorious){
        _idleController.repeat(reverse: true);
      }
    }
    if(_defeatOnMountPending){
      _defeatOnMountPending=false;
      _idleController.stop();
      _defeatController.value=0;
      AccessibilityMotion.playOrComplete(
        _defeatController,
        reduceMotion:_motionDisabled,
      );
    }
    if(_summonPending){
      _summonPending=false;
      AccessibilityMotion.playOrComplete(
        _summonController,
        reduceMotion:_motionDisabled,
      );
    }
  }

  void _playAttackPresentation(){
    final tiyanakAttackState=widget.attackId=='tiyanak_kagat'
        ?TiyanakAnimationState.kagat
        :widget.attackId=='tiyanak_tae_throw'
            ?TiyanakAnimationState.taeThrow
            :widget.attackId=='tiyanak_cry'
                ?TiyanakAnimationState.cry
                :null;
    _attackController.duration=widget.beingId=='tiyanak' && tiyanakAttackState!=null
        ?tiyanakAnimationContracts[tiyanakAttackState]!.duration
        :widget.beingId=='aswang' && widget.attackId=='aswang_claw'
            ?aswangAnimationContracts[AswangAnimationState.kalmot]!.duration
        :widget.beingId=='aswang' && widget.attackId=='aswang_pounce'
            ?aswangAnimationContracts[AswangAnimationState.tikTik]!.duration
        :widget.beingId=='duwende' && widget.attackId=='duwende_stone_toss'
            ?duwendeAnimationContracts[DuwendeAnimationState.pitikBato]!.duration
        :widget.beingId=='duwende' && widget.attackId=='duwende_earth_ripple'
            ?duwendeAnimationContracts[DuwendeAnimationState.punso]!.duration
        :widget.beingId=='duwende' && widget.attackId=='duwende_tabi_tabi_po'
            ?duwendeAnimationContracts[DuwendeAnimationState.tabiTabiPo]!.duration
        :widget.beingId=='sirena' && widget.attackId=='sirena_claw'
            ?sirenaAnimationContracts[SirenaAnimationState.buntotHampas]!.duration
        :widget.beingId=='sirena' && widget.attackId=='sirena_water_lash'
            ?sirenaAnimationContracts[SirenaAnimationState.flashFlood]!.duration
        :widget.beingId=='sirena' && widget.attackId=='sirena_luring_song'
            ?sirenaAnimationContracts[SirenaAnimationState.luringSong]!.duration
        :widget.beingId=='manananggal' && widget.attackId=='manananggal_talon_slash'
            ?manananggalAnimationContracts[ManananggalAnimationState.dagit]!.duration
        :widget.beingId=='manananggal' && widget.attackId=='manananggal_viscera_lash'
            ?manananggalAnimationContracts[ManananggalAnimationState.hagupit]!.duration
        :widget.beingId=='manananggal' && widget.attackId=='manananggal_pagaspas'
            ?manananggalAnimationContracts[ManananggalAnimationState.pagaspas]!.duration
        :ProfessionalBeingAnimationRuntime.durationFor(
            widget.beingId,
            ProfessionalBeingMotion.attack,
          );
    _attackController.value=0;
    AccessibilityMotion.playOrComplete(
      _attackController,
      reduceMotion:_motionDisabled,
    );
  }

  @override
  void didUpdateWidget(covariant BeingBattleFigure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.attackPulse != oldWidget.attackPulse && widget.attackPulse>0) {
      _playAttackPresentation();
    }
    if (widget.recoilPulse != oldWidget.recoilPulse) {
      if(widget.beingId=='tiyanak'){
        final hitState=widget.receivedDamage>=20
            ?TiyanakAnimationState.hitHeavy
            :TiyanakAnimationState.hitLight;
        _recoilController.duration=tiyanakAnimationContracts[hitState]!.duration;
      }else if(widget.beingId=='aswang'){
        _recoilController.duration=
            aswangAnimationContracts[AswangAnimationState.hit]!.duration;
      }
      AccessibilityMotion.playOrComplete(
        _recoilController,
        reduceMotion:_motionDisabled,
      );
    }
    if(widget.movePulse!=oldWidget.movePulse && widget.movePulse>0){
      if(widget.beingId=='aswang'){
        _moveController.duration=
            aswangAnimationContracts[AswangAnimationState.move]!.duration;
      }else if(widget.beingId=='sirena'){
        _moveController.duration=sirenaAnimationContracts[
          widget.waterTravelActive
              ?SirenaAnimationState.waterTravel
              :SirenaAnimationState.move
        ]!.duration;
      }else if(widget.beingId=='manananggal'){
        _moveController.duration=manananggalAnimationContracts[
          ManananggalAnimationState.move
        ]!.duration;
      }else if(widget.beingId=='tikbalang'){
        _moveController.duration=tikbalangAnimationContracts[
          TikbalangAnimationState.move
        ]!.duration;
      }
      AccessibilityMotion.playOrComplete(
        _moveController,
        reduceMotion:_motionDisabled,
      );
    }
    if(widget.defeated && !oldWidget.defeated){
      _idleController.stop();
      AccessibilityMotion.playOrComplete(
        _defeatController,
        reduceMotion:_motionDisabled,
      );
    }
    if(widget.victorious &&
        !oldWidget.victorious && !widget.defeated){
      _idleController.stop();
      AccessibilityMotion.playOrComplete(
        _victoryController,
        reduceMotion:_motionDisabled,
      );
    }else if(!widget.victorious &&
        oldWidget.victorious && !widget.defeated){
      _victoryController.reset();
      if(!_motionDisabled)_idleController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _actionActivity?.removeAll(_finiteActionControllers);
    _attackController.dispose();
    _recoilController.dispose();
    _idleController.dispose();
    _defeatController.dispose();
    _moveController.dispose();
    _summonController.dispose();
    _victoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hpRatio = widget.maxHp <= 0
        ? 0.0
        : (widget.hp / widget.maxHp).clamp(0.0, 1.0);
    final direction = _facesRight ? 1.0 : -1.0;

    return AnimatedBuilder(
      animation: Listenable.merge([
        _attackController,
        _recoilController,
        _idleController,
        _defeatController,
        _moveController,
        _summonController,
        _victoryController,
      ]),
      builder: (context, child) {
        final combatAnimating =
            _attackController.isAnimating ||
            _recoilController.isAnimating ||
            _summonController.isAnimating ||
            _defeatController.isAnimating ||
            _victoryController.isAnimating ||
            _moveController.isAnimating ||
            widget.moveActive;
        final idleAmount = combatAnimating || _motionDisabled
            ?0.0
            :_idleWave.value;
        final idleProfile = switch (widget.beingId) {
          'manananggal' => (rise: 4.0, sway: 1.8, scale: .018),
          'sirena' => (rise: 3.4, sway: 1.5, scale: .014),
          'duwende' => (rise: 2.0, sway: 1.0, scale: .022),
          'kapre' => (rise: 1.2, sway: .6, scale: .010),
          'tikbalang' => (rise: 1.8, sway: .8, scale: .012),
          _ => (rise: 2.2, sway: 1.1, scale: .016),
        };
        final isTiyanak=widget.beingId=='tiyanak';
        final isAswang=widget.beingId=='aswang';
        final isDuwende=widget.beingId=='duwende';
        final isSirena=widget.beingId=='sirena';
        final isManananggal=widget.beingId=='manananggal';
        final isTikbalang=widget.beingId=='tikbalang';
        final isKapre=widget.beingId=='kapre';

        final movePresentationActive =
            widget.moveActive || _moveController.isAnimating;
                final kapreState = widget.defeated
            ? KapreAnimationState.defeat
            : widget.victorious
            ? KapreAnimationState.victory
            : _summonController.isAnimating
            ? KapreAnimationState.summon
            : _recoilController.isAnimating
            ? KapreAnimationState.hit
            : _attackController.isAnimating &&
                    widget.attackId == 'kapre_heavy_strike'
            ? KapreAnimationState.attack1
            : _attackController.isAnimating &&
                    widget.attackId == 'kapre_smoke_burst'
            ? KapreAnimationState.attack2
            : movePresentationActive
            ? KapreAnimationState.move
            : widget.selected
            ? KapreAnimationState.alert
            : KapreAnimationState.idle;
        final kapreProgress = switch (kapreState) {
          KapreAnimationState.defeat => _defeatController.value,
          KapreAnimationState.victory => _victoryController.value,
          KapreAnimationState.summon => _summonController.value,
          KapreAnimationState.hit => _recoilController.value,
          KapreAnimationState.attack1 => _attackController.value,
          KapreAnimationState.attack2 => _attackController.value,
          KapreAnimationState.move => _moveController.isAnimating
              ? _moveController.value
              : _idleController.value,
          KapreAnimationState.alert => .72,
          KapreAnimationState.idle => _idleController.value,
        };
        final kapreVictoryPresentation =
            isKapre && kapreState == KapreAnimationState.victory
                ? sampleKapreVictoryPresentation(
                    kapreProgress,
                    reduceMotion: _motionDisabled,
                  )
                : null;
        final kapreDefeatPresentation =
            isKapre && kapreState == KapreAnimationState.defeat
                ? sampleKapreDefeatPresentation(
                    kapreProgress,
                    reduceMotion: _motionDisabled,
                  )
                : null;
        final kapreSummonPresentation =
            isKapre && kapreState == KapreAnimationState.summon
                ? sampleKapreSummonPresentation(
                    kapreProgress,
                    reduceMotion: _motionDisabled,
                  )
                : null;
        final kapreHitPresentation =
            isKapre && kapreState == KapreAnimationState.hit
                ? sampleKapreHitPresentation(
                    kapreProgress,
                    reduceMotion: _motionDisabled,
                  )
                : null;
        final kapreHampasPresentation =
            isKapre && kapreState == KapreAnimationState.attack1
                ? sampleKapreHampasPresentation(
                    kapreProgress,
                    facesRight: _facesRight,
                    reduceMotion: _motionDisabled,
                  )
                : null;
        final kapreUsokPresentation =
            isKapre && kapreState == KapreAnimationState.attack2
                ? sampleKapreUsokPresentation(
                    kapreProgress,
                    facesRight: _facesRight,
                    reduceMotion: _motionDisabled,
                  )
                : null;
        final kapreProductionBaseActive =
            isKapre && kapreUsesProductionBaseFrame(kapreState);
        final kapreCleanSummonFrameActive =
            isKapre && kapreState == KapreAnimationState.summon;
        final kapreFrameDirection = _facesRight ? 'right' : 'left';
        final kapreFrameName =
            kapreState == KapreAnimationState.victory
                ? (kapreVictoryPresentation?.pose ?? 'victory_1')
                : kapreState == KapreAnimationState.defeat
                ? (kapreDefeatPresentation?.pose ?? 'defeat_1')
                : kapreState == KapreAnimationState.hit
                ? (kapreHitPresentation?.pose ?? 'hit_1')
                : kapreState == KapreAnimationState.attack2
                ? (kapreUsokPresentation?.pose ?? 'usok_1')
                : kapreState == KapreAnimationState.attack1
                ? (kapreHampasPresentation?.pose ?? 'alert')
                : kapreCleanSummonFrameActive
                    ? (kapreSummonPresentation?.pose ?? 'summon_1')
                    : kaprePoseName(kapreState, kapreProgress);
        final kapreFrameAsset =
            'assets/beings/kapre_production_atlas/'
            'kapre_${kapreFrameDirection}_$kapreFrameName.png';        final kapreFallbackFrameAsset =
            'assets/beings/kapre_production_atlas/'
            'kapre_${kapreFrameDirection}_idle_1.png';

        final kapreMotion = sampleKapreMotion(
          kapreState,
          kapreProgress,
          facesRight: _facesRight,
          reduceMotion: _motionDisabled,
        );
final tikbalangState = widget.defeated
            ? TikbalangAnimationState.defeat
            : widget.victorious
            ? TikbalangAnimationState.victory
            : _summonController.isAnimating
            ? TikbalangAnimationState.summon
            : _recoilController.isAnimating
            ? TikbalangAnimationState.hit
            : _attackController.isAnimating
            &&
                    widget.attackId == 'tikbalang_wild_kick'
                ? TikbalangAnimationState.attack1
                : _attackController.isAnimating
                &&
                    widget.attackId == 'tikbalang_lost_trail'
                ? TikbalangAnimationState.attack2
                : _attackController.isAnimating
                &&
                    widget.attackId == 'tikbalang_branch_throw'
                ? TikbalangAnimationState.special
            : movePresentationActive
            ? TikbalangAnimationState.move
            : widget.selected
            ? TikbalangAnimationState.alert
            : TikbalangAnimationState.idle;
        final tikbalangProgress = switch (tikbalangState) {
          TikbalangAnimationState.defeat => _defeatController.value,
          TikbalangAnimationState.victory => _victoryController.value,
          TikbalangAnimationState.summon => _summonController.value,
          TikbalangAnimationState.hit => _recoilController.value,
          TikbalangAnimationState.attack1 => _attackController.value,
          TikbalangAnimationState.attack2 => _attackController.value,
          TikbalangAnimationState.special => _attackController.value,
          TikbalangAnimationState.move => _moveController.isAnimating
              ? _moveController.value
              : _idleController.value,
          TikbalangAnimationState.alert => .72,
          TikbalangAnimationState.idle => _idleController.value,
        };
        final tikbalangSipaPresentation =
            isTikbalang &&
                    tikbalangState == TikbalangAnimationState.attack1
                ? sampleTikbalangSipaPresentation(
                    tikbalangProgress,
                    facesRight: _facesRight,
                    reduceMotion: _motionDisabled,
                  )
                : null;
        final tikbalangIkotIkotPresentation =
            isTikbalang &&
                    tikbalangState == TikbalangAnimationState.attack2
                ? sampleTikbalangIkotIkotPresentation(
                    tikbalangProgress,
                    facesRight: _facesRight,
                    reduceMotion: _motionDisabled,
                  )
                : null;
        final tikbalangHitPresentation =
            isTikbalang &&
                    tikbalangState == TikbalangAnimationState.hit
                ? sampleTikbalangHitPresentation(
                    tikbalangProgress,
                    facesRight: _facesRight,
                    reduceMotion: _motionDisabled,
                  )
                : null;
        final tikbalangSummonPresentation =
            isTikbalang &&
                    tikbalangState == TikbalangAnimationState.summon
                ? sampleTikbalangSummonPresentation(
                    tikbalangProgress,
                    facesRight: _facesRight,
                    reduceMotion: _motionDisabled,
                  )
                : null;
        final tikbalangDefeatPresentation =
            isTikbalang &&
                    tikbalangState == TikbalangAnimationState.defeat
                ? sampleTikbalangDefeatPresentation(
                    tikbalangProgress,
                    facesRight: _facesRight,
                    reduceMotion: _motionDisabled,
                  )
                : null;
        final tikbalangHagisSangaPresentation =
            isTikbalang &&
                    tikbalangState == TikbalangAnimationState.special
                ? sampleTikbalangHagisSangaPresentation(
                    tikbalangProgress,
                    facesRight: _facesRight,
                    reduceMotion: _motionDisabled,
                  )
                : null;
        final tikbalangVictoryPresentation =
            isTikbalang &&
                    tikbalangState == TikbalangAnimationState.victory
                ? sampleTikbalangVictoryPresentation(
                    tikbalangProgress,
                    facesRight: _facesRight,
                    reduceMotion: _motionDisabled,
                  )
                : null;
        final tikbalangProductionFrameActive =
            isTikbalang &&
            tikbalangUsesProductionBaseFrame(tikbalangState);
        final tikbalangDedicatedRenderActive = isTikbalang;
        final tikbalangFrameDirection = _facesRight ? 'right' : 'left';
        final tikbalangFrameName =
            tikbalangState == TikbalangAnimationState.attack1
            ? (tikbalangSipaPresentation?.pose ?? 'alert')
            : tikbalangState == TikbalangAnimationState.attack2
            ? (tikbalangIkotIkotPresentation?.pose ?? 'alert')
            : tikbalangState == TikbalangAnimationState.hit
            ? (tikbalangHitPresentation?.pose ?? 'alert')
            : tikbalangState == TikbalangAnimationState.summon
            ? (tikbalangSummonPresentation?.pose ?? 'idle_1')
            : tikbalangState == TikbalangAnimationState.defeat
            ? (tikbalangDefeatPresentation?.pose ?? 'idle_1')
            : tikbalangState == TikbalangAnimationState.special
            ? (tikbalangHagisSangaPresentation?.pose ?? 'alert')
            : tikbalangState == TikbalangAnimationState.victory
            ? (tikbalangVictoryPresentation?.pose ?? 'alert')
            : tikbalangUsesProductionBaseFrame(tikbalangState)
            ? tikbalangPoseName(
                tikbalangState,
                tikbalangProgress,
              )
            : switch (tikbalangState) {
                TikbalangAnimationState.summon => 'idle_1',
                TikbalangAnimationState.attack1 => 'alert',
                TikbalangAnimationState.attack2 => 'alert',
                TikbalangAnimationState.special => 'alert',
                TikbalangAnimationState.hit => 'alert',
                TikbalangAnimationState.defeat => 'idle_1',
                TikbalangAnimationState.victory => 'alert',
                TikbalangAnimationState.idle => 'idle_1',
                TikbalangAnimationState.alert => 'alert',
                TikbalangAnimationState.move => 'move_1',
              };
        final tikbalangFrameAsset =
            'assets/beings/tikbalang_production_atlas/'
            'tikbalang_${tikbalangFrameDirection}_$tikbalangFrameName.png';
        final tikbalangFallbackAsset =
            'assets/beings/tikbalang_production_atlas/'
            'tikbalang_${tikbalangFrameDirection}_idle_1.png';
        final tikbalangMotion = sampleTikbalangMotion(
          tikbalangState,
          tikbalangProgress,
          facesRight: _facesRight,
          reduceMotion: _motionDisabled,
        );
final isTiyanakHeavyHit=isTiyanak &&
            _recoilController.isAnimating && widget.receivedDamage>=20;        final isTiyanakSummon=isTiyanak && _summonController.isAnimating;
        final isTiyanakKagat=_attackController.isAnimating &&
            widget.attackId=='tiyanak_kagat';
        final isTiyanakTaeThrow=_attackController.isAnimating &&
            widget.attackId=='tiyanak_tae_throw';
        final isTiyanakCry=_attackController.isAnimating &&
            widget.attackId=='tiyanak_cry';
        final useTiyanakMotion=isTiyanak &&
            !(_attackController.isAnimating &&
                !isTiyanakKagat &&
                !isTiyanakTaeThrow &&
                !isTiyanakCry);
        final tiyanakState=widget.defeated
            ?TiyanakAnimationState.defeat
            :isTiyanak && widget.victorious
            ?TiyanakAnimationState.victory
            :isTiyanakSummon
            ?TiyanakAnimationState.summon
            :_recoilController.isAnimating
            ?(isTiyanakHeavyHit
                ?TiyanakAnimationState.hitHeavy
                :TiyanakAnimationState.hitLight)
            :isTiyanakKagat
                ?TiyanakAnimationState.kagat
                :isTiyanakTaeThrow
                    ?TiyanakAnimationState.taeThrow
                    :isTiyanakCry
                        ?TiyanakAnimationState.cry
                        :_moveController.isAnimating
                        ?TiyanakAnimationState.moveNormal
                        :widget.selected
                            ?TiyanakAnimationState.alert
                            :TiyanakAnimationState.idle;
        final tiyanakProgress=switch(tiyanakState){
          TiyanakAnimationState.defeat=>_defeatController.value,
          TiyanakAnimationState.victory=>_victoryController.value,
          TiyanakAnimationState.summon=>_summonController.value,
          TiyanakAnimationState.kagat=>_attackController.value,
          TiyanakAnimationState.taeThrow=>_attackController.value,
          TiyanakAnimationState.cry=>_attackController.value,
          TiyanakAnimationState.hitLight=>_recoilController.value,
          TiyanakAnimationState.hitHeavy=>_recoilController.value,
          TiyanakAnimationState.moveNormal=>_moveController.value,
          TiyanakAnimationState.alert=>.72,
          TiyanakAnimationState.idle=>_idleController.value,
        };
        final tiyanakMotion=sampleTiyanakMotion(
          tiyanakState,
          tiyanakProgress,
          facesRight:_facesRight,
          reduceMotion:_motionDisabled,
        );
        final aswangState=widget.defeated
            ?AswangAnimationState.defeat
            :widget.victorious
                ?AswangAnimationState.victory
                :_summonController.isAnimating
                    ?AswangAnimationState.summon
                    :_recoilController.isAnimating
                        ?AswangAnimationState.hit
                        :_attackController.isAnimating &&
                                widget.attackId=='aswang_claw'
                            ?AswangAnimationState.kalmot
                            :_attackController.isAnimating &&
                                    widget.attackId=='aswang_pounce'
                                ?AswangAnimationState.tikTik
                                :movePresentationActive
                                    ?AswangAnimationState.move
                                    :widget.selected
                                        ?AswangAnimationState.alert
                                        :AswangAnimationState.idle;
        final aswangProgress=switch(aswangState){
          AswangAnimationState.defeat=>_defeatController.value,
          AswangAnimationState.victory=>_victoryController.value,
          AswangAnimationState.summon=>_summonController.value,
          AswangAnimationState.hit=>_recoilController.value,
          AswangAnimationState.kalmot=>_attackController.value,
          AswangAnimationState.tikTik=>_attackController.value,
          AswangAnimationState.move=>
              _moveController.isAnimating
                  ?_moveController.value
                  :_idleController.value,
          AswangAnimationState.alert=>.72,
          AswangAnimationState.idle=>_idleController.value,
        };
                final aswangBasePresentation=
            isAswang &&
                    (aswangState==AswangAnimationState.idle ||
                     aswangState==AswangAnimationState.alert ||
                     aswangState==AswangAnimationState.move)
                ?sampleAswangBasePresentation(
                    aswangState,
                    aswangProgress,
                    facesRight:_facesRight,
                    reduceMotion:_motionDisabled,
                  )
                :null;
        final aswangKalmotPresentation=
            isAswang && aswangState==AswangAnimationState.kalmot
                ?sampleAswangKalmotPresentation(
                    aswangProgress,
                    facesRight:_facesRight,
                    reduceMotion:_motionDisabled,
                  )
                :null;
final aswangMotion=sampleAswangMotion(
          aswangState,
          aswangProgress,
          facesRight:_facesRight,
          reduceMotion:_motionDisabled,
        );
        final usesAswangFrames=isAswang;
        final aswangFrameIndex=switch(aswangState){
          AswangAnimationState.idle=>aswangBasePresentation?.frameIndex??0,
          AswangAnimationState.alert=>aswangBasePresentation?.frameIndex??1,
          AswangAnimationState.move=>aswangBasePresentation?.frameIndex??2,
          AswangAnimationState.kalmot=>aswangKalmotPresentation?.pose=='existing_04'?4:3,
          AswangAnimationState.tikTik=>aswangProgress<.48?5:6,
          AswangAnimationState.hit=>7,
          AswangAnimationState.defeat=>8,
          AswangAnimationState.summon=>aswangProgress<.55?1:0,
          AswangAnimationState.victory=>1,
        };
        final aswangFrameDirection=_facesRight?'right':'left';
        final aswangKalmotSupplementalAsset=
            aswangKalmotPresentation?.pose=='windup'
                ?'assets/beings/aswang_kalmot_supplemental/aswang_${aswangFrameDirection}_kalmot_windup.png'
                :aswangKalmotPresentation?.pose=='impact'
                    ?'assets/beings/aswang_kalmot_supplemental/aswang_${aswangFrameDirection}_kalmot_impact.png'
                    :null;

        final aswangFrameAsset=
            'assets/beings/aswang_atlas/aswang_${aswangFrameDirection}_'
            '${aswangFrameIndex.toString().padLeft(2,'0')}.png';
        final aswangFallbackFrameAsset=
            'assets/beings/aswang_atlas/aswang_${aswangFrameDirection}_00.png';
        final duwendeState=widget.defeated
            ?DuwendeAnimationState.defeat
            :widget.victorious
                ?DuwendeAnimationState.victory
                :_summonController.isAnimating
                    ?DuwendeAnimationState.summon
                    :_recoilController.isAnimating
                        ?DuwendeAnimationState.hit
                        :_attackController.isAnimating &&
                                widget.attackId=='duwende_stone_toss'
                            ?DuwendeAnimationState.pitikBato
                            :_attackController.isAnimating &&
                                    widget.attackId=='duwende_earth_ripple'
                                ?DuwendeAnimationState.punso
                                :_attackController.isAnimating &&
                                        widget.attackId=='duwende_tabi_tabi_po'
                                    ?DuwendeAnimationState.tabiTabiPo
                                    :_moveController.isAnimating
                                        ?DuwendeAnimationState.move
                                        :widget.selected
                                            ?DuwendeAnimationState.alert
                                            :DuwendeAnimationState.idle;
        final duwendeProgress=switch(duwendeState){
          DuwendeAnimationState.defeat=>_defeatController.value,
          DuwendeAnimationState.victory=>_victoryController.value,
          DuwendeAnimationState.summon=>_summonController.value,
          DuwendeAnimationState.hit=>_recoilController.value,
          DuwendeAnimationState.pitikBato=>_attackController.value,
          DuwendeAnimationState.punso=>_attackController.value,
          DuwendeAnimationState.tabiTabiPo=>_attackController.value,
          DuwendeAnimationState.move=>_moveController.value,
          DuwendeAnimationState.alert=>.72,
          DuwendeAnimationState.idle=>_idleController.value,
        };
        final duwendeMotion=sampleDuwendeMotion(
          duwendeState,
          duwendeProgress,
          facesRight:_facesRight,
          reduceMotion:_motionDisabled,
        );
        final duwendeFrameIndex=switch(duwendeState){
          DuwendeAnimationState.idle=>duwendeProgress<.55?0:1,
          DuwendeAnimationState.alert=>2,
          DuwendeAnimationState.move=>3,
          DuwendeAnimationState.pitikBato=>4,
          DuwendeAnimationState.punso=>5,
          DuwendeAnimationState.tabiTabiPo=>6,
          DuwendeAnimationState.hit=>7,
          DuwendeAnimationState.defeat=>8,
          DuwendeAnimationState.summon=>duwendeProgress<.48?0:2,
          DuwendeAnimationState.victory=>6,
        };
        final duwendeFrameDirection=_facesRight?'right':'left';
        final duwendeFrameAsset=
            'assets/beings/duwende_atlas/duwende_${duwendeFrameDirection}_'
            '${duwendeFrameIndex.toString().padLeft(2,'0')}.png';
        final sirenaState=widget.defeated
            ?SirenaAnimationState.defeat
            :widget.victorious
                ?SirenaAnimationState.victory
                :_summonController.isAnimating
                    ?SirenaAnimationState.summon
                    :_recoilController.isAnimating
                        ?SirenaAnimationState.hit
                        :_attackController.isAnimating &&
                                widget.attackId=='sirena_claw'
                            ?SirenaAnimationState.buntotHampas
                            :_attackController.isAnimating &&
                                    widget.attackId=='sirena_water_lash'
                                ?SirenaAnimationState.flashFlood
                                :_attackController.isAnimating &&
                                        widget.attackId=='sirena_luring_song'
                                    ?SirenaAnimationState.luringSong
                                    :movePresentationActive
                                        ?widget.waterTravelActive
                                            ?SirenaAnimationState.waterTravel
                                            :SirenaAnimationState.move
                                        :widget.selected
                                            ?SirenaAnimationState.alert
                                            :SirenaAnimationState.idle;
        final sirenaProgress=switch(sirenaState){
          SirenaAnimationState.defeat=>_defeatController.value,
          SirenaAnimationState.victory=>_victoryController.value,
          SirenaAnimationState.summon=>_summonController.value,
          SirenaAnimationState.hit=>_recoilController.value,
          SirenaAnimationState.buntotHampas=>_attackController.value,
          SirenaAnimationState.flashFlood=>_attackController.value,
          SirenaAnimationState.luringSong=>_attackController.value,
          SirenaAnimationState.move=>_moveController.value,
          SirenaAnimationState.waterTravel=>_moveController.value,
          SirenaAnimationState.alert=>.72,
          SirenaAnimationState.idle=>_idleController.value,
        };
        final sirenaMotion=sampleSirenaMotion(
          sirenaState,
          sirenaProgress,
          facesRight:_facesRight,
          reduceMotion:_motionDisabled,
        );
        final sirenaFrameIndex=switch(sirenaState){
          SirenaAnimationState.idle=>sirenaProgress<.55?0:1,
          SirenaAnimationState.alert=>2,
          SirenaAnimationState.move=>3,
          SirenaAnimationState.waterTravel=>3,
          SirenaAnimationState.buntotHampas=>4,
          SirenaAnimationState.flashFlood=>5,
          SirenaAnimationState.luringSong=>6,
          SirenaAnimationState.hit=>7,
          SirenaAnimationState.defeat=>8,
          SirenaAnimationState.summon=>sirenaProgress<.48?0:2,
          SirenaAnimationState.victory=>6,
        };
        final sirenaFrameDirection=_facesRight?'right':'left';
        final sirenaFrameAsset=
            'assets/beings/sirena_atlas/sirena_${sirenaFrameDirection}_'
            '${sirenaFrameIndex.toString().padLeft(2,'0')}.png';
        final manananggalState=widget.defeated
            ?ManananggalAnimationState.defeat
            :widget.victorious
                ?ManananggalAnimationState.victory
                :_summonController.isAnimating
                    ?ManananggalAnimationState.summon
                    :_recoilController.isAnimating
                        ?ManananggalAnimationState.hit
                        :_attackController.isAnimating &&
                                widget.attackId=='manananggal_talon_slash'
                            ?ManananggalAnimationState.dagit
                            :_attackController.isAnimating &&
                                    widget.attackId=='manananggal_viscera_lash'
                                ?ManananggalAnimationState.hagupit
                                :_attackController.isAnimating &&
                                        widget.attackId=='manananggal_pagaspas'
                                    ?ManananggalAnimationState.pagaspas
                                    :movePresentationActive
                                        ?ManananggalAnimationState.move
                                        :widget.selected
                                            ?ManananggalAnimationState.alert
                                            :ManananggalAnimationState.idle;
        final manananggalProgress=switch(manananggalState){
          ManananggalAnimationState.defeat=>_defeatController.value,
          ManananggalAnimationState.victory=>_victoryController.value,
          ManananggalAnimationState.summon=>_summonController.value,
          ManananggalAnimationState.hit=>_recoilController.value,
          ManananggalAnimationState.dagit=>_attackController.value,
          ManananggalAnimationState.hagupit=>_attackController.value,
          ManananggalAnimationState.pagaspas=>_attackController.value,
          ManananggalAnimationState.move=>_moveController.value,
          ManananggalAnimationState.alert=>.72,
          ManananggalAnimationState.idle=>_idleController.value,
        };
        final manananggalMotion=sampleManananggalMotion(
          manananggalState,
          manananggalProgress,
          facesRight:_facesRight,
          bodyPart:widget.manananggalBodyPart,
          reduceMotion:_motionDisabled,
        );
        final manananggalVictoryPresentation=
            isManananggal &&
                    manananggalState==ManananggalAnimationState.victory
                ?sampleManananggalVictoryPresentation(manananggalProgress)
                :null;        final manananggalFrameDirection=_facesRight?'right':'left';
        final manananggalUpperFrameName=switch(manananggalState){
          ManananggalAnimationState.idle=>manananggalProgress<.34
              ?'idle_1'
              :manananggalProgress<.67
                  ?'idle_2'
                  :'idle_3',
          ManananggalAnimationState.alert=>'alert',
          ManananggalAnimationState.move=>manananggalProgress<.34
              ?'move_1'
              :manananggalProgress<.67
                  ?'move_2'
                  :'move_3',
          ManananggalAnimationState.dagit=>
              manananggalDagitPoseName(manananggalProgress),
          ManananggalAnimationState.hagupit=>
              manananggalHagupitPoseName(
                manananggalProgress,
                facesRight:_facesRight,
              ),
          ManananggalAnimationState.pagaspas=>
              manananggalPagaspasPoseName(
                manananggalProgress,
                facesRight:_facesRight,
              ),
          ManananggalAnimationState.hit=>
              manananggalHitPoseName(
                manananggalProgress,
                facesRight:_facesRight,
              ),
          ManananggalAnimationState.defeat=>
              manananggalDefeatPoseName(manananggalProgress),
          ManananggalAnimationState.summon=>
              manananggalSummonPoseName(manananggalProgress),
          ManananggalAnimationState.victory=>
              sampleManananggalVictoryPresentation(manananggalProgress).pose,
        };
        final manananggalUpperFrameAsset=
            'assets/beings/manananggal_production_atlas/'
            'manananggal_${manananggalFrameDirection}_$manananggalUpperFrameName.png';
        final manananggalLowerFrameName=switch(manananggalState){
          ManananggalAnimationState.idle=>manananggalProgress<.34
              ?'idle_1'
              :manananggalProgress<.67
                  ?'idle_2'
                  :'idle_3',
          ManananggalAnimationState.alert=>'alert',
          ManananggalAnimationState.hit=>'hit',
          ManananggalAnimationState.summon=>'idle_1',
          ManananggalAnimationState.victory=>
              sampleManananggalVictoryPresentation(manananggalProgress).pose,
          ManananggalAnimationState.move=>'idle_1',
          ManananggalAnimationState.dagit=>'idle_1',
          ManananggalAnimationState.hagupit=>'idle_1',
          ManananggalAnimationState.pagaspas=>'idle_1',
          ManananggalAnimationState.defeat=>'idle_1',
        };
        final manananggalLowerFrameAsset=
            'assets/beings/manananggal_production_atlas/'
            'manananggal_lower_$manananggalLowerFrameName.png';
        final showManananggalDagit=isManananggal &&
            widget.manananggalBodyPart!='lower' &&
            manananggalState==ManananggalAnimationState.dagit;
        final showManananggalHagupit=isManananggal &&
            widget.manananggalBodyPart!='lower' &&
            manananggalState==ManananggalAnimationState.hagupit;
        final showManananggalPagaspas=isManananggal &&
            widget.manananggalBodyPart!='lower' &&
            manananggalState==ManananggalAnimationState.pagaspas;
        final balatKayoAsset =
            'assets/beings/balat_kayo/balat_kayo_$aswangFrameDirection.png';
        final usesTiyanakFrames=isTiyanak && useTiyanakMotion;
        final tiyanakFrameIndex=switch(tiyanakState){
          TiyanakAnimationState.defeat=>0,
          TiyanakAnimationState.victory=>tiyanakProgress<.34?0:1,
          TiyanakAnimationState.summon=>tiyanakProgress<.24
              ?0
              :tiyanakProgress<.46
                  ?3
                  :tiyanakProgress<.62
                      ?2
                      :tiyanakProgress<.78
                          ?1
                          :0,
          TiyanakAnimationState.idle=>tiyanakProgress<.68?0:1,
          TiyanakAnimationState.alert=>2,
          TiyanakAnimationState.moveNormal=>tiyanakProgress<.5?3:4,
          TiyanakAnimationState.kagat=>tiyanakProgress<.34
              ?5
              :tiyanakProgress<.56
                  ?6
                  :tiyanakProgress<.74
                      ?7
                      :8,
          TiyanakAnimationState.taeThrow=>tiyanakProgress<.16
              ?0
              :tiyanakProgress<.32
                  ?1
                  :tiyanakProgress<.48
                      ?2
                      :tiyanakProgress<.58
                          ?3
                          :tiyanakProgress<.76
                              ?4
                              :5,
          TiyanakAnimationState.cry=>tiyanakProgress<.22
              ?0
              :tiyanakProgress<.46
                  ?2
                  :tiyanakProgress<.58
                      ?1
                      :tiyanakProgress<.82
                          ?2
                          :0,
          TiyanakAnimationState.hitLight=>0,
          TiyanakAnimationState.hitHeavy=>0,
        };
        final tiyanakFrameDirection=_facesRight?'right':'left';
        final tiyanakFramePrefix=tiyanakState==TiyanakAnimationState.taeThrow
            ?'tiyanak_tae_$tiyanakFrameDirection'
            :'tiyanak_$tiyanakFrameDirection';
        final tiyanakFrameAsset='assets/beings/${tiyanakFramePrefix}_${tiyanakFrameIndex.toString().padLeft(2,'0')}.png';
        final tiyanakFrameOccupancyScale=tiyanakState==TiyanakAnimationState.taeThrow
            ?(_facesRight
                ?tiyanakTaeRightFrameOccupancyScale
                :tiyanakTaeLeftFrameOccupancyScale)
            :(_facesRight
                ?tiyanakRightFrameOccupancyScale
                :tiyanakLeftFrameOccupancyScale);
        final taeReleaseProgress=tiyanakAnimationContracts[
          TiyanakAnimationState.taeThrow
        ]!.releaseProgress!;
        final showTaeProjectile=isTiyanakTaeThrow &&
            tiyanakProgress>=taeReleaseProgress &&
            tiyanakProgress<.92;
        final cryReleaseProgress=tiyanakAnimationContracts[
          TiyanakAnimationState.cry
        ]!.releaseProgress!;
        final showCryEffect=isTiyanakCry && tiyanakProgress>=cryReleaseProgress;
        final showDuwendePitik=isDuwende &&
            duwendeState==DuwendeAnimationState.pitikBato;
        final showDuwendePunso=isDuwende &&
            duwendeState==DuwendeAnimationState.punso;
        final showDuwendeTabi=isDuwende &&
            duwendeState==DuwendeAnimationState.tabiTabiPo;
        final applyCryFrameMotion=usesTiyanakFrames && isTiyanakCry;
        final applySummonFrameMotion=usesTiyanakFrames && isTiyanakSummon;
        final applyHitFrameMotion=usesTiyanakFrames &&
            (tiyanakState==TiyanakAnimationState.hitLight ||
             tiyanakState==TiyanakAnimationState.hitHeavy);
        final applyDefeatFrameMotion=usesTiyanakFrames &&
            tiyanakState==TiyanakAnimationState.defeat;
        final applyVictoryFrameMotion=usesTiyanakFrames &&
            tiyanakState==TiyanakAnimationState.victory;
        final applyProceduralFrameMotion=applyCryFrameMotion ||
            applySummonFrameMotion || applyHitFrameMotion ||
            applyDefeatFrameMotion || applyVictoryFrameMotion;
        final summonReveal=isTiyanakSummon
            ?Curves.easeOutCubic.transform(
                ((tiyanakProgress-.10)/.62).clamp(0.0,1.0),
              )
            :1.0;        final kapreSummonReveal =
            kapreSummonPresentation?.reveal ?? 1.0;

        final dx=isManananggal
            ?(manananggalVictoryPresentation?.x??manananggalMotion.x)*widget.size
            :isSirena
            ?sirenaMotion.x*widget.size
            :isDuwende
            ?duwendeMotion.x*widget.size
            :isAswang
            ?(aswangKalmotPresentation?.x??aswangBasePresentation?.x??aswangMotion.x)*widget.size
            : tikbalangSipaPresentation != null
            ? tikbalangSipaPresentation.x * widget.size
            : tikbalangIkotIkotPresentation != null
            ? tikbalangIkotIkotPresentation.x * widget.size
            : tikbalangHitPresentation != null
            ? tikbalangHitPresentation.x * widget.size
            : tikbalangSummonPresentation != null
            ? tikbalangSummonPresentation.x * widget.size
            : tikbalangDefeatPresentation != null
            ? tikbalangDefeatPresentation.x * widget.size
            : tikbalangHagisSangaPresentation != null
            ? tikbalangHagisSangaPresentation.x * widget.size
            : tikbalangVictoryPresentation != null
            ? tikbalangVictoryPresentation.x * widget.size
            : tikbalangProductionFrameActive
            ? tikbalangMotion.x * widget.size
            :usesTiyanakFrames
            ?(applyProceduralFrameMotion?tiyanakMotion.x*widget.size:0.0)
            :useTiyanakMotion
            ?tiyanakMotion.x*widget.size
            : kapreHampasPresentation != null
            ? kapreHampasPresentation.x * widget.size
            : kapreProductionBaseActive
            ? kapreMotion.x * widget.size
            :direction*(_attackShift.value-_recoilShift.value)+
                ((idleAmount-.5)*2*idleProfile.sway);
        final dy=isManananggal
            ?(manananggalVictoryPresentation?.y??manananggalMotion.y)*widget.size
            :isSirena
            ?sirenaMotion.y*widget.size
            :isDuwende
            ?duwendeMotion.y*widget.size
            :isAswang
            ?(aswangKalmotPresentation?.y??aswangBasePresentation?.y??aswangMotion.y)*widget.size
            : tikbalangSipaPresentation != null
            ? tikbalangSipaPresentation.y * widget.size
            : tikbalangIkotIkotPresentation != null
            ? tikbalangIkotIkotPresentation.y * widget.size
            : tikbalangHitPresentation != null
            ? tikbalangHitPresentation.y * widget.size
            : tikbalangSummonPresentation != null
            ? tikbalangSummonPresentation.y * widget.size
            : tikbalangDefeatPresentation != null
            ? tikbalangDefeatPresentation.y * widget.size
            : tikbalangHagisSangaPresentation != null
            ? tikbalangHagisSangaPresentation.y * widget.size
            : tikbalangVictoryPresentation != null
            ? tikbalangVictoryPresentation.y * widget.size
            : tikbalangProductionFrameActive
            ? tikbalangMotion.y * widget.size
            :usesTiyanakFrames
            ?(applyProceduralFrameMotion?tiyanakMotion.y*widget.size:0.0)
            :useTiyanakMotion
                ?tiyanakMotion.y*widget.size
                : kapreHampasPresentation != null
                ? kapreHampasPresentation.y * widget.size
                : kapreProductionBaseActive
                ? kapreMotion.y * widget.size
                :-idleAmount*idleProfile.rise;
        final defeat=_defeatController.value;
        final defeatCollapse = isTiyanak||isManananggal||isKapre
            ?1.0
            :defeat<.22
                ?1.0
                :(1.0-(defeat-.22)/.78*.42).clamp(.56,1.0);
        final defeatShake = isTiyanak||isManananggal||isKapre
            ?0.0
            :defeat<.32
                ?math.sin(defeat*math.pi*18)*3.2*(1-defeat/.32)
                :0.0;
        final idleScale=((useTiyanakMotion||isManananggal)?1.0:1.0+idleAmount*idleProfile.scale)*defeatCollapse;
        final kapreDefeatOpacity =
            kapreDefeatPresentation?.opacity ?? 1.0;
        final defeatOpacity=isTiyanak||isManananggal
            ?(defeat<.72?1.0:(1.0-(defeat-.72)/.28)).clamp(0.0,1.0)
            :(defeat<.28?1.0:(1.0-(defeat-.28)/.72)).clamp(0.0,1.0);
        return Opacity(
          opacity:isKapre?kapreDefeatOpacity:defeatOpacity,
          child:Transform.translate(
          offset: Offset(
            dx+defeatShake,
            dy+((isTiyanak||isManananggal||isKapre)?0:defeat*widget.size*.24),
          ),
          child:Transform.rotate(
          angle:isManananggal
              ?(manananggalVictoryPresentation?.rotation??manananggalMotion.rotation)
              :isSirena
              ?sirenaMotion.rotation
              :isDuwende
              ?duwendeMotion.rotation
              :isAswang
              ?(aswangKalmotPresentation?.rotation??aswangBasePresentation?.rotation??aswangMotion.rotation)
              : tikbalangSipaPresentation != null
            ? tikbalangSipaPresentation.rotation
            : tikbalangIkotIkotPresentation != null
            ? tikbalangIkotIkotPresentation.rotation
            : tikbalangHitPresentation != null
            ? tikbalangHitPresentation.rotation
            : tikbalangSummonPresentation != null
            ? tikbalangSummonPresentation.rotation
            : tikbalangDefeatPresentation != null
            ? tikbalangDefeatPresentation.rotation
            : tikbalangHagisSangaPresentation != null
            ? tikbalangHagisSangaPresentation.rotation
            : tikbalangVictoryPresentation != null
            ? tikbalangVictoryPresentation.rotation
            : tikbalangProductionFrameActive
            ? tikbalangMotion.rotation
                  :usesTiyanakFrames
              ?(applyProceduralFrameMotion?tiyanakMotion.rotation:0)
              : kapreHampasPresentation != null
              ? kapreHampasPresentation.rotation
              : kapreProductionBaseActive
              ? kapreMotion.rotation
              :(useTiyanakMotion?tiyanakMotion.rotation:0),
          alignment:Alignment.bottomCenter,
          child: Transform.scale(
            alignment: Alignment.bottomCenter,
            scaleX:idleScale*(isManananggal
                ?(manananggalVictoryPresentation?.scaleX??manananggalMotion.scaleX)
                :isSirena
                ?sirenaMotion.scaleX
                :isDuwende
                ?duwendeMotion.scaleX
                :isAswang
                ?(aswangKalmotPresentation?.scaleX??aswangBasePresentation?.scaleX??aswangMotion.scaleX)
                : tikbalangSipaPresentation != null
            ? tikbalangSipaPresentation.scaleX
            : tikbalangIkotIkotPresentation != null
            ? tikbalangIkotIkotPresentation.scaleX
            : tikbalangHitPresentation != null
            ? tikbalangHitPresentation.scaleX
            : tikbalangSummonPresentation != null
            ? tikbalangSummonPresentation.scaleX
            : tikbalangDefeatPresentation != null
            ? tikbalangDefeatPresentation.scaleX
            : tikbalangHagisSangaPresentation != null
            ? tikbalangHagisSangaPresentation.scaleX
            : tikbalangVictoryPresentation != null
            ? tikbalangVictoryPresentation.scaleX
            : tikbalangProductionFrameActive
            ? tikbalangMotion.scaleX
                        :usesTiyanakFrames
                ?(applyProceduralFrameMotion?tiyanakMotion.scaleX:1)
                : kapreHampasPresentation != null
                ? kapreHampasPresentation.scaleX
                : kapreProductionBaseActive
                ? kapreMotion.scaleX
                :(useTiyanakMotion?tiyanakMotion.scaleX:1)),
            scaleY:idleScale*(isManananggal
                ?(manananggalVictoryPresentation?.scaleY??manananggalMotion.scaleY)
                :isSirena
                ?sirenaMotion.scaleY
                :isDuwende
                ?duwendeMotion.scaleY
                :isAswang
                ?(aswangKalmotPresentation?.scaleY??aswangBasePresentation?.scaleY??aswangMotion.scaleY)
                : tikbalangSipaPresentation != null
            ? tikbalangSipaPresentation.scaleY
            : tikbalangIkotIkotPresentation != null
            ? tikbalangIkotIkotPresentation.scaleY
            : tikbalangHitPresentation != null
            ? tikbalangHitPresentation.scaleY
            : tikbalangSummonPresentation != null
            ? tikbalangSummonPresentation.scaleY
            : tikbalangDefeatPresentation != null
            ? tikbalangDefeatPresentation.scaleY
            : tikbalangHagisSangaPresentation != null
            ? tikbalangHagisSangaPresentation.scaleY
            : tikbalangVictoryPresentation != null
            ? tikbalangVictoryPresentation.scaleY
            : tikbalangProductionFrameActive
            ? tikbalangMotion.scaleY
                        :usesTiyanakFrames
                ?(applyProceduralFrameMotion?tiyanakMotion.scaleY:1)
                : kapreHampasPresentation != null
                ? kapreHampasPresentation.scaleY
                : kapreProductionBaseActive
                ? kapreMotion.scaleY
                :(useTiyanakMotion?tiyanakMotion.scaleY:1)),
            child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                // HP is a deliberately thin vertical gauge on the BACK side
                // of the figure. Maya faces right, so her gauge is left;
                // Diego faces left, so his gauge is right.
                if(widget.showHpGauge)
                Positioned(
                  left: _facesRight ? widget.size * .08 : null,
                  right: _facesRight ? null : widget.size * .08,
                  bottom: widget.size * .05,
                  width: 5,
                  height: widget.size * .56,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFF07100C).withValues(alpha: .92),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: _ownerColor.withValues(alpha: .82),
                        width: .8,
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: AnimatedFractionallySizedBox(
                        duration: const Duration(milliseconds: 360),
                        curve: Curves.easeOutCubic,
                        widthFactor: 1,
                        heightFactor: hpRatio,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: hpRatio <= .25
                                ? const Color(0xFFC94A45)
                                : const Color(0xFF63C77A),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if(isTiyanakSummon)
                  Positioned(
                    left:widget.size*.10,
                    right:widget.size*.10,
                    bottom:widget.size*.01,
                    height:widget.size*.35,
                    child:IgnorePointer(
                      child:CustomPaint(
                        key:tiyanakSummonEffectKey,
                        painter:_TiyanakSummonManifestationPainter(
                          progress:tiyanakProgress,
                          facesRight:_facesRight,
                        ),
                      ),
                    ),
                  ),
                if(applyHitFrameMotion)
                  Positioned.fill(
                    child:IgnorePointer(
                      child:CustomPaint(
                        key:tiyanakHitReactionEffectKey,
                        painter:_TiyanakHitReactionPainter(
                          progress:tiyanakProgress,
                          heavy:isTiyanakHeavyHit,
                          facesRight:_facesRight,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: widget.size * .02,
                  right: widget.size * .02,
                  top: widget.size * .02,
                  bottom: 0,
                  child: ColorFiltered(
                    key: const ValueKey('suroy_creature_manifestation_filter'),
                    colorFilter: widget.gabaManifestation && isTiyanak
                        ? const ColorFilter.matrix(<double>[
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0, 0, 0, 1, 0,
                          ])
                        : widget.gabaManifestation
                        ? const ColorFilter.matrix(<double>[
                            0.6063, 0.3576, 0.0361, 0, 0,
                            0.1063, 0.8576, 0.0361, 0, 0,
                            0.1063, 0.3576, 0.5361, 0, 0,
                            0, 0, 0, 1, 0,
                          ])
                        : const ColorFilter.mode(
                            Colors.transparent,
                            BlendMode.dst,
                          ),
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.diagonal3Values(
                      usesTiyanakFrames||usesAswangFrames||isDuwende||isSirena||isManananggal||tikbalangDedicatedRenderActive||kapreProductionBaseActive || kapreCleanSummonFrameActive || kapreDefeatPresentation != null || kapreVictoryPresentation != null || kapreHampasPresentation != null || kapreUsokPresentation != null
                          ?1
                          :direction,
                      1,
                      1,
                    )
                      ..setEntry(
                        0,
                        3,
                        widget.gabaManifestation && !_motionDisabled
                            ? math.sin(_idleController.value * math.pi * 4) * .85
                            : 0.0,
                      )
                      ..setEntry(
                        1,
                        3,
                        widget.gabaManifestation && !_motionDisabled
                            ? -math.sin(_idleController.value * math.pi * 2) * .28
                            : 0.0,
                      ),
                    child:Transform.scale(
                      scale:(usesTiyanakFrames
                              ?tiyanakFrameOccupancyScale
                              :1)*
                          (isTiyanak?tiyanakCourtProportionCorrection:1),
                      alignment:usesTiyanakFrames
                          ?(_facesRight
                              ?tiyanakRightFramePivotAlignment
                              :tiyanakLeftFramePivotAlignment)
                          :Alignment.bottomCenter,
                      child:ClipRect(
                        child:Align(
                          alignment:Alignment.bottomCenter,
                          heightFactor:kapreSummonPresentation != null
                              ?kapreSummonReveal
                              :summonReveal,
                          child:Opacity(
                            opacity:(kapreSummonPresentation != null
                                ?kapreSummonReveal
                                :summonReveal) *
                                (widget.gabaManifestation
                                    ?(_motionDisabled
                                        ? 0.94
                                        :(.93 +
                                            .05 *
                                                (0.5 +
                                                    0.5 *
                                                        math.sin(
                                                          _idleController.value *
                                                              math.pi *
                                                              4,
                                                        ))))
                                    :1.0),
                            child:ClipRect(
                              child:Align(
                                alignment:Alignment.bottomCenter,
                                heightFactor:1,
                                child:Transform.scale(
                                  scale:widget.manananggalBodyPart=='lower'
                                      ?manananggalLowerBodyCourtScale
                                      :1,
                                  alignment:Alignment.bottomCenter,
                                  child:isSirena
                                  ?Image.asset(
                                    sirenaFrameAsset,
                                    key:sirenaState==SirenaAnimationState.waterTravel
                                        ?sirenaWaterTravelPoseKey
                                        :sirenaState==SirenaAnimationState.move
                                            ?sirenaMovePoseKey
                                            :null,
                                    fit:BoxFit.contain,
                                    alignment:Alignment.bottomCenter,
                                    filterQuality:FilterQuality.medium,
                                    gaplessPlayback:true,
                                    errorBuilder:(_,_,_)=>
                                        const SizedBox.shrink(),
                                  )
                                  :isDuwende
                                  ?Image.asset(
                                    duwendeFrameAsset,
                                    fit:BoxFit.contain,
                                    alignment:Alignment.bottomCenter,
                                    filterQuality:FilterQuality.medium,
                                    gaplessPlayback:true,
                                    errorBuilder:(_,_,_)=>
                                        const SizedBox.shrink(),
                                  )
                                  :isAswang
                                  ?AnimatedSwitcher(
                                    duration:const Duration(milliseconds:420),
                                    reverseDuration:
                                        const Duration(milliseconds:280),
                                    switchInCurve:Curves.easeOutCubic,
                                    switchOutCurve:Curves.easeInCubic,
                                    transitionBuilder:(child,animation)=>
                                        FadeTransition(
                                          opacity:animation,
                                          child:ScaleTransition(
                                            scale:Tween<double>(
                                              begin:.88,
                                              end:1,
                                            ).animate(animation),
                                            child:child,
                                          ),
                                        ),
                                    child:Image.asset(
                                      widget.balatKayoActive
                                          ?balatKayoAsset
                                          :aswangKalmotSupplementalAsset ??
                                              aswangFrameAsset,
                                      key:widget.balatKayoActive
                                          ?aswangBalatKayoImageKey
                                          :aswangProductionImageKey,
                                      fit:BoxFit.contain,
                                      alignment:Alignment.bottomCenter,
                                      filterQuality:FilterQuality.medium,
                                      gaplessPlayback:true,
                                      errorBuilder:(_,_,_)=>Image.asset(
                                        aswangFallbackFrameAsset,
                                        key:aswangProductionImageKey,
                                        fit:BoxFit.contain,
                                        alignment:Alignment.bottomCenter,
                                        filterQuality:FilterQuality.medium,
                                        gaplessPlayback:true,
                                      ),
                                    ),
                                  )
                                  : tikbalangDedicatedRenderActive
                                            ? Image.asset(
                                                tikbalangFrameAsset,
                                                key: ValueKey<String>(tikbalangFrameAsset),
                                                fit: BoxFit.contain,
                                                alignment: Alignment.bottomCenter,
                                                filterQuality: FilterQuality.medium,
                                                gaplessPlayback: true,
                                                errorBuilder: (_, _, _) => Image.asset(
                                                  tikbalangFallbackAsset,
                                                  key: ValueKey<String>(
                                                    tikbalangFallbackAsset,
                                                  ),
                                                  fit: BoxFit.contain,
                                                  alignment:
                                                      Alignment.bottomCenter,
                                                  filterQuality:
                                                      FilterQuality.medium,
                                                  gaplessPlayback: true,
                                                ),
                                              )
                                            : kapreProductionBaseActive || kapreCleanSummonFrameActive || kapreHampasPresentation != null || kapreUsokPresentation != null || kapreHitPresentation != null || kapreSummonPresentation != null || kapreDefeatPresentation != null || kapreVictoryPresentation != null
                                            ? Image.asset(
                                                kapreFrameAsset,
                                                key: kapreProductionImageKey,
                                                fit: BoxFit.contain,
                                                alignment:
                                                    Alignment.bottomCenter,
                                                filterQuality:
                                                    FilterQuality.medium,
                                                gaplessPlayback: true,
                                                errorBuilder: (_, _, _) => Image.asset(
                                                  kapreFallbackFrameAsset,
                                                  key: kapreProductionImageKey,
                                                  fit: BoxFit.contain,
                                                  alignment:
                                                      Alignment.bottomCenter,
                                                  filterQuality:
                                                      FilterQuality.medium,
                                                  gaplessPlayback: true,
                                                ),
                                              )
                                            : Image.asset(
                                                isManananggal
                                        ?(widget.manananggalBodyPart=='lower'
                                            ?manananggalLowerFrameAsset
                                            :manananggalUpperFrameAsset)
                                        : usesTiyanakFrames
                                                ?tiyanakFrameAsset
                                                :beingBattleAssetForBody(
                                                    widget.beingId,
                                                    widget.manananggalBodyPart,
                                                  ),
                                    key:isManananggal &&
                                            widget.manananggalBodyPart!='lower' &&
                                            manananggalState==ManananggalAnimationState.move
                                        ?manananggalMovePoseKey
                                        :null,
                                    fit:BoxFit.contain,
                                    alignment:Alignment.bottomCenter,
                                    filterQuality:FilterQuality.medium,
                                    gaplessPlayback:usesTiyanakFrames||isManananggal||tikbalangProductionFrameActive,
                                    errorBuilder:(_,_,_)=>
                                        const SizedBox.shrink(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    ),
                  ),
                ),
                if(showManananggalDagit)
                  Positioned.fill(
                    child:IgnorePointer(
                      child:Opacity(
                        opacity:manananggalDagitEffectOpacity(manananggalProgress),
                        child:Transform(
                          alignment:Alignment.center,
                          transform:Matrix4.diagonal3Values(
                            _facesRight?1:-1,1,1),
                          child:Image.asset(
                            'assets/beings/manananggal_production_fx/dagit_fx.png',
                            key:manananggalDagitEffectKey,
                            fit:BoxFit.contain,
                            filterQuality:FilterQuality.medium,
                          ),
                        ),
                      ),
                    ),
                  ),
                if(showManananggalHagupit)
                  Positioned.fill(
                    child:IgnorePointer(
                      child:Opacity(
                        opacity:(math.sin(manananggalProgress*math.pi)*.94)
                            .clamp(0.0,1.0),
                        child:Transform(
                          alignment:Alignment.center,
                          transform:Matrix4.diagonal3Values(
                            _facesRight?1:-1,1,1),
                          child:Image.asset(
                            'assets/beings/manananggal_production_fx/hagupit_fx.png',
                            key:manananggalHagupitEffectKey,
                            fit:BoxFit.contain,
                            filterQuality:FilterQuality.medium,
                          ),
                        ),
                      ),
                    ),
                  ),
                if(showManananggalPagaspas)
                  Positioned(
                    left:-widget.size*.22,
                    right:-widget.size*.22,
                    top:-widget.size*.18,
                    bottom:-widget.size*.12,
                    child:IgnorePointer(
                      child:Opacity(
                        opacity:(math.sin(manananggalProgress*math.pi)*.88)
                            .clamp(0.0,1.0),
                        child:Transform(
                          alignment:Alignment.center,
                          transform:Matrix4.diagonal3Values(
                            _facesRight?1:-1,1,1),
                          child:Image.asset(
                            'assets/beings/manananggal_production_fx/pagaspas_fx.png',
                            key:manananggalPagaspasEffectKey,
                            fit:BoxFit.contain,
                            filterQuality:FilterQuality.medium,
                          ),
                        ),
                      ),
                    ),
                  ),
                if(isManananggal &&
                    widget.manananggalBodyPart!='lower' &&
                    manananggalState==ManananggalAnimationState.hit)
                  Positioned.fill(
                    child:IgnorePointer(
                      child:Opacity(
                        opacity:(math.sin(manananggalProgress*math.pi)*.72)
                            .clamp(0.0,1.0),
                        child:Image.asset(
                          'assets/beings/manananggal_production_fx/hit_fx.png',
                          key:manananggalHitEffectKey,
                          fit:BoxFit.contain,
                          filterQuality:FilterQuality.medium,
                        ),
                      ),
                    ),
                  ),
                if(showDuwendePitik)
                  Positioned.fill(
                    child:IgnorePointer(
                      child:CustomPaint(
                        key:duwendePitikBatoEffectKey,
                        painter:_DuwendePitikBatoPainter(
                          progress:duwendeProgress,
                          facesRight:_facesRight,
                        ),
                      ),
                    ),
                  ),
                if(showDuwendePunso)
                  Positioned(
                    left:-widget.size*.18,
                    right:-widget.size*.18,
                    bottom:-widget.size*.04,
                    height:widget.size*.48,
                    child:IgnorePointer(
                      child:CustomPaint(
                        key:duwendePunsoEffectKey,
                        painter:_DuwendePunsoPainter(progress:duwendeProgress),
                      ),
                    ),
                  ),
                if(showDuwendeTabi)
                  Positioned(
                    left:-widget.size*.20,
                    right:-widget.size*.20,
                    top:-widget.size*.16,
                    bottom:-widget.size*.10,
                    child:IgnorePointer(
                      child:CustomPaint(
                        key:duwendeTabiTabiEffectKey,
                        painter:_DuwendeTabiTabiPainter(progress:duwendeProgress),
                      ),
                    ),
                  ),
                if(showTaeProjectile)
                  Positioned.fill(
                    child:IgnorePointer(
                      child:CustomPaint(
                        key:tiyanakTaeProjectileEffectKey,
                        painter:_TiyanakTaeProjectilePainter(
                          progress:(tiyanakProgress-taeReleaseProgress)/
                              (.92-taeReleaseProgress),
                          facesRight:_facesRight,
                        ),
                      ),
                    ),
                  ),
                if(showCryEffect)
                  Positioned.fill(
                    child:IgnorePointer(
                      child:CustomPaint(
                        key:tiyanakBakhoEffectKey,
                        painter:_TiyanakBakhoTearsPainter(
                          progress:(tiyanakProgress-cryReleaseProgress)/
                              (1-cryReleaseProgress),
                          facesRight:_facesRight,
                        ),
                      ),
                    ),
                  ),
                if(showCryEffect)
                  Positioned(
                    left:-widget.size*.34,
                    right:-widget.size*.34,
                    top:-widget.size*.30,
                    bottom:-widget.size*.18,
                    child:IgnorePointer(
                      child:CustomPaint(
                        painter:_TiyanakCryPressurePainter(
                          progress:(tiyanakProgress-cryReleaseProgress)/
                              (1-cryReleaseProgress),
                          facesRight:_facesRight,
                        ),
                      ),
                    ),
                  ),
                if(isTiyanak && defeat>0 && defeat<.86)
                  Positioned.fill(
                    child:IgnorePointer(
                      child:CustomPaint(
                        key:tiyanakDefeatEffectKey,
                        painter:_TiyanakFoldedDefeatPainter(
                          progress:defeat,
                          facesRight:_facesRight,
                        ),
                      ),
                    ),
                  ),
                if(isTiyanak && widget.victorious && !widget.defeated &&
                    !_motionDisabled)
                  Positioned.fill(
                    child:IgnorePointer(
                      child:CustomPaint(
                        key:tiyanakVictoryEffectKey,
                        painter:_TiyanakVictoryStillnessPainter(
                          progress:_victoryController.value,
                          facesRight:_facesRight,
                        ),
                      ),
                    ),
                  ),
                if (!isTiyanak && defeat>0 && defeat<.30)
                  Positioned.fill(
                    child:IgnorePointer(
                      child:DecoratedBox(
                        decoration:BoxDecoration(
                          shape:BoxShape.circle,
                          boxShadow:[BoxShadow(
                            color:const Color(0xFFFFF0C2).withValues(alpha:(.48*(1-defeat/.30)).clamp(0.0,.48)),
                            blurRadius:18,
                            spreadRadius:3,
                          )],
                        ),
                      ),
                    ),
                  ),
                if(!isTiyanak && defeat>.34)
                  Positioned.fill(
                    child:IgnorePointer(
                      child:CustomPaint(painter:_DefeatParticlePainter(progress:defeat,owner:_ownerColor)),
                    ),
                  ),
                if(isAswang &&
                    aswangState==AswangAnimationState.kalmot &&
                    (aswangKalmotPresentation?.impactOpacity??0)>0)
                  Positioned.fill(
                    child:IgnorePointer(
                      child:Opacity(
                        opacity:aswangKalmotPresentation!.impactOpacity,
                        child:CustomPaint(
                          key:aswangKalmotEffectKey,
                          painter:_AswangKalmotPainter(
                            progress:aswangProgress,
                            facesRight:_facesRight,
                          ),
                        ),
                      ),
                    ),
                  ),
                if(isAswang &&
                    aswangState==AswangAnimationState.tikTik &&
                    aswangProgress>=.12 && aswangProgress<.66)
                  Positioned.fill(
                    child:IgnorePointer(
                      child:CustomPaint(
                        key:aswangTikTikEffectKey,
                        painter:_AswangTikTikPainter(
                          progress:(aswangProgress-.12)/.54,
                          facesRight:_facesRight,
                        ),
                      ),
                    ),
                  ),                if (tikbalangSipaPresentation != null &&
                    tikbalangSipaPresentation.impactOpacity > 0)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: tikbalangSipaPresentation.impactOpacity,
                        child: CustomPaint(
                          key: tikbalangSipaImpactEffectKey,
                          painter: _TikbalangSipaImpactPainter(
                            facesRight: _facesRight,
                          ),
                        ),
                      ),
                    ),
                  ),                if (tikbalangIkotIkotPresentation != null &&
                    tikbalangIkotIkotPresentation.effectOpacity > 0)
                  Positioned(
                    left: -widget.size * .22,
                    right: -widget.size * .22,
                    top: -widget.size * .15,
                    bottom: -widget.size * .12,
                    child: IgnorePointer(
                      child: Opacity(
                        opacity:
                            tikbalangIkotIkotPresentation.effectOpacity,
                        child: Transform.rotate(
                          angle: tikbalangIkotIkotPresentation.effectSpin,
                          child: CustomPaint(
                            key: tikbalangIkotIkotEffectKey,
                            painter: _TikbalangIkotIkotPainter(
                              facesRight: _facesRight,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),                if (tikbalangHitPresentation != null &&
                    tikbalangHitPresentation.flashOpacity > 0)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: tikbalangHitPresentation.flashOpacity,
                        child: CustomPaint(
                          key: tikbalangHitEffectKey,
                          painter: _TikbalangHitPainter(
                            facesRight: _facesRight,
                          ),
                        ),
                      ),
                    ),
                  ),                if (tikbalangSummonPresentation != null &&
                    tikbalangSummonPresentation.effectOpacity > 0)
                  Positioned(
                    left: -widget.size * .18,
                    right: -widget.size * .18,
                    top: -widget.size * .10,
                    bottom: -widget.size * .10,
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: tikbalangSummonPresentation.effectOpacity,
                        child: CustomPaint(
                          key: tikbalangSummonEffectKey,
                          painter: _TikbalangSummonPainter(
                            progress: tikbalangProgress,
                            facesRight: _facesRight,
                          ),
                        ),
                      ),
                    ),
                  ),                if (tikbalangDefeatPresentation != null &&
                    tikbalangDefeatPresentation.effectOpacity > 0)
                  Positioned(
                    left: -widget.size * .16,
                    right: -widget.size * .16,
                    bottom: -widget.size * .05,
                    height: widget.size * .44,
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: tikbalangDefeatPresentation.effectOpacity,
                        child: CustomPaint(
                          key: tikbalangDefeatEffectKey,
                          painter: _TikbalangDefeatPainter(
                            progress: tikbalangProgress,
                            facesRight: _facesRight,
                          ),
                        ),
                      ),
                    ),
                  ),                if (tikbalangHagisSangaPresentation != null &&
                    (tikbalangHagisSangaPresentation.projectileVisible ||
                        tikbalangHagisSangaPresentation.impactOpacity > 0))
                  Positioned(
                    left: -widget.size * .34,
                    right: -widget.size * .34,
                    top: -widget.size * .12,
                    bottom: -widget.size * .08,
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: tikbalangHagisSangaEffectKey,
                        painter: _TikbalangHagisSangaPainter(
                          progress:
                              tikbalangHagisSangaPresentation.projectileProgress,
                          returning:
                              tikbalangHagisSangaPresentation.returning,
                          impactOpacity:
                              tikbalangHagisSangaPresentation.impactOpacity,
                          facesRight: _facesRight,
                        ),
                      ),
                    ),
                  ),                if (tikbalangVictoryPresentation != null &&
                    tikbalangVictoryPresentation.effectOpacity > 0)
                  Positioned(
                    left: -widget.size * .18,
                    right: -widget.size * .18,
                    top: -widget.size * .12,
                    bottom: -widget.size * .08,
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: tikbalangVictoryPresentation.effectOpacity,
                        child: CustomPaint(
                          key: tikbalangVictoryEffectKey,
                          painter: _TikbalangVictoryPainter(
                            progress: tikbalangProgress,
                            facesRight: _facesRight,
                          ),
                        ),
                      ),
                    ),
                  ),                if (kapreHampasPresentation != null &&
                    (kapreHampasPresentation.impactOpacity > 0 ||
                        kapreHampasPresentation.shockProgress > 0))
                  Positioned(
                    left: -widget.size * .30,
                    right: -widget.size * .30,
                    bottom: -widget.size * .08,
                    height: widget.size * .58,
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: kapreHampasEffectKey,
                        painter: _KapreHampasPainter(
                          impactOpacity:
                              kapreHampasPresentation.impactOpacity,
                          shockProgress:
                              kapreHampasPresentation.shockProgress,
                          facesRight: _facesRight,
                        ),
                      ),
                    ),
                  ),                if (kapreUsokPresentation != null &&
                    kapreUsokPresentation.smokeOpacity > 0)
                  Positioned(
                    left: -widget.size * .48,
                    right: -widget.size * .48,
                    top: -widget.size * .30,
                    bottom: -widget.size * .18,
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: kapreUsokPresentation.smokeOpacity,
                        child: CustomPaint(
                          key: kapreUsokEffectKey,
                          painter: _KapreUsokPainter(
                            smokeProgress:
                                kapreUsokPresentation.smokeProgress,
                            burstProgress:
                                kapreUsokPresentation.burstProgress,
                            facesRight: _facesRight,
                          ),
                        ),
                      ),
                    ),
                  ),                if (kapreHitPresentation != null &&
                    (kapreHitPresentation.flashOpacity > 0 ||
                        kapreHitPresentation.debrisProgress > 0))
                  Positioned(
                    left: -widget.size * .24,
                    right: -widget.size * .24,
                    top: -widget.size * .14,
                    bottom: -widget.size * .10,
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: kapreHitEffectKey,
                        painter: _KapreHitPainter(
                          flashOpacity: kapreHitPresentation.flashOpacity,
                          debrisProgress: kapreHitPresentation.debrisProgress,
                          facesRight: _facesRight,
                        ),
                      ),
                    ),
                  ),                if (kapreSummonPresentation != null)
                  Positioned(
                    left: -widget.size * .34,
                    right: -widget.size * .34,
                    top: -widget.size * .18,
                    bottom: -widget.size * .12,
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: kapreSummonEffectKey,
                        painter: _KapreSummonPainter(
                          groundOpacity:
                              kapreSummonPresentation.groundOpacity,
                          rootProgress:
                              kapreSummonPresentation.rootProgress,
                          smokeProgress:
                              kapreSummonPresentation.smokeProgress,
                          settleProgress:
                              kapreSummonPresentation.settleProgress,
                          facesRight: _facesRight,
                        ),
                      ),
                    ),
                  ),                if (kapreDefeatPresentation != null)
                  Positioned(
                    left: -widget.size * .34,
                    right: -widget.size * .34,
                    top: -widget.size * .12,
                    bottom: -widget.size * .10,
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: kapreDefeatEffectKey,
                        painter: _KapreDefeatPainter(
                          dustProgress:
                              kapreDefeatPresentation.dustProgress,
                          leafProgress:
                              kapreDefeatPresentation.leafProgress,
                          groundShadow:
                              kapreDefeatPresentation.groundShadow,
                          facesRight: _facesRight,
                        ),
                      ),
                    ),
                  ),                if (kapreVictoryPresentation != null)
                  Positioned(
                    left: -widget.size * .36,
                    right: -widget.size * .36,
                    top: -widget.size * .22,
                    bottom: -widget.size * .12,
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: kapreVictoryEffectKey,
                        painter: _KapreVictoryPainter(
                          leafProgress:
                              kapreVictoryPresentation.leafProgress,
                          smokeProgress:
                              kapreVictoryPresentation.smokeProgress,
                          auraOpacity:
                              kapreVictoryPresentation.auraOpacity,
                          settleProgress:
                              kapreVictoryPresentation.settleProgress,
                          facesRight: _facesRight,
                        ),
                      ),
                    ),
                  ),













                if (widget.selected)
                  Positioned(
                    left: widget.size * .18,
                    right: widget.size * .18,
                    bottom: 0,
                    height: 3,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        color: _ownerColor,
                        boxShadow: [
                          BoxShadow(
                            color: _ownerColor.withValues(alpha: .65),
                            blurRadius: 7,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            ),
          )),
          ),
        );
      },
    );
  }
}

class _DuwendePitikBatoPainter extends CustomPainter {
  const _DuwendePitikBatoPainter({
    required this.progress,
    required this.facesRight,
  });
  final double progress;
  final bool facesRight;

  @override
  void paint(Canvas canvas,Size size){
    final release=((progress-.48)/.44).clamp(0.0,1.0);
    if(release<=0)return;
    final direction=facesRight?1.0:-1.0;
    final start=Offset(size.width*(.5+direction*.10),size.height*.53);
    final end=Offset(
      start.dx+direction*size.width*.43*release,
      start.dy-size.height*.16*math.sin(release*math.pi),
    );
    final fade=(1-((release-.78)/.22).clamp(0.0,1.0));
    canvas.drawCircle(
      end,
      size.shortestSide*.035,
      Paint()..color=const Color(0xFF7B5A32).withValues(alpha:.95*fade),
    );
    canvas.drawCircle(
      end.translate(-direction*size.width*.008,-size.height*.008),
      size.shortestSide*.010,
      Paint()..color=const Color(0xFFD6B879).withValues(alpha:.72*fade),
    );
  }

  @override
  bool shouldRepaint(covariant _DuwendePitikBatoPainter oldDelegate)=>
      oldDelegate.progress!=progress||oldDelegate.facesRight!=facesRight;
}

class _DuwendePunsoPainter extends CustomPainter {
  const _DuwendePunsoPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas,Size size){
    final rise=Curves.easeOutBack.transform(((progress-.30)/.42).clamp(0.0,1.0));
    final fade=(1-((progress-.78)/.22).clamp(0.0,1.0));
    final earth=Paint()..color=const Color(0xFF6C4A27).withValues(alpha:.72*fade);
    final moss=Paint()..color=const Color(0xFF718348).withValues(alpha:.58*fade);
    for(var i=0;i<5;i++){
      final x=size.width*(.18+i*.16);
      final height=size.height*(.12+.10*(i.isEven?1:.55))*rise;
      final path=Path()
        ..moveTo(x-size.width*.065,size.height*.92)
        ..lineTo(x,size.height*.92-height)
        ..lineTo(x+size.width*.065,size.height*.92)
        ..close();
      canvas.drawPath(path,earth);
      canvas.drawCircle(
        Offset(x,size.height*.92-height*.92),
        size.shortestSide*.018,
        moss,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DuwendePunsoPainter oldDelegate)=>
      oldDelegate.progress!=progress;
}

class _DuwendeTabiTabiPainter extends CustomPainter {
  const _DuwendeTabiTabiPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas,Size size){
    final appear=Curves.easeOutCubic.transform((progress/.62).clamp(0.0,1.0));
    final fade=(1-((progress-.82)/.18).clamp(0.0,1.0));
    final alpha=appear*fade;
    final center=Offset(size.width*.5,size.height*.56);
    for(var i=0;i<3;i++){
      final radius=size.shortestSide*(.23+i*.075+progress*.025);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style=PaintingStyle.stroke
          ..strokeWidth=size.shortestSide*(.018-i*.003)
          ..color=const Color(0xFFD8C46C).withValues(
            alpha:(alpha*(.50-i*.11)).clamp(0.0,1.0),
          ),
      );
    }
    for(var i=0;i<6;i++){
      final angle=(i/6)*math.pi*2-progress*.45;
      final radius=size.shortestSide*.37;
      canvas.drawCircle(
        center+Offset(math.cos(angle)*radius,math.sin(angle)*radius*.72),
        size.shortestSide*.018,
        Paint()..color=const Color(0xFF91A95A).withValues(alpha:.68*alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DuwendeTabiTabiPainter oldDelegate)=>
      oldDelegate.progress!=progress;
}


class _AswangKalmotPainter extends CustomPainter {
  const _AswangKalmotPainter({required this.progress,required this.facesRight});
  final double progress;
  final bool facesRight;

  @override
  void paint(Canvas canvas,Size size){
    final t=progress.clamp(0.0,1.0);
    final opacity=(1-t).clamp(0.0,1.0);
    final direction=facesRight?1.0:-1.0;
    final paint=Paint()
      ..color=const Color(0xFFE9D6AC).withValues(alpha:.72*opacity)
      ..style=PaintingStyle.stroke
      ..strokeWidth=math.max(1.2,size.width*.018)
      ..strokeCap=StrokeCap.round;
    for(var i=0;i<3;i++){
      final y=size.height*(.27+i*.10);
      final start=Offset(size.width*(.50-direction*.08),y);
      final end=Offset(size.width*(.50+direction*(.30+.05*t)),y+size.height*.15);
      canvas.drawLine(start,end,paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AswangKalmotPainter oldDelegate)=>
      oldDelegate.progress!=progress||oldDelegate.facesRight!=facesRight;
}

class _AswangTikTikPainter extends CustomPainter {
  const _AswangTikTikPainter({required this.progress,required this.facesRight});
  final double progress;
  final bool facesRight;

  @override
  void paint(Canvas canvas,Size size){
    final t=progress.clamp(0.0,1.0);
    final direction=facesRight?1.0:-1.0;
    final origin=Offset(size.width*(.5+direction*.13),size.height*.27);
    for(var i=0;i<3;i++){
      final phase=(t-i*.15).clamp(0.0,1.0);
      if(phase<=0)continue;
      canvas.drawArc(
        Rect.fromCircle(center:origin,radius:size.width*(.06+.24*phase)),
        facesRight?-math.pi*.42:math.pi*.58,
        math.pi*.84,
        false,
        Paint()
          ..color=const Color(0xFFE3C878).withValues(
            alpha:(.50*(1-phase)).clamp(0.0,.50),
          )
          ..style=PaintingStyle.stroke
          ..strokeWidth=math.max(1,size.width*.012),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AswangTikTikPainter oldDelegate)=>
      oldDelegate.progress!=progress||oldDelegate.facesRight!=facesRight;
}


class _TiyanakVictoryStillnessPainter extends CustomPainter {
  const _TiyanakVictoryStillnessPainter({
    required this.progress,
    required this.facesRight,
  });

  final double progress;
  final bool facesRight;

  @override
  void paint(Canvas canvas,Size size){
    final t=progress.clamp(0.0,1.0);
    final appear=Curves.easeOut.transform(((t-.26)/.28).clamp(0.0,1.0));
    final settle=(1-Curves.easeIn.transform(((t-.78)/.22).clamp(0.0,1.0)))
        .clamp(0.0,1.0);
    final alpha=appear*(.55+.45*settle);
    final center=Offset(size.width*.5,size.height*.82);
    canvas.drawOval(
      Rect.fromCenter(
        center:center,
        width:size.width*(.44+.12*appear),
        height:size.height*(.075+.025*appear),
      ),
      Paint()
        ..style=PaintingStyle.stroke
        ..strokeWidth=size.shortestSide*.012
        ..color=const Color(0xFF9A8763)
            .withValues(alpha:(.34*alpha).clamp(0.0,.34)),
    );

    final direction=facesRight?1.0:-1.0;
    for(var i=0;i<2;i++){
      final phase=((t-.38-i*.10)/.48).clamp(0.0,1.0);
      if(phase<=0)continue;
      canvas.drawCircle(
        Offset(
          center.dx+direction*size.width*(.08+.08*i),
          center.dy-size.height*(.04+.13*phase),
        ),
        size.shortestSide*(.010+i*.003),
        Paint()..color=const Color(0xFFB09A6D).withValues(
          alpha:(.32*(1-phase)*alpha).clamp(0.0,.32),
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TiyanakVictoryStillnessPainter oldDelegate)=>
      oldDelegate.progress!=progress||oldDelegate.facesRight!=facesRight;
}

class _TiyanakFoldedDefeatPainter extends CustomPainter {
  const _TiyanakFoldedDefeatPainter({
    required this.progress,
    required this.facesRight,
  });

  final double progress;
  final bool facesRight;

  @override
  void paint(Canvas canvas,Size size){
    final t=progress.clamp(0.0,1.0);
    final settle=Curves.easeOutCubic.transform((t/.58).clamp(0.0,1.0));
    final fade=(1-Curves.easeIn.transform(((t-.68)/.32).clamp(0.0,1.0)))
        .clamp(0.0,1.0);
    final ground=Offset(size.width*.5,size.height*.83);
    canvas.drawOval(
      Rect.fromCenter(
        center:ground,
        width:size.width*(.38+.28*settle),
        height:size.height*(.075+.055*settle),
      ),
      Paint()..color=const Color(0xFF554633)
          .withValues(alpha:(.42*fade).clamp(0.0,.42)),
    );

    final direction=facesRight?1.0:-1.0;
    for(var i=0;i<5;i++){
      final phase=((t-.22-i*.055)/.64).clamp(0.0,1.0);
      if(phase<=0)continue;
      final mote=Offset(
        ground.dx+direction*size.width*((i-2)*.055+.035*phase),
        ground.dy-size.height*(.04+.28*phase),
      );
      canvas.drawCircle(
        mote,
        size.shortestSide*(.010+(i%2)*.004),
        Paint()..color=const Color(0xFF9A8763).withValues(
          alpha:(.46*(1-phase)*fade).clamp(0.0,.46),
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TiyanakFoldedDefeatPainter oldDelegate)=>
      oldDelegate.progress!=progress||oldDelegate.facesRight!=facesRight;
}

class _TiyanakHitReactionPainter extends CustomPainter {
  const _TiyanakHitReactionPainter({
    required this.progress,
    required this.heavy,
    required this.facesRight,
  });

  final double progress;
  final bool heavy;
  final bool facesRight;

  @override
  void paint(Canvas canvas,Size size){
    final t=progress.clamp(0.0,1.0);
    final fade=(1-t).clamp(0.0,1.0);
    final direction=facesRight?1.0:-1.0;
    final paint=Paint()
      ..color=const Color(0xFFE4C98D)
          .withValues(alpha:(fade*(heavy ? .38 : .25)).clamp(0.0,.38))
      ..strokeWidth=heavy?1.5:1.0
      ..strokeCap=StrokeCap.round;
    final origin=Offset(
      size.width*(.53+direction*.10),
      size.height*.46,
    );
    final count=heavy?4:2;
    for(var i=0;i<count;i++){
      final spread=(i-(count-1)/2)*size.height*.075;
      canvas.drawLine(
        origin.translate(direction*size.width*.05,spread),
        origin.translate(direction*size.width*(.18+.025*i),spread*.55),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TiyanakHitReactionPainter oldDelegate)=>
      oldDelegate.progress!=progress || oldDelegate.heavy!=heavy ||
      oldDelegate.facesRight!=facesRight;
}


class _TiyanakSummonManifestationPainter extends CustomPainter {
  const _TiyanakSummonManifestationPainter({
    required this.progress,
    required this.facesRight,
  });

  final double progress;
  final bool facesRight;

  @override
  void paint(Canvas canvas,Size size){
    final t=progress.clamp(0.0,1.0);
    final appear=Curves.easeOut.transform((t/.28).clamp(0.0,1.0));
    final fade=(1-Curves.easeIn.transform(((t-.72)/.28).clamp(0.0,1.0)))
        .clamp(0.0,1.0);
    final alpha=appear*fade;
    final center=Offset(size.width*.5,size.height*.76);
    canvas.drawOval(
      Rect.fromCenter(
        center:center,
        width:size.width*(.42+.42*appear),
        height:size.height*(.12+.22*appear),
      ),
      Paint()..color=const Color(0xFF665037).withValues(alpha:.48*alpha),
    );
    final direction=facesRight?1.0:-1.0;
    for(var i=0;i<4;i++){
      final phase=(t*1.35+i*.21).clamp(0.0,1.0);
      final mote=Offset(
        center.dx+direction*size.width*(i-1.5)*.08,
        center.dy-size.height*(.10+.42*phase),
      );
      canvas.drawCircle(
        mote,
        size.width*(.010+i*.002),
        Paint()..color=const Color(0xFFB09A6D)
            .withValues(alpha:(.34*alpha*(1-phase)).clamp(0.0,.34)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TiyanakSummonManifestationPainter oldDelegate)=>
      oldDelegate.progress!=progress || oldDelegate.facesRight!=facesRight;
}


class _TiyanakTaeProjectilePainter extends CustomPainter {
  const _TiyanakTaeProjectilePainter({
    required this.progress,
    required this.facesRight,
  });

  final double progress;
  final bool facesRight;

  @override
  void paint(Canvas canvas,Size size){
    final t=progress.clamp(0.0,1.0);
    final direction=facesRight?1.0:-1.0;
    final start=Offset(size.width*.53,size.height*.48);
    final center=Offset(
      start.dx+direction*size.width*.40*t,
      start.dy-size.height*.10*math.sin(t*math.pi),
    );
    final fade=(1-t*.72).clamp(.20,1.0);
    canvas.drawCircle(
      center,
      size.width*.043,
      Paint()..color=const Color(0xFF51351F).withValues(alpha:fade),
    );
    canvas.drawCircle(
      center.translate(-direction*size.width*.010,-size.height*.010),
      size.width*.015,
      Paint()..color=const Color(0xFF8A6339).withValues(alpha:fade*.72),
    );
  }

  @override
  bool shouldRepaint(covariant _TiyanakTaeProjectilePainter oldDelegate)=>
      oldDelegate.progress!=progress||oldDelegate.facesRight!=facesRight;
}

class _TiyanakBakhoTearsPainter extends CustomPainter {
  const _TiyanakBakhoTearsPainter({
    required this.progress,
    required this.facesRight,
  });

  final double progress;
  final bool facesRight;

  @override
  void paint(Canvas canvas,Size size){
    final t=progress.clamp(0.0,1.0);
    final appear=Curves.easeOutCubic.transform((t/.24).clamp(0.0,1.0));
    final fade=(1-Curves.easeIn.transform(((t-.78)/.22).clamp(0.0,1.0)))
        .clamp(0.0,1.0);
    final alpha=appear*fade;
    final eyeXs=facesRight
        ?<double>[.57,.73]
        :<double>[.27,.43];
    final tearPaint=Paint()
      ..style=PaintingStyle.stroke
      ..strokeCap=StrokeCap.round
      ..strokeWidth=size.shortestSide*.018
      ..color=const Color(0xFF8FA5A6).withValues(alpha:.78*alpha);
    final highlightPaint=Paint()
      ..color=const Color(0xFFC5D1C9).withValues(alpha:.58*alpha);

    for(var i=0;i<eyeXs.length;i++){
      final start=Offset(size.width*eyeXs[i],size.height*(.505+i*.006));
      final length=size.height*(.08+.13*appear)*(i==0?1.0:.88);
      final path=Path()
        ..moveTo(start.dx,start.dy)
        ..quadraticBezierTo(
          start.dx+size.width*(facesRight?-.010:.010),
          start.dy+length*.52,
          start.dx+size.width*(facesRight ? .006 : -.006),
          start.dy+length,
        );
      canvas.drawPath(path,tearPaint);
      final dropPhase=((t-i*.10)/.90).clamp(0.0,1.0);
      final drop=Offset(
        start.dx+size.width*(facesRight ? .006 : -.006),
        start.dy+length+size.height*.16*dropPhase,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center:drop,
          width:size.shortestSide*.030,
          height:size.shortestSide*.044,
        ),
        highlightPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TiyanakBakhoTearsPainter oldDelegate)=>
      oldDelegate.progress!=progress||oldDelegate.facesRight!=facesRight;
}

class _TiyanakCryPressurePainter extends CustomPainter {
  const _TiyanakCryPressurePainter({
    required this.progress,
    required this.facesRight,
  });

  final double progress;
  final bool facesRight;

  @override
  void paint(Canvas canvas,Size size){
    final t=progress.clamp(0.0,1.0);
    final direction=facesRight?1.0:-1.0;
    final origin=Offset(
      size.width*(.50+direction*.035),
      size.height*.46,
    );
    final fade=(1-t).clamp(0.0,1.0);

    for(var i=0;i<3;i++){
      final phase=(t-i*.16).clamp(0.0,1.0);
      if(phase<=0)continue;
      final radius=size.shortestSide*(.08+phase*.38);
      canvas.drawCircle(
        origin,
        radius,
        Paint()
          ..style=PaintingStyle.stroke
          ..strokeWidth=size.shortestSide*(.010-i*.0018)
          ..color=const Color(0xFFC7AC73).withValues(
            alpha:(fade*(.22-i*.045)).clamp(0.0,1.0),
          ),
      );
    }

    final breath=math.sin(t*math.pi).clamp(0.0,1.0);
    final mouthRay=Path()
      ..moveTo(origin.dx,origin.dy)
      ..quadraticBezierTo(
        origin.dx+direction*size.width*.13,
        origin.dy-size.height*.025,
        origin.dx+direction*size.width*.25,
        origin.dy,
      );
    canvas.drawPath(
      mouthRay,
      Paint()
        ..style=PaintingStyle.stroke
        ..strokeCap=StrokeCap.round
        ..strokeWidth=size.shortestSide*.012
        ..color=const Color(0xFF6E6654).withValues(alpha:breath*.30),
    );
  }

  @override
  bool shouldRepaint(covariant _TiyanakCryPressurePainter oldDelegate)=>
      oldDelegate.progress!=progress||oldDelegate.facesRight!=facesRight;
}


class _DefeatParticlePainter extends CustomPainter {
  const _DefeatParticlePainter({required this.progress,required this.owner});
  final double progress;
  final Color owner;
  @override void paint(Canvas canvas,Size size){
    final t=((progress-.34)/.66).clamp(0.0,1.0);
    for(var i=0;i<9;i++){
      final angle=(i/9)*math.pi*2;
      final radius=size.width*(.08+.28*t)*(1+(i%3)*.08);
      final center=Offset(size.width*.5+math.cos(angle)*radius,size.height*.70+math.sin(angle)*radius*.55-size.height*.18*t);
      final r=(2.5-(1.7*t)+(i%2)*.5).clamp(.6,3.0);
      canvas.drawCircle(center,r,Paint()..color=owner.withValues(alpha:(.70*(1-t)).clamp(0.0,.70)));
    }
  }
  @override bool shouldRepaint(covariant _DefeatParticlePainter oldDelegate)=>oldDelegate.progress!=progress||oldDelegate.owner!=owner;
}

class _TikbalangSipaImpactPainter extends CustomPainter {
  const _TikbalangSipaImpactPainter({required this.facesRight});

  final bool facesRight;

  @override
  void paint(Canvas canvas, Size size) {
    final direction = facesRight ? 1.0 : -1.0;
    final center = Offset(
      size.width * (.50 + direction * .28),
      size.height * .62,
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide * .022
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFD9C08A).withValues(alpha: .72);

    canvas.drawArc(
      Rect.fromCircle(
        center: center,
        radius: size.shortestSide * .18,
      ),
      facesRight ? -1.15 : 2.0,
      2.2,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _TikbalangSipaImpactPainter oldDelegate) =>
      oldDelegate.facesRight != facesRight;
}

class _TikbalangIkotIkotPainter extends CustomPainter {
  const _TikbalangIkotIkotPainter({required this.facesRight});

  final bool facesRight;

  @override
  void paint(Canvas canvas, Size size) {
    final direction = facesRight ? 1.0 : -1.0;
    final center = Offset(size.width * .5, size.height * .58);

    for (var i = 0; i < 3; i++) {
      final radius = size.shortestSide * (.20 + i * .10);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.shortestSide * (.018 - i * .003)
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFC9B275).withValues(
          alpha: (.52 - i * .11).clamp(0.0, 1.0),
        );

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        direction > 0 ? -.9 + i * .35 : 2.2 - i * .35,
        direction * 3.9,
        false,
        paint,
      );
    }

    final motePaint = Paint()
      ..color = const Color(0xFF8FA05B).withValues(alpha: .58);

    for (var i = 0; i < 6; i++) {
      final x = center.dx +
          direction * size.width * (.08 + i * .055);
      final y = center.dy -
          size.height * (.18 - (i % 3) * .07);
      canvas.drawCircle(
        Offset(x, y),
        size.shortestSide * (.010 + (i % 2) * .004),
        motePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TikbalangIkotIkotPainter oldDelegate) =>
      oldDelegate.facesRight != facesRight;
}

class _TikbalangHitPainter extends CustomPainter {
  const _TikbalangHitPainter({required this.facesRight});

  final bool facesRight;

  @override
  void paint(Canvas canvas, Size size) {
    final direction = facesRight ? 1.0 : -1.0;
    final center = Offset(
      size.width * (.50 - direction * .18),
      size.height * .46,
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.shortestSide * .020
      ..color = const Color(0xFFE3C98B).withValues(alpha: .68);

    for (var i = 0; i < 3; i++) {
      final dy = (i - 1) * size.height * .085;
      canvas.drawLine(
        center.translate(-direction * size.width * .03, dy),
        center.translate(-direction * size.width * (.20 + i * .025), dy * .55),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TikbalangHitPainter oldDelegate) =>
      oldDelegate.facesRight != facesRight;
}

class _TikbalangSummonPainter extends CustomPainter {
  const _TikbalangSummonPainter({
    required this.progress,
    required this.facesRight,
  });

  final double progress;
  final bool facesRight;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.clamp(0.0, 1.0);
    final direction = facesRight ? 1.0 : -1.0;
    final center = Offset(size.width * .5, size.height * .78);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.shortestSide * .016
      ..color = const Color(0xFFC6A96B).withValues(
        alpha: (.55 * (1 - ((t - .72) / .28).clamp(0.0, 1.0)))
            .clamp(0.0, .55),
      );

    final radius = size.shortestSide * (.16 + .22 * t);
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: radius * 2,
        height: radius * .72,
      ),
      ringPaint,
    );

    final motePaint = Paint()
      ..color = const Color(0xFF87955A).withValues(alpha: .55);

    for (var i = 0; i < 7; i++) {
      final phase = ((t * 1.15) - i * .08).clamp(0.0, 1.0);
      if (phase <= 0) continue;

      final x = center.dx +
          direction * size.width * ((i - 3) * .045 + .02 * phase);
      final y = center.dy - size.height * (.05 + .42 * phase);

      canvas.drawCircle(
        Offset(x, y),
        size.shortestSide * (.008 + (i % 3) * .003),
        motePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TikbalangSummonPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.facesRight != facesRight;
}

class _TikbalangDefeatPainter extends CustomPainter {
  const _TikbalangDefeatPainter({
    required this.progress,
    required this.facesRight,
  });

  final double progress;
  final bool facesRight;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.clamp(0.0, 1.0);
    final direction = facesRight ? 1.0 : -1.0;
    final center = Offset(size.width * .5, size.height * .82);
    final fade =
        (1 - ((t - .68) / .32).clamp(0.0, 1.0)).clamp(0.0, 1.0);

    final dust = Paint()
      ..color = const Color(0xFF8B7652).withValues(alpha: .42 * fade);

    for (var i = 0; i < 7; i++) {
      final phase = ((t - .40) * 2.2 - i * .035).clamp(0.0, 1.0);
      if (phase <= 0) continue;
      canvas.drawCircle(
        Offset(
          center.dx + (i - 3) * size.width * .055 +
              direction * size.width * .015 * phase,
          center.dy - size.height * (.02 + .14 * phase),
        ),
        size.shortestSide * (.012 + (i % 3) * .004),
        dust,
      );
    }

    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: size.width * (.42 + .18 * t),
        height: size.height * .09,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.shortestSide * .014
        ..color = const Color(0xFF6F5D43).withValues(alpha: .34 * fade),
    );
  }

  @override
  bool shouldRepaint(covariant _TikbalangDefeatPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.facesRight != facesRight;
}

class _TikbalangHagisSangaPainter extends CustomPainter {
  const _TikbalangHagisSangaPainter({
    required this.progress,
    required this.returning,
    required this.impactOpacity,
    required this.facesRight,
  });

  final double progress;
  final bool returning;
  final double impactOpacity;
  final bool facesRight;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.clamp(0.0, 1.0);
    final direction = facesRight ? 1.0 : -1.0;
    final start = Offset(
      size.width * (.50 + direction * .02),
      size.height * .48,
    );
    final travel = returning ? (1 - t) : t;
    final center = Offset(
      start.dx + direction * size.width * .38 * travel,
      start.dy - size.height * .11 * math.sin(travel * math.pi),
    );

    final branchPaint = Paint()
      ..color = const Color(0xFF725032).withValues(alpha: .96)
      ..strokeWidth = size.shortestSide * .036
      ..strokeCap = StrokeCap.round;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(direction * (travel * math.pi * 3.4));
    canvas.drawLine(
      Offset(-size.width * .10, 0),
      Offset(size.width * .10, 0),
      branchPaint,
    );
    canvas.drawLine(
      Offset(size.width * .025, 0),
      Offset(size.width * .075, -size.height * .055),
      branchPaint..strokeWidth = size.shortestSide * .020,
    );
    canvas.restore();

    if (impactOpacity > 0) {
      final impact = Offset(
        start.dx + direction * size.width * .40,
        start.dy,
      );
      final impactPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = size.shortestSide * .015
        ..color = const Color(0xFFD2B06A)
            .withValues(alpha: (.72 * impactOpacity).clamp(0.0, .72));

      for (var i = 0; i < 4; i++) {
        final angle = (-.7 + i * .45) * direction;
        final length = size.shortestSide * (.09 + i * .012);
        canvas.drawLine(
          impact,
          impact + Offset(math.cos(angle) * length, math.sin(angle) * length),
          impactPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TikbalangHagisSangaPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.returning != returning ||
      oldDelegate.impactOpacity != impactOpacity ||
      oldDelegate.facesRight != facesRight;
}

class _TikbalangVictoryPainter extends CustomPainter {
  const _TikbalangVictoryPainter({
    required this.progress,
    required this.facesRight,
  });

  final double progress;
  final bool facesRight;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.clamp(0.0, 1.0);
    final direction = facesRight ? 1.0 : -1.0;
    final center = Offset(size.width * .5, size.height * .72);

    final ringAlpha =
        (1 - ((t - .68) / .32).clamp(0.0, 1.0)).clamp(0.0, 1.0);

    for (var i = 0; i < 2; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: size.width * (.42 + i * .13 + .08 * t),
          height: size.height * (.10 + i * .035),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.shortestSide * (.014 - i * .003)
          ..color = const Color(0xFFD0B46B).withValues(
            alpha: (.40 - i * .10) * ringAlpha,
          ),
      );
    }

    final motePaint = Paint()
      ..color = const Color(0xFFA0A866).withValues(alpha: .50 * ringAlpha);

    for (var i = 0; i < 6; i++) {
      final phase = ((t * 1.1) - i * .06).clamp(0.0, 1.0);
      if (phase <= 0) continue;

      final x = center.dx +
          direction * size.width * ((i - 2.5) * .045 + .015 * phase);
      final y = center.dy - size.height * (.04 + .28 * phase);

      canvas.drawCircle(
        Offset(x, y),
        size.shortestSide * (.008 + (i % 2) * .003),
        motePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TikbalangVictoryPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.facesRight != facesRight;
}

class _KapreHampasPainter extends CustomPainter {
  const _KapreHampasPainter({
    required this.impactOpacity,
    required this.shockProgress,
    required this.facesRight,
  });

  final double impactOpacity;
  final double shockProgress;
  final bool facesRight;

  @override
  void paint(Canvas canvas, Size size) {
    final direction = facesRight ? 1.0 : -1.0;
    final impact = Offset(
      size.width * (.50 + direction * .30),
      size.height * .66,
    );

    if (impactOpacity > 0) {
      final slash = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = size.shortestSide * .026
        ..color = const Color(0xFFE3C887)
            .withValues(alpha: (.74 * impactOpacity).clamp(0.0, .74));

      for (var i = 0; i < 3; i++) {
        final dy = (i - 1) * size.height * .055;
        canvas.drawLine(
          impact.translate(-direction * size.width * .16, dy),
          impact.translate(direction * size.width * (.03 + i * .02), dy * .30),
          slash,
        );
      }
    }

    final p = shockProgress.clamp(0.0, 1.0);
    if (p > 0) {
      final alpha = (1 - p).clamp(0.0, 1.0);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width * .5, size.height * .86),
          width: size.width * (.26 + .58 * p),
          height: size.height * (.05 + .12 * p),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.shortestSide * .014
          ..color = const Color(0xFF8A7147)
              .withValues(alpha: (.58 * alpha).clamp(0.0, .58)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _KapreHampasPainter oldDelegate) =>
      oldDelegate.impactOpacity != impactOpacity ||
      oldDelegate.shockProgress != shockProgress ||
      oldDelegate.facesRight != facesRight;
}

class _KapreUsokPainter extends CustomPainter {
  const _KapreUsokPainter({
    required this.smokeProgress,
    required this.burstProgress,
    required this.facesRight,
  });

  final double smokeProgress;
  final double burstProgress;
  final bool facesRight;

  @override
  void paint(Canvas canvas, Size size) {
    final direction = facesRight ? 1.0 : -1.0;
    final smoke = smokeProgress.clamp(0.0, 1.0);
    final burst = burstProgress.clamp(0.0, 1.0);

    final origin = Offset(
      size.width * (.50 + direction * .06),
      size.height * .42,
    );

    final cloudPaint = Paint()
      ..color = const Color(0xFF5D6251)
          .withValues(alpha: (.34 + .32 * burst).clamp(0.0, .66));

    for (var i = 0; i < 8; i++) {
      final phase = ((smoke * 1.18) - i * .055).clamp(0.0, 1.0);
      if (phase <= 0) continue;

      final spread = (i - 3.5) * size.height * .055;
      final forward =
          direction * size.width * (.08 + (.12 + .34 * burst) * phase);

      final center = Offset(
        origin.dx + forward,
        origin.dy + spread - size.height * .08 * phase,
      );

      final radius = size.shortestSide *
          (.040 + .026 * (i % 3) + .055 * phase + .045 * burst);

      canvas.drawCircle(center, radius, cloudPaint);
    }

    if (burst > 0) {
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = size.shortestSide * .016
        ..color = const Color(0xFF8C9277)
            .withValues(alpha: (.50 * (1 - burst)).clamp(0.0, .50));

      canvas.drawOval(
        Rect.fromCenter(
          center: origin.translate(direction * size.width * .16 * burst, 0),
          width: size.width * (.18 + .46 * burst),
          height: size.height * (.10 + .30 * burst),
        ),
        ringPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _KapreUsokPainter oldDelegate) =>
      oldDelegate.smokeProgress != smokeProgress ||
      oldDelegate.burstProgress != burstProgress ||
      oldDelegate.facesRight != facesRight;
}

class _KapreHitPainter extends CustomPainter {
  const _KapreHitPainter({
    required this.flashOpacity,
    required this.debrisProgress,
    required this.facesRight,
  });

  final double flashOpacity;
  final double debrisProgress;
  final bool facesRight;

  @override
  void paint(Canvas canvas, Size size) {
    final direction = facesRight ? 1.0 : -1.0;
    final impact = Offset(
      size.width * (.50 - direction * .18),
      size.height * .42,
    );

    final flash = flashOpacity.clamp(0.0, 1.0);
    if (flash > 0) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = size.shortestSide * .024
        ..color = const Color(0xFFE0BC79)
            .withValues(alpha: (.72 * flash).clamp(0.0, .72));

      for (var i = 0; i < 4; i++) {
        final dy = (i - 1.5) * size.height * .055;
        canvas.drawLine(
          impact.translate(-direction * size.width * .04, dy),
          impact.translate(-direction * size.width * (.16 + .025 * i), dy * .45),
          paint,
        );
      }
    }

    final p = debrisProgress.clamp(0.0, 1.0);
    final debrisPaint = Paint()
      ..color = const Color(0xFF6E5A3D)
          .withValues(alpha: (.50 * (1 - p * .72)).clamp(0.0, .50));

    for (var i = 0; i < 7; i++) {
      final phase = ((p * 1.18) - i * .06).clamp(0.0, 1.0);
      if (phase <= 0) continue;

      final x = impact.dx -
          direction * size.width * (.05 + .10 * phase + i * .012);
      final y = impact.dy -
          size.height * (.02 + .18 * phase) +
          (i - 3) * size.height * .025;

      canvas.drawCircle(
        Offset(x, y),
        size.shortestSide * (.008 + (i % 3) * .003),
        debrisPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _KapreHitPainter oldDelegate) =>
      oldDelegate.flashOpacity != flashOpacity ||
      oldDelegate.debrisProgress != debrisProgress ||
      oldDelegate.facesRight != facesRight;
}

class _KapreSummonPainter extends CustomPainter {
  const _KapreSummonPainter({
    required this.groundOpacity,
    required this.rootProgress,
    required this.smokeProgress,
    required this.settleProgress,
    required this.facesRight,
  });

  final double groundOpacity;
  final double rootProgress;
  final double smokeProgress;
  final double settleProgress;
  final bool facesRight;

  @override
  void paint(Canvas canvas, Size size) {
    final direction = facesRight ? 1.0 : -1.0;
    final ground = groundOpacity.clamp(0.0, 1.0);
    final roots = rootProgress.clamp(0.0, 1.0);
    final smoke = smokeProgress.clamp(0.0, 1.0);
    final settle = settleProgress.clamp(0.0, 1.0);

    final center = Offset(size.width * .5, size.height * .82);

    if (ground > 0) {
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: size.width * (.30 + .52 * roots),
          height: size.height * (.06 + .10 * roots),
        ),
        Paint()
          ..color = const Color(0xFF493A2C)
              .withValues(alpha: (.58 * ground).clamp(0.0, .58)),
      );
    }

    final rootPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.shortestSide * .018
      ..color = const Color(0xFF776041)
          .withValues(alpha: (.56 * (1 - settle * .45)).clamp(0.0, .56));

    for (var i = 0; i < 5; i++) {
      final spread = (i - 2) * size.width * .075;
      final start = center.translate(spread * .32, 0);
      final end = center.translate(
        spread + direction * size.width * .025 * roots,
        -size.height * (.05 + .20 * roots + (i % 2) * .025),
      );
      canvas.drawLine(start, end, rootPaint);
    }

    final smokePaint = Paint()
      ..color = const Color(0xFF5C5F51)
          .withValues(alpha: (.38 * (1 - settle * .35)).clamp(0.0, .38));

    for (var i = 0; i < 8; i++) {
      final phase = ((smoke * 1.20) - i * .055).clamp(0.0, 1.0);
      if (phase <= 0) continue;

      final x = center.dx +
          direction * size.width * ((i - 3.5) * .028 + .025 * phase);
      final y = center.dy -
          size.height * (.05 + .42 * phase) +
          (i % 3) * size.height * .020;

      canvas.drawCircle(
        Offset(x, y),
        size.shortestSide * (.028 + .028 * phase + (i % 2) * .010),
        smokePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _KapreSummonPainter oldDelegate) =>
      oldDelegate.groundOpacity != groundOpacity ||
      oldDelegate.rootProgress != rootProgress ||
      oldDelegate.smokeProgress != smokeProgress ||
      oldDelegate.settleProgress != settleProgress ||
      oldDelegate.facesRight != facesRight;
}

class _KapreDefeatPainter extends CustomPainter {
  const _KapreDefeatPainter({
    required this.dustProgress,
    required this.leafProgress,
    required this.groundShadow,
    required this.facesRight,
  });

  final double dustProgress;
  final double leafProgress;
  final double groundShadow;
  final bool facesRight;

  @override
  void paint(Canvas canvas, Size size) {
    final direction = facesRight ? 1.0 : -1.0;
    final dust = dustProgress.clamp(0.0, 1.0);
    final leaves = leafProgress.clamp(0.0, 1.0);
    final shadow = groundShadow.clamp(0.0, 1.0);

    final ground = Offset(size.width * .5, size.height * .84);

    if (shadow > 0) {
      canvas.drawOval(
        Rect.fromCenter(
          center: ground,
          width: size.width * (.34 + .40 * dust),
          height: size.height * (.05 + .08 * dust),
        ),
        Paint()
          ..color = const Color(0xFF45382C)
              .withValues(alpha: (.52 * shadow).clamp(0.0, .52)),
      );
    }

    final dustPaint = Paint()
      ..color = const Color(0xFF786A55)
          .withValues(alpha: (.42 * (1 - dust * .50)).clamp(0.0, .42));

    for (var i = 0; i < 9; i++) {
      final phase = ((dust * 1.18) - i * .045).clamp(0.0, 1.0);
      if (phase <= 0) continue;

      final x = ground.dx +
          (i - 4) * size.width * .048 +
          direction * size.width * .020 * phase;
      final y = ground.dy - size.height * (.03 + .22 * phase);

      canvas.drawCircle(
        Offset(x, y),
        size.shortestSide * (.010 + (i % 3) * .004),
        dustPaint,
      );
    }

    final leafPaint = Paint()
      ..color = const Color(0xFF70804B)
          .withValues(alpha: (.56 * (1 - leaves * .38)).clamp(0.0, .56));

    for (var i = 0; i < 7; i++) {
      final phase = ((leaves * 1.12) - i * .06).clamp(0.0, 1.0);
      if (phase <= 0) continue;

      final x = ground.dx +
          direction * size.width * ((i - 3) * .045 + .06 * phase);
      final y = ground.dy -
          size.height * (.10 + .34 * phase) +
          (i % 2) * size.height * .025;

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: size.shortestSide * .030,
          height: size.shortestSide * .014,
        ),
        leafPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _KapreDefeatPainter oldDelegate) =>
      oldDelegate.dustProgress != dustProgress ||
      oldDelegate.leafProgress != leafProgress ||
      oldDelegate.groundShadow != groundShadow ||
      oldDelegate.facesRight != facesRight;
}

class _KapreVictoryPainter extends CustomPainter {
  const _KapreVictoryPainter({
    required this.leafProgress,
    required this.smokeProgress,
    required this.auraOpacity,
    required this.settleProgress,
    required this.facesRight,
  });

  final double leafProgress;
  final double smokeProgress;
  final double auraOpacity;
  final double settleProgress;
  final bool facesRight;

  @override
  void paint(Canvas canvas, Size size) {
    final direction = facesRight ? 1.0 : -1.0;
    final leaves = leafProgress.clamp(0.0, 1.0);
    final smoke = smokeProgress.clamp(0.0, 1.0);
    final aura = auraOpacity.clamp(0.0, 1.0);
    final settle = settleProgress.clamp(0.0, 1.0);

    final center = Offset(size.width * .5, size.height * .58);

    if (aura > 0) {
      for (var i = 0; i < 2; i++) {
        canvas.drawOval(
          Rect.fromCenter(
            center: center,
            width: size.width * (.42 + i * .15 + .10 * leaves),
            height: size.height * (.58 + i * .08),
          ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = size.shortestSide * (.014 - i * .003)
            ..color = const Color(0xFF849A59).withValues(
              alpha: ((.34 - i * .08) * aura).clamp(0.0, .34),
            ),
        );
      }
    }

    final leafPaint = Paint()
      ..color = const Color(0xFF7D914D)
          .withValues(alpha: (.62 * (1 - settle * .45)).clamp(0.0, .62));

    for (var i = 0; i < 10; i++) {
      final phase = ((leaves * 1.20) - i * .05).clamp(0.0, 1.0);
      if (phase <= 0) continue;

      final x = center.dx +
          direction * size.width * ((i - 4.5) * .040 + .06 * phase);
      final y = center.dy -
          size.height * (.10 + .34 * phase) +
          (i % 3) * size.height * .035;

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: size.shortestSide * .032,
          height: size.shortestSide * .015,
        ),
        leafPaint,
      );
    }

    final smokePaint = Paint()
      ..color = const Color(0xFF6D6E60)
          .withValues(alpha: (.30 * (1 - settle * .60)).clamp(0.0, .30));

    for (var i = 0; i < 6; i++) {
      final phase = ((smoke * 1.15) - i * .065).clamp(0.0, 1.0);
      if (phase <= 0) continue;

      final x = center.dx +
          direction * size.width * (.06 + .18 * phase + i * .016);
      final y = center.dy -
          size.height * (.02 + .28 * phase) +
          (i % 2) * size.height * .035;

      canvas.drawCircle(
        Offset(x, y),
        size.shortestSide * (.025 + .028 * phase + (i % 2) * .009),
        smokePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _KapreVictoryPainter oldDelegate) =>
      oldDelegate.leafProgress != leafProgress ||
      oldDelegate.smokeProgress != smokeProgress ||
      oldDelegate.auraOpacity != auraOpacity ||
      oldDelegate.settleProgress != settleProgress ||
      oldDelegate.facesRight != facesRight;
}
