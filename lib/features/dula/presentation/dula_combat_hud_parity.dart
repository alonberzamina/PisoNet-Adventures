part of 'b1_forest_terrain_prototype_screen.dart';

/// Complete Dula presentation baseline for the ephemeral Suroy QA route.
///
/// This instantiates the original private Dula widgets in their original screen
/// positions. No HUD painter, coin renderer, orb, button, or panel is re-created.
/// The fixture is deliberately independent of any match/campaign controller.
/// Interactions exercise presentation only; the supplied court is read-only.
class ApprovedDulaCombatHudParity extends StatefulWidget {
  const ApprovedDulaCombatHudParity({
    super.key,
    required this.court,
    required this.onExit,
    this.useLiveCoinSizing = true,
    this.courtBuilder,
    this.turnOrbSlots = 3,
    this.initialActions = 3,
    this.energyGainPerRound = 1,
    this.energyMax = 5,
    this.enableFogOfWarToggle = false,
  })  : assert(turnOrbSlots > 0),
        assert(initialActions >= 0 && initialActions <= turnOrbSlots);

  final Widget court;
  final Widget Function(BuildContext, DulaParityCourtControls)? courtBuilder;
  final VoidCallback onExit;

  /// Default matches live non-tutorial Dula. False allows direct comparisons
  /// with the existing non-live Dula reference screen in widget tests.
  final bool useLiveCoinSizing;

  /// Number of red holders in this presentation fixture, not a gameplay budget.
  /// The Dula reference keeps three; the Suroy QA caller explicitly selects five.
  final int turnOrbSlots;

  /// Opening/reset fixture charge. Existing preview PASS behavior is unchanged.
  final int initialActions;
  final int energyGainPerRound;
  final int energyMax;

  /// Dev/QA-only presentation switch. Production Dula callers leave this false.
  final bool enableFogOfWarToggle;

  @override
  State<ApprovedDulaCombatHudParity> createState() =>
      _ApprovedDulaCombatHudParityState();
}

