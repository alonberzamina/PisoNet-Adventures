part of 'b1_forest_terrain_prototype_screen.dart';

/// Complete Dula presentation baseline for the ephemeral Suroy QA route.
///
/// This instantiates the original private Dula widgets in their original screen
/// positions. No HUD painter, coin renderer, orb, button, or panel is re-created.
/// The fixture is deliberately independent of any match/campaign controller.
/// Interactions exercise presentation only; the supplied court is read-only.
class SuroyPixelHudCoin {
  const SuroyPixelHudCoin({
    required this.name,
    required this.coinKey,
    required this.qty,
  });

  final String name;
  final String coinKey;
  final int qty;
}

class SuroyPixelCombatHud extends StatefulWidget {
  const SuroyPixelCombatHud({
    super.key,
    required this.court,
    required this.onExit,
    required this.round,
    required this.playerTurn,
    required this.moveReady,
    required this.attackReady,
    this.actionsRemaining = 5,
    required this.leftLabel,
    required this.leftStatus,
    required this.rightLabel,
    required this.rightStatus,
    required this.trayCoins,
    required this.onPass,
    this.objectiveTitle,
    this.objectiveProgress,
    this.objectiveState,
    this.objectiveActionLabel,
    this.onObjectiveAction,
    this.energyCharge = 3,
    this.useLiveCoinSizing = true,
    this.courtBuilder,
    this.enableFogOfWarToggle = false,
    this.onBeingSelected,
    this.onMoveRequested,
    this.canMoveBeing,
    this.onAttackRequested,
    this.canAttackBeing,
    this.feedbackSerial = 0,
    this.feedbackMessage,
    this.hideChrome = false,
    this.showTrayWhenChromeHidden = false,
    this.tributeTutorialStep,
    this.tributeTutorialSaving = false,
    this.tributeTutorialError,
    this.onGoldCoinSelected,
    this.onGoldCoinHeld,
    this.onGoldTributeRequested,
    this.tributeSelectionActive = false,
    this.tributeSelectionCount = 0,
    this.tributeSelectionSaving = false,
    this.tributeSelectionError,
  });

  final Widget court;
  final Widget Function(BuildContext, SuroyPixelCourtControls)? courtBuilder;
  final VoidCallback onExit;

  // M76.16.4: all combat semantics are supplied by the real Suroy runtime.
  final int round;
  final bool playerTurn;
  final bool moveReady;
  final bool attackReady;
  final int actionsRemaining;
  final String leftLabel;
  final String leftStatus;
  final String rightLabel;
  final String rightStatus;
  final List<SuroyPixelHudCoin> trayCoins;
  final VoidCallback? onPass;
  final String? objectiveTitle;
  final String? objectiveProgress;
  final String? objectiveState;
  final String? objectiveActionLabel;
  final VoidCallback? onObjectiveAction;
  final int energyCharge;

  // Commands leave this presentation layer. Only the owning Suroy runtime
  // validates movement, changes a Being's hex, and consumes its MOVE action.
  final ValueChanged<String>? onBeingSelected;
  final Future<bool> Function(String instanceId, int targetHex)? onMoveRequested;
  final bool Function(String instanceId)? canMoveBeing;
  final Future<bool> Function(
    String attackerInstanceId,
    String attackId,
    String? targetInstanceId,
    int? targetHex,
  )? onAttackRequested;
  final bool Function(String instanceId)? canAttackBeing;

  // Endgame gameplay feedback is injected into the existing Nanai layer.
  final int feedbackSerial;
  final String? feedbackMessage;

  /// Keeps the live Court mounted while temporarily withholding gameplay
  /// chrome for authored in-Court presentation beats.
  final bool hideChrome;
  /// The found story Coin remains visible during Court dialogue.
  final bool showTrayWhenChromeHidden;
  final int? tributeTutorialStep;
  final bool tributeTutorialSaving;
  final String? tributeTutorialError;
  final VoidCallback? onGoldCoinSelected;
  final VoidCallback? onGoldCoinHeld;
  final VoidCallback? onGoldTributeRequested;
  final bool tributeSelectionActive;
  final int tributeSelectionCount;
  final bool tributeSelectionSaving;
  final String? tributeSelectionError;

  /// Default matches the approved production presentation sizing.
  final bool useLiveCoinSizing;

  /// Dev/QA-only presentation switch.
  final bool enableFogOfWarToggle;

  @override
  State<SuroyPixelCombatHud> createState() =>
      _SuroyPixelCombatHudState();
}


class _SuroyObjectiveCenterHud extends StatelessWidget {
  const _SuroyObjectiveCenterHud({
    required this.title,
    this.progress,
    this.stateLabel,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? progress;
  final String? stateLabel;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final significantState = stateLabel == null || stateLabel == 'ACTIVE'
        ? null
        : stateLabel;
    final canAct = onAction != null && actionLabel != null;
    final status = <String>[
      title.toUpperCase(),
      if (progress != null && progress!.isNotEmpty) progress!,
      if (significantState != null) significantState,
    ].join(' · ');

    return Center(
      child:ConstrainedBox(
        constraints:const BoxConstraints(maxWidth:360),
        child:Row(
          mainAxisSize:MainAxisSize.min,
          children:[
            Flexible(
              child:Container(
                key:const Key('m76_16_7_center_objective_status'),
                padding:const EdgeInsets.symmetric(horizontal:9,vertical:4),
                decoration:BoxDecoration(
                  color:const Color(0xFF101A16),
                  borderRadius:BorderRadius.circular(9),
                  border:Border.all(
                    color:const Color(0xFFD0A84E).withValues(alpha:.72),
                  ),
                ),
                child:Text(
                  status,
                  maxLines:1,
                  softWrap:false,
                  overflow:TextOverflow.ellipsis,
                  style:const TextStyle(
                    color:Color(0xFFE7CA78),
                    fontSize:8,
                    fontWeight:FontWeight.w900,
                    letterSpacing:.2,
                  ),
                ),
              ),
            ),
            if(canAct)...[
              const SizedBox(width:5),
              SizedBox(
                height:22,
                child:TextButton(
                  key:const Key('m76_16_7_center_objective_action'),
                  onPressed:onAction,
                  style:TextButton.styleFrom(
                    padding:const EdgeInsets.symmetric(horizontal:8),
                    minimumSize:const Size(0,22),
                    tapTargetSize:MaterialTapTargetSize.shrinkWrap,
                    visualDensity:VisualDensity.compact,
                    foregroundColor:const Color(0xFF0B1511),
                    backgroundColor:const Color(0xFFE7CA78),
                    shape:RoundedRectangleBorder(
                      borderRadius:BorderRadius.circular(7),
                    ),
                  ),
                  child:Text(
                    actionLabel!,
                    maxLines:1,
                    style:const TextStyle(
                      fontSize:7,
                      fontWeight:FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SuroyPixelCombatHudState
    extends State<SuroyPixelCombatHud> {
  bool _orientationPolicyApplied = false;
  int _coinIndex = 0;
  bool _paused = false;
  bool _coinActionRingOpen = false;
  final LayerLink _goldCoinLink = LayerLink();
  final LayerLink _tributeActionLink = LayerLink();
  bool _showCourtSettings = false;
  bool _showFogOfWar = true;
  late bool _cameraLocked = widget.useLiveCoinSizing;
  bool _showHexBorders = true;
  bool _showHexNumbers = false;
  double _music = SiqAudioSnapshot.music;
  double _sfx = SiqAudioSnapshot.sfx;
  bool _musicMuted = SiqAudioSnapshot.musicMuted;
  bool _sfxMuted = SiqAudioSnapshot.sfxMuted;
  double _textScale = 1;
  bool _nanaiCollapsed = false;
  String? _message;
  Timer? _messageTimer;
  Timer? _transitionTimer;
  String? _transitionText;

  List<({String name, String coinKey, int qty})> get _coins => <({
        String name,
        String coinKey,
        int qty,
      })>[
        for (final coin in widget.trayCoins)
          (name: coin.name, coinKey: coin.coinKey, qty: coin.qty),
      ];

  // Locked Suroy rule: five shared actions per player phase. The Dula HUD
  // presentation is reused only for the persistent filled/unfilled orb track.
  int get _actions => widget.playerTurn
      ? widget.actionsRemaining.clamp(0, 5).toInt()
      : 0;

  bool get _controlsPaused =>
      _paused || (!widget.playerTurn && widget.tributeTutorialStep == null);

  void _selectCoin(int index) {
    if (widget.tributeSelectionActive) return;
    if (_controlsPaused || index < 0 || index >= _coins.length) return;
    if (widget.tributeTutorialStep != null && widget.tributeTutorialSaving) return;
    final gold = _coins[index].coinKey == 'story:gold_kaptan';
    if (widget.tributeTutorialStep != null && !gold) return;
    setState(() {
      _coinIndex = index;
      _coinActionRingOpen = false;
    });
    if (gold && widget.tributeTutorialStep == 0) {
      widget.onGoldCoinSelected?.call();
    }
  }

  void _openCoinRing(int index) {
    if (widget.tributeSelectionActive) return;
    if (_controlsPaused || index < 0 || index >= _coins.length) return;
    if (widget.tributeTutorialStep != null && widget.tributeTutorialSaving) return;
    final gold = _coins[index].coinKey == 'story:gold_kaptan';
    if (widget.tributeTutorialStep != null &&
        (!gold || widget.tributeTutorialStep == 0)) return;
    setState(() {
      _coinIndex = index;
      _coinActionRingOpen = true;
    });
    if (gold && widget.tributeTutorialStep == 1) {
      widget.onGoldCoinHeld?.call();
    }
  }

  void _showFeedback(String message) {
    _messageTimer?.cancel();
    setState(() {
      _message = message;
      _nanaiCollapsed = false;
      _coinActionRingOpen = false;
    });
    _messageTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _message = null);
    });
  }

  void _pass() {
    if (_controlsPaused || widget.onPass == null) return;
    widget.onPass!.call();
    setState(() {
      _coinActionRingOpen = false;
      _transitionText = widget.playerTurn ? 'GABA TURN' : 'PLAYER TURN';
    });
    _transitionTimer?.cancel();
    _transitionTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _transitionText = null);
    });
  }

  void _suroySurrenderUnavailable() {
    _showFeedback('SUROY STORY — surrender is not available in this encounter.');
  }


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_orientationPolicyApplied) {
      _orientationPolicyApplied = true;
      OrientationPolicy.applyCourtPolicy();
    }
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _transitionTimer?.cancel();
    OrientationPolicy.applyMenuPolicy();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SuroyPixelCombatHud oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.tributeTutorialStep == null &&
        widget.tributeTutorialStep != null) ||
        (!oldWidget.tributeSelectionActive && widget.tributeSelectionActive)) {
      _nanaiCollapsed = false;
    }

    if (widget.trayCoins.isEmpty) {
      _coinIndex = 0;
      _coinActionRingOpen = false;
    } else if (_coinIndex >= widget.trayCoins.length) {
      _coinIndex = widget.trayCoins.length - 1;
      _coinActionRingOpen = false;
    }

    if (oldWidget.round != widget.round ||
        oldWidget.playerTurn != widget.playerTurn) {
      _coinActionRingOpen = false;
    }

    if (widget.feedbackSerial != oldWidget.feedbackSerial &&
        widget.feedbackMessage != null) {
      _messageTimer?.cancel();
      _message = widget.feedbackMessage;
      _nanaiCollapsed = false;
      _coinActionRingOpen = false;
      _messageTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _message = null);
      });
    }
  }

  // This read-only catalog resolver is copied verbatim from the Dula screen.
  // Its body is compared against that source by the fidelity contract test.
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

  @override
  Widget build(BuildContext context) => AccessibilityTextScope(
    role: AccessibilityTextRole.tactical,
    child: Scaffold(
      backgroundColor: const Color(0xFF06100C),
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            if (_coinActionRingOpen) {
              setState(() => _coinActionRingOpen = false);
            }
          },
          child: LayoutBuilder(builder: (context, c) {
            // Exact current Dula sizing expressions; no Suroy-specific sizes.
            final shortest=math.min(c.maxWidth,c.maxHeight);
            final hudScale=((shortest-420)/520+1.0)
                .clamp(1.0,1.60)
                .toDouble();
            final baseCoinScale=((shortest-420)/620+1.0)
                .clamp(1.0,1.45)
                .toDouble();
            final coinScale=baseCoinScale *
                ((widget.useLiveCoinSizing && shortest>=650)?1.45:1.0);
            final nanaiVisible = _message != null || widget.tributeTutorialStep != null ||
                widget.tributeSelectionActive;
            final parts = _message?.split(' \u2014 ') ?? const <String>[];
            final selected = _coins.isEmpty ? null : _coins[_coinIndex.clamp(0, _coins.length - 1)];
            return Stack(children: [
              Positioned.fill(
                child: widget.courtBuilder?.call(
                  context,
                  SuroyPixelCourtControls(
                    cameraLocked: _cameraLocked,
                    showHexBorders:
                        widget.hideChrome ? false : _showHexBorders,
                    showHexNumbers:
                        widget.hideChrome ? false : _showHexNumbers,
                    paused: _controlsPaused || widget.tributeTutorialStep != null ||
                        widget.tributeSelectionSaving,
                    round: widget.round,
                    mayaTurn: widget.playerTurn,
                    winnerPlayerId: null,
                    actionsRemaining: _actions,
                    showFogOfWar: _showFogOfWar,
                    onBeingSelected: widget.onBeingSelected,
                    onMoveRequested: widget.onMoveRequested,
                    canMoveBeing: widget.canMoveBeing,
                    onAttackRequested: widget.onAttackRequested,
                    canAttackBeing: widget.canAttackBeing,
                    onFeedback: _showFeedback,
                  ),
                ) ?? IgnorePointer(child: widget.court),
              ),
              // Identical back/top/settings slots to the live Dula screen.
              if (!widget.hideChrome) Positioned(
                key: const Key('k10585_suroy_top_hud'),
                left:18,top:2,
                child: IconButton.filledTonal(
                  onPressed: widget.onExit,
                  icon: const Icon(Icons.arrow_back),
                ),
              ),
              if (!widget.hideChrome) Positioned(
                left:64,
                right:58,
                top:4,
                child: _GameplayStatusBar(
                  transparentShell: true,
                  uiScale: hudScale,
                  round: widget.round,
                  dayNightCycleRound: widget.round,
                  mayaTurn: widget.playerTurn,
                  actions: _actions,
                  paused: _paused,
                  seconds: 180,
                  mayaLife: 1, diegoLife: 1,
                  mayaHeartsVisible: false,
                  diegoHeartsVisible: false,
                  mayaGuarded: false, diegoGuarded: false,
                  mayaTargetable: false, diegoTargetable: false,
                  mayaHeartPulse: 0, diegoHeartPulse: 0,
                  aiPlayerId: null, aiDifficulty: null,
                  tutorialDirectTargetLink: null,
                  onPlayerTarget: (_) {},
                  onPause: () => setState(() => _paused = !_paused),
                  cameraLocked: _cameraLocked,
                  onCameraLock: () =>
                      setState(() => _cameraLocked = !_cameraLocked),
                  mayaName: widget.leftLabel,
                  diegoName: widget.rightLabel,
                  mayaStatusOverride: widget.leftStatus,
                  diegoStatusOverride: widget.rightStatus,
                  turnLabelOverride:
                      widget.playerTurn ? 'PLAYER' : 'GABA',
                  centerOverride: widget.objectiveTitle == null
                      ? const SizedBox.shrink()
                      : _SuroyObjectiveCenterHud(
                          title: widget.objectiveTitle!,
                          progress: widget.objectiveProgress,
                          stateLabel: widget.objectiveState,
                          actionLabel: widget.objectiveActionLabel,
                          onAction: widget.onObjectiveAction,
                        ),
                ),
              ),
              if (!widget.hideChrome) Positioned(
                right:8,
                bottom:14,
                width:(c.maxWidth*.124).clamp(99.0,168.0),
                height:(c.maxHeight*.289).clamp(151.0,226.0),
                child: _NanaiAnimatedLayer(
                  visible: nanaiVisible,
                  entranceDelay: Duration.zero,
                  exitDelay: const Duration(milliseconds: 420),
                  enterDuration: const Duration(milliseconds: 520),
                  exitDuration: const Duration(milliseconds: 900),
                  entranceOffset: const Offset(0, 14),
                  exitOffset: const Offset(0, 18),
                  child: const _NanaiPortrait(role: _NanaiRole.baleteHerbalist),
                ),
              ),
              if (!widget.hideChrome || widget.showTrayWhenChromeHidden) Positioned(
                key: const Key('k10585_suroy_bottom_hud'),
                left:18,
                right:18,
                bottom:14,
                height:68*coinScale,
                child: IgnorePointer(
                  ignoring: widget.hideChrome,
                  child: _CompactBottomHud(
                  uiScale: coinScale,
                  chromeScale: hudScale,
                  paused: _controlsPaused || widget.tributeSelectionActive,
                  allanCharge: widget.energyCharge.clamp(0, 5).toInt(),
                  actions: _actions,
                  maxActions: 5,
                  showTurnOrbs: true,
                  coins: _coins,
                  allanCostForCoin: _allanCostForCoin,
                  selectedIndex: _coinIndex,
                  tutorialGoldCoinLink: widget.tributeTutorialStep == null
                      ? null : _goldCoinLink,
                  onPrevious: () => _selectCoin(math.max(0, _coinIndex - 1)),
                  onNext: () =>
                      _selectCoin(math.min(_coins.length - 1, _coinIndex + 1)),
                  onSelectCoin: _selectCoin,
                  onLongPressCoin: _openCoinRing,
                  onSurrender: _suroySurrenderUnavailable,
                  onPass: widget.tributeTutorialStep == null &&
                      !widget.tributeSelectionActive ? _pass : () {},
                  ),
                ),
              ),
              if (!widget.hideChrome) Positioned(
                right:(c.maxWidth*.105).clamp(84.0,142.0)+16,
                bottom:14+68*coinScale+8,
                width:(c.maxWidth*.38).clamp(310.0,520.0),
                child: _NanaiAnimatedLayer(
                  visible: nanaiVisible,
                  entranceDelay: const Duration(milliseconds: 280),
                  exitDelay: Duration.zero,
                  enterDuration: const Duration(milliseconds: 430),
                  exitDuration: const Duration(milliseconds: 420),
                  entranceOffset: const Offset(18, 8),
                  exitOffset: const Offset(12, 5),
                  child: _NanaiMessageBubble(
                    title: widget.tributeSelectionActive
                        ? 'NANAI · KAPTAN TRIBUTE'
                        : widget.tributeTutorialStep == null
                        ? (parts.isEmpty ? '' : parts.first)
                        : 'NANAI · GOLD KAPTAN COIN',
                    body: widget.tributeSelectionActive
                        ? widget.tributeSelectionError ??
                            (widget.tributeSelectionSaving
                                ? 'The three are answering the call…'
                                : 'Select Aswang, Duwende, and Tikbalang on the Court.')
                        : widget.tributeTutorialStep == null
                        ? parts.skip(1).join(' \u2014 ')
                        : widget.tributeTutorialError != null
                        ? widget.tributeTutorialError!
                        : widget.tributeTutorialSaving
                        ? 'Saving your choice…'
                        : switch (widget.tributeTutorialStep!) {
                            0 => 'The Coin we found is in the Battle Tray below.',
                            1 => 'Hold the Gold Kaptan Coin to see its action.',
                            _ => _coinActionRingOpen
                                ? 'Choose Tribute Summon. The choice to begin is yours.'
                                : 'Hold the Gold Kaptan Coin to see Tribute Summon.',
                          },
                    action: widget.tributeSelectionActive
                        ? 'SELECT: ${widget.tributeSelectionCount}/3 BEINGS'
                        : widget.tributeTutorialStep == null
                        ? ''
                        : switch (widget.tributeTutorialStep!) {
                            0 => 'TAP: GOLD KAPTAN COIN',
                            1 => 'HOLD: GOLD KAPTAN COIN',
                            _ => _coinActionRingOpen
                                ? 'TAP: TRIBUTE SUMMON'
                                : 'HOLD: GOLD KAPTAN COIN',
                          },
                    progress: widget.tributeSelectionActive
                        ? 'TRIBUTE SUMMON' : widget.tributeTutorialStep == null
                        ? 'COURT FEEDBACK' : 'ALITAPTAP LESSON',
                    collapsed: _nanaiCollapsed,
                    timerWarning: false, decisionSeconds: null,
                    onActivate: null, onDecline: null,
                    onToggleCollapsed: () =>
                        setState(() => _nanaiCollapsed = !_nanaiCollapsed),
                  ),
                ),
              ),
              if (!widget.hideChrome && _coinActionRingOpen && selected != null)
                Positioned(
                  left:0,right:0,bottom:16+68*coinScale+4,
                  child: Center(
                    child: _CoinActionRing(
                      coin: selected,
                      isBeing: selected.coinKey.startsWith('being:'),
                      isPower: selected.coinKey.startsWith('power:'),
                      isReactiveOnly: selected.coinKey == 'trap:guardian_veil',
                      tutorialPrimaryActionLink:
                          widget.tributeTutorialStep == 2 &&
                                  selected.coinKey == 'story:gold_kaptan'
                              ? _tributeActionLink : null,
                      onPrimary: selected.coinKey == 'story:gold_kaptan' &&
                              widget.tributeTutorialStep == 2
                          ? () {
                              setState(() => _coinActionRingOpen = false);
                              widget.onGoldTributeRequested?.call();
                            }
                          : () => _showFeedback(
                                '${selected.name} \u2014 no action is available here.',
                              ),
                      onDetails: () => _showFeedback(
                        '${selected.name} DETAILS \u2014 '
                        '\u00d7${selected.qty} IN BATTLE TRAY',
                      ),
                      onClose: () =>
                          setState(() => _coinActionRingOpen = false),
                    ),
                  ),
                ),
              if (!widget.hideChrome && widget.tributeTutorialStep != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        CompositedTransformFollower(
                          link: widget.tributeTutorialStep == 2 &&
                                  _coinActionRingOpen
                              ? _tributeActionLink : _goldCoinLink,
                          showWhenUnlinked: false,
                          targetAnchor: Alignment.center,
                          followerAnchor: Alignment.center,
                          child: SizedBox.square(
                            dimension: widget.tributeTutorialStep == 2 &&
                                    _coinActionRingOpen
                                ? 92.0 : (82 * coinScale).clamp(96.0, 136.0).toDouble(),
                            child: const SuroyNanaiTutorialAlitaptapGuide(
                              clearCenter: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (!widget.hideChrome) Positioned(
                right:18,top:4,
                child: IconButton.filledTonal(
                  tooltip: 'Court Settings',
                  onPressed: () =>
                      setState(() => _showCourtSettings = !_showCourtSettings),
                  icon: Icon(_showCourtSettings ? Icons.close : Icons.settings),
                ),
              ),
              if (!widget.hideChrome && _showCourtSettings)
                Positioned(
                  right:18,top:42,width:286,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _CourtSettingsPanel(
                        music: _music, sfx: _sfx,
                        musicMuted: _musicMuted, sfxMuted: _sfxMuted,
                        textScale: _textScale,
                        supportsHexBorders: true,
                        showHexBorders: _showHexBorders,
                        showHexNumbers: _showHexNumbers,
                        cameraLocked: _cameraLocked,
                        onMusic: (v) => setState(() => _music = v),
                        onSfx: (v) => setState(() => _sfx = v),
                        onToggleMusic: () =>
                            setState(() => _musicMuted = !_musicMuted),
                        onToggleSfx: () =>
                            setState(() => _sfxMuted = !_sfxMuted),
                        onTextScale: (v) => setState(() => _textScale = v),
                        onHexBorders: (v) => setState(() => _showHexBorders = v),
                        onHexNumbers: (v) => setState(() => _showHexNumbers = v),
                        onCameraLock: (v) => setState(() => _cameraLocked = v),
                        onClose: () => setState(() => _showCourtSettings = false),
                      ),
                      if (widget.enableFogOfWarToggle) ...[
                        const SizedBox(height: 6),
                        Material(
                          key: const Key('m76_14_1_4_fog_toggle_panel'),
                          color: const Color(0xEE0D1915),
                          borderRadius: BorderRadius.circular(10),
                          child: SwitchListTile.adaptive(
                            key: const Key('m76_14_1_4_fog_toggle'),
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                            title: const Text(
                              'FOG OF WAR',
                              style: TextStyle(
                                color: Color(0xFFE7CA78),
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            subtitle: Text(
                              _showFogOfWar ? 'ON' : 'OFF',
                              style: const TextStyle(
                                color: Color(0xFFDCE5DF),
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            value: _showFogOfWar,
                            onChanged: (value) =>
                                setState(() => _showFogOfWar = value),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              Positioned.fill(child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                reverseDuration: const Duration(milliseconds: 220),
                child: _transitionText == null
                    ? const SizedBox.shrink(key: ValueKey('turn-change-hidden'))
                    : _TurnChangeCenterOverlay(
                        key: ValueKey(_transitionText),
                        message: _transitionText!,
                        mayaTurn: widget.playerTurn,
                      ),
              )),
            ]);
          }),
        ),
      ),
    ),
  );
}