class _ApprovedDulaCombatHudParityState
    extends State<ApprovedDulaCombatHudParity> {
  bool _orientationPolicyApplied = false;
  int _round = 1;
  late int _actions = widget.initialActions;
  int _allanCharge = 3;
  int _coinIndex = 0;
  bool _mayaTurn = true;
  bool _paused = false;
  bool _coinActionRingOpen = false;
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
  String? _winnerPlayerId;

  // The exact existing Dula reference tray, not a second Suroy inventory.
  List<({String name, String coinKey, int qty})> get _coins =>
      _B1ForestTerrainPrototypeScreenState._hudCoins;

  bool get _controlsPaused => _paused || _winnerPlayerId != null;

  void _selectCoin(int index) {
    if (_controlsPaused || index < 0 || index >= _coins.length) return;
    setState(() {
      _coinIndex = index;
      _coinActionRingOpen = false;
    });
  }

  void _openCoinRing(int index) {
    if (_controlsPaused || index < 0 || index >= _coins.length) return;
    setState(() {
      _coinIndex = index;
      _coinActionRingOpen = true;
    });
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
    if (_controlsPaused) return;
    // Same local reference-state transition as non-live Dula. This does not
    // advance the supplied court or spend any inventory/campaign resources.
    setState(() {
      if (!_mayaTurn) {
        _round += 1;
        _allanCharge = math.min(widget.energyMax, _allanCharge + widget.energyGainPerRound);
      }
      _mayaTurn = !_mayaTurn;
      _actions = widget.initialActions;
      _coinIndex = 0;
      _coinActionRingOpen = false;
      if (widget.useLiveCoinSizing) {
        final playerName = _mayaTurn ? 'MAYA' : 'DIEGO';
        _transitionText = _mayaTurn
            ? "ROUND $_round \u00b7 $playerName'S TURN"
            : "$playerName'S TURN";
      }
    });
    _transitionTimer?.cancel();
    _transitionTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _transitionText = null);
    });
  }

  Future<void> _requestSurrender() async {
    if (_controlsPaused) return;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF0C1813),
        title: const Text('SURRENDER DULA?',
            style: TextStyle(
                color: Color(0xFFE7CA78), fontWeight: FontWeight.w900)),
        content: const Text('The opponent will win this Dula.',
            style: TextStyle(color: Color(0xFFDCE5DF))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('KEEP PLAYING'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('SURRENDER DULA'),
          ),
        ],
      ),
    ) ?? false;
    if (!mounted || !confirmed) return;
    setState(() => _winnerPlayerId = _mayaTurn ? 'player_b' : 'player_a');
  }

  void _resetPreview() {
    _messageTimer?.cancel();
    _transitionTimer?.cancel();
    setState(() {
      _round = 1;
      _actions = widget.initialActions;
      _allanCharge = 3;
      _coinIndex = 0;
      _mayaTurn = true;
      _paused = false;
      _winnerPlayerId = null;
      _transitionText = null;
      _message = null;
      _coinActionRingOpen = false;
    });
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
            final nanaiVisible = _message != null && _winnerPlayerId == null;
            final parts = _message?.split(' \u2014 ') ?? const <String>[];
            final selected = _coins[_coinIndex];
            return Stack(children: [
              Positioned.fill(
                child: widget.courtBuilder?.call(
                  context,
                  DulaParityCourtControls(
                    cameraLocked: _cameraLocked,
                    showHexBorders: _showHexBorders,
                    showHexNumbers: _showHexNumbers,
                    paused: _controlsPaused,
                    round: _round,
                    mayaTurn: _mayaTurn,
                    winnerPlayerId: _winnerPlayerId,
                    actionsRemaining: _actions,
                    showFogOfWar: _showFogOfWar,
                    onActionSpent: () {
                      if (_actions > 0) {
                        setState(() => _actions -= 1);
                      }
                    },
                    onFeedback: _showFeedback,
                  ),
                ) ?? IgnorePointer(child: widget.court),
              ),
              // Identical back/top/settings slots to the live Dula screen.
              Positioned(
                left:18,top:2,
                child: IconButton.filledTonal(
                  onPressed: widget.onExit,
                  icon: const Icon(Icons.arrow_back),
                ),
              ),
              Positioned(
                left:64,
                right:58,
                top:4,
                child: _GameplayStatusBar(
                  transparentShell: true,
                  uiScale: hudScale,
                  round: _round,
                  dayNightCycleRound: _round,
                  mayaTurn: _mayaTurn,
                  actions: _actions,
                  paused: _paused,
                  seconds: 180,
                  mayaLife: 5, diegoLife: 5,
                  mayaHeartsVisible: Court15HeartHudVisibility.shouldShow(
                    locallyOwned: true,
                    directTarget: false, attackHeld: false, impact: false,
                  ),
                  diegoHeartsVisible: Court15HeartHudVisibility.shouldShow(
                    locallyOwned: false,
                    directTarget: false, attackHeld: false, impact: false,
                  ),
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
                  // No name, status, or turn-label overrides.
                ),
              ),
              _DirectAttackGauntletReceiver(
                playerId: 'player_a',
                deviceStyle: SummoningDeviceAssignment.forPlayer(
                  courtId: CourtRegistry.siquijorHexCourt15.id,
                  playerId: 'player_a',
                ),
                targetable: false, heldForAttack: false, impact: false,
                guardianProtected: false, impactSerial: 0,
                plateBreak: false, hearts: 5, tutorialCompact: false,
                tutorialTargetLink: null, onTap: () {},
              ),
              _DirectAttackGauntletReceiver(
                playerId: 'player_b',
                deviceStyle: SummoningDeviceAssignment.forPlayer(
                  courtId: CourtRegistry.siquijorHexCourt15.id,
                  playerId: 'player_b',
                ),
                targetable: false, heldForAttack: false, impact: false,
                guardianProtected: false, impactSerial: 0,
                plateBreak: false, hearts: 5, tutorialCompact: false,
                tutorialTargetLink: null, onTap: () {},
              ),
              Positioned(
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
              Positioned(
                left:18,
                right:18,
                bottom:14,
                height:68*coinScale,
                child: _CompactBottomHud(
                  uiScale: coinScale,
                  chromeScale: hudScale,
                  paused: _controlsPaused,
                  allanCharge: _allanCharge,
                  actions: _actions.clamp(0, widget.turnOrbSlots).toInt(),
                  maxActions: widget.turnOrbSlots,
                  showTurnOrbs: true,
                  coins: _coins,
                  allanCostForCoin: _allanCostForCoin,
                  selectedIndex: _coinIndex,
                  onPrevious: () => _selectCoin(math.max(0, _coinIndex - 1)),
                  onNext: () =>
                      _selectCoin(math.min(_coins.length - 1, _coinIndex + 1)),
                  onSelectCoin: _selectCoin,
                  onLongPressCoin: _openCoinRing,
                  onSurrender: _requestSurrender,
                  onPass: _pass,
                ),
              ),
              Positioned(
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
                    title: parts.isEmpty ? '' : parts.first,
                    body: parts.skip(1).join(' \u2014 '),
                    action: '', progress: 'COURT FEEDBACK',
                    collapsed: _nanaiCollapsed,
                    timerWarning: false, decisionSeconds: null,
                    onActivate: null, onDecline: null,
                    onToggleCollapsed: () =>
                        setState(() => _nanaiCollapsed = !_nanaiCollapsed),
                  ),
                ),
              ),
              if (_coinActionRingOpen)
                Positioned(
                  left:0,right:0,bottom:16+68*coinScale+4,
                  child: Center(
                    child: _CoinActionRing(
                      coin: selected,
                      isBeing: selected.coinKey.startsWith('being:'),
                      isPower: selected.coinKey.startsWith('power:'),
                      isReactiveOnly: selected.coinKey == 'trap:guardian_veil',
                      onPrimary: () => _showFeedback(
                        '${selected.name} \u2014 HUD parity preview only. '
                        'No Being is summoned and no coin is consumed.',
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
              Positioned(
                right:18,top:4,
                child: IconButton.filledTonal(
                  tooltip: 'Court Settings',
                  onPressed: () =>
                      setState(() => _showCourtSettings = !_showCourtSettings),
                  icon: Icon(_showCourtSettings ? Icons.close : Icons.settings),
                ),
              ),
              if (_showCourtSettings)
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
                        mayaTurn: _mayaTurn,
                      ),
              )),
              if (_winnerPlayerId != null)
                Positioned.fill(
                  child: _VictoryOverlay(
                    winnerPlayerId: _winnerPlayerId!,
                    onPlayAgain: _resetPreview,
                    onBattleTray: widget.onExit,
                  ),
                ),
            ]);
          }),
        ),
      ),
    ),
  );
}
