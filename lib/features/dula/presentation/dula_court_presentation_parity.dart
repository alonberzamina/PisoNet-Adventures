part of 'b1_forest_terrain_prototype_screen.dart';

/// Preview values owned by the already-approved Dula HUD. No match controller.
class DulaParityCourtControls {
  const DulaParityCourtControls({
    required this.cameraLocked,
    required this.showHexBorders,
    required this.showHexNumbers,
    required this.paused,
    required this.round,
    required this.mayaTurn,
    required this.actionsRemaining,
    required this.showFogOfWar,
    required this.onActionSpent,
    required this.onFeedback,
    this.winnerPlayerId,
  });
  final bool cameraLocked, showHexBorders, showHexNumbers, paused, mayaTurn;
  final int round;
  final int actionsRemaining;
  final bool showFogOfWar;
  final String? winnerPlayerId;
  final VoidCallback onActionSpent;
  final ValueChanged<String> onFeedback;
}

/// Input is identity/position/state only. There is intentionally no size,
/// multiplier, pixel anchor, asset path, or animation-frame choice here.
class DulaCourtOverlayGeometry {
  const DulaCourtOverlayGeometry({
    required this.centers,
    required this.polygons,
    required this.radii,
  });

  final List<Offset> centers;
  final List<List<Offset>> polygons;
  final List<double> radii;
}

class DulaCourtVisualBeing {
  const DulaCourtVisualBeing({
    required this.instanceId,
    required this.beingId,
    required this.ownerId,
    required this.hex,
    required this.hp,
    required this.maxHp,
    this.summonOnMount = true,
    this.playerControllable = true,
    this.balatKayoActive = false,
    this.attackPulse = 0,
    this.attackId,
    this.recoilPulse = 0,
    this.receivedDamage = 0,
    this.healPulse = 0,
  });
  final String instanceId, beingId, ownerId;
  final int hex, hp, maxHp;
  /// Presentation control ownership only. This does not change team/targeting.
  /// False means the Being may still be selected/inspected, but the local
  /// player cannot open MOVE/ATTACK controls for it.
  final bool playerControllable;
  final bool summonOnMount, balatKayoActive;
  final int attackPulse, recoilPulse, receivedDamage, healPulse;
  final String? attackId;
}

/// Literal Court 15/16/17 presentation baseline. The original Dula court
/// widget owns its mesh, map art, figure bounds, proportions, foot anchors,
/// sprite runtimes, status overlays, weather, and action-ring rendering.
/// Only ephemeral visual state is held here, never a Dula/Suroy match engine.
class ApprovedDulaCourtParity extends StatefulWidget {
  const ApprovedDulaCourtParity({
    super.key,
    required this.mapAsset,
    required this.beings,
    required this.controls,
    this.initialSelectedHex,
    this.initialSelectedBeingId,
    this.overlayBuilder,
    this.liveGameplay = true,
    this.tutorialMode = false,
  });
  final String mapAsset;
  final List<DulaCourtVisualBeing> beings;
  final DulaParityCourtControls controls;
  final int? initialSelectedHex;
  final String? initialSelectedBeingId;
  final Widget Function(BuildContext, DulaCourtOverlayGeometry)? overlayBuilder;

  // These select the existing Dula camera presentation branch, not game rules.
  final bool liveGameplay, tutorialMode;

  @override
  State<ApprovedDulaCourtParity> createState() => _ApprovedDulaCourtParityState();
}

class _ApprovedDulaCourtParityState extends State<ApprovedDulaCourtParity> {
  final TransformationController _newCourtCameraController =
      TransformationController();
  final ScrollController _courtScrollController = ScrollController();
  double _newCourtZoom = 1.0;
  late int? _selectedHex = widget.initialSelectedHex;
  late String? _selectedBeingId = widget.initialSelectedBeingId;
  String? _actionBeingId;
  String? _attackBeingId;
  String? _moveBeingId;
  int _moveSerial = 0;
  final Map<String, int> _previewHexes = <String, int>{};
  final Map<String, int> _attackPulses = <String, int>{};
  final Map<String, String> _attackIds = <String, String>{};
  final Map<String, _B258MoveVisual> _moves = <String, _B258MoveVisual>{};
  Timer? _moveTimer;

  bool get _manualCameraLocked => widget.controls.cameraLocked;
  bool get _paused => widget.controls.paused;
  String get _currentOwner => widget.controls.mayaTurn ? 'player_a' : 'player_b';
  CourtDefinition get _courtDefinition => CourtRegistry.devCourts.singleWhere(
    (court) => court.usesHexEngagement && court.mapAsset == widget.mapAsset,
    orElse: () => throw StateError('No approved exact-hex Dula court for ${widget.mapAsset}'),
  );

  List<BattleBeingInstance> get _beings => <BattleBeingInstance>[
    for (final visual in widget.beings)
      BattleBeingInstance(
        instanceId: visual.instanceId,
        ownerId: visual.ownerId,
        being: prototypeBeings.firstWhere((being) => being.id == visual.beingId),
        zoneIndex: (_previewHexes[visual.instanceId] ?? visual.hex) ~/ 6,
        hp: visual.hp,
        maxHp: visual.maxHp,
      ),
  ];

  Map<String, int> get _hexes => <String, int>{
    for (final visual in widget.beings)
      visual.instanceId: _previewHexes[visual.instanceId] ?? visual.hex,
  };

  _CourtTimeStage get _timeStage => switch ((math.max(1, widget.controls.round) - 1) % 5) {
    0 => _CourtTimeStage.morning,
    1 => _CourtTimeStage.midday,
    2 => _CourtTimeStage.afternoon,
    3 => _CourtTimeStage.darkNight,
    _ => _CourtTimeStage.dawn,
  };

  void _validateScene() {
    final ids = <String>{};
    for (final being in widget.beings) {
      if (!ids.add(being.instanceId) ||
          !ApprovedCourt3x10Foundation.isValidHex(being.hex) ||
          !(being.ownerId == 'player_a' || being.ownerId == 'player_b') ||
          !prototypeBeings.any((entry) => entry.id == being.beingId)) {
        throw StateError('Invalid court visual snapshot: ${being.instanceId}');
      }
    }
    // Resolve now: an unknown map must not silently turn into Siquijor.
    if (!_courtDefinition.usesHexEngagement) {
      throw StateError('The parity scene requires an approved exact-hex court.');
    }
  }

  @override
  void initState() {
    super.initState();
    _validateScene();
  }

  @override
  void didUpdateWidget(covariant ApprovedDulaCourtParity oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mapAsset != widget.mapAsset) {
      _moveTimer?.cancel();
      _newCourtCameraController.value = Matrix4.identity();
      _newCourtZoom = 1;
      _previewHexes.clear();
      _moves.clear();
      _attackPulses.clear();
      _attackIds.clear();
      _selectedHex = widget.initialSelectedHex;
      _selectedBeingId = widget.initialSelectedBeingId;
      _actionBeingId = _attackBeingId = _moveBeingId = null;
    }
    _validateScene();
  }

  @override
  void dispose() {
    _moveTimer?.cancel();
    _courtScrollController.dispose();
    _newCourtCameraController.dispose();
    super.dispose();
  }

  Set<int> get _moveTargets {
    final origin = _hexes[_moveBeingId];
    if (origin == null) return const <int>{};
    return ApprovedCourt3x10Foundation.adjacentHexes(origin)
        .where((hex) => !_hexes.values.contains(hex)).toSet();
  }

  // Existing Dula controls exercise local poses/placement for visual QA only.
  // No damage, inventory, action cost, objectives, or persistence is updated.
  void _selectHex(int hex) {
    if (_paused || _moves.isNotEmpty) return;
    final id = _moveBeingId;
    if (id != null && _moveTargets.contains(hex)) {
      if (widget.controls.actionsRemaining <= 0 ||
          !_isPlayerControllable(id)) {
        return;
      }
      final from = _hexes[id]!;
      widget.controls.onActionSpent();
      setState(() {
        _moves[id] = _B258MoveVisual(fromHex: from, toHex: hex, serial: ++_moveSerial);
        _moveBeingId = null;
        _selectedHex = hex;
      });
      _moveTimer?.cancel();
      _moveTimer = Timer(const Duration(milliseconds: 680), () {
        if (!mounted) return;
        setState(() {
          _previewHexes[id] = hex;
          _moves.remove(id);
        });
      });
      return;
    }
    setState(() { _selectedHex = hex; _actionBeingId = null; });
  }

  void _selectBeing(BattleBeingInstance being) {
    if (_paused || _moves.isNotEmpty) return;
    setState(() {
      _selectedBeingId = being.instanceId;
      _actionBeingId = null;
    });
  }

  bool _isPlayerControllable(String instanceId) {
    for (final visual in widget.beings) {
      if (visual.instanceId == instanceId) return visual.playerControllable;
    }
    return false;
  }

  void _openBeingRing(BattleBeingInstance being) {
    if (_paused ||
        _moves.isNotEmpty ||
        being.ownerId != _currentOwner ||
        !_isPlayerControllable(being.instanceId)) {
      return;
    }
    setState(() {
      _selectedBeingId = _actionBeingId = being.instanceId;
      _attackBeingId = _moveBeingId = null;
    });
  }

  void _closeRings() => setState(() {
    _actionBeingId = _attackBeingId = _moveBeingId = null;
  });

  void _previewAttack(BeingAttack attack) {
    final id = _attackBeingId;
    if (_paused || id == null) return;
    final prior = widget.beings.firstWhere((being) => being.instanceId == id).attackPulse;
    setState(() {
      _attackPulses[id] = (_attackPulses[id] ?? prior) + 1;
      _attackIds[id] = attack.id;
      _attackBeingId = null;
    });
  }

  void _showDetails() {
    final id = _actionBeingId ?? _selectedBeingId;
    if (id == null) return;
    final being = _beings.firstWhere((entry) => entry.instanceId == id);
    _closeRings();
    widget.controls.onFeedback(
      '${being.being.name.toUpperCase()} DETAILS \u2014 ${being.hp}/${being.maxHp} HP',
    );
  }

  DulaCourtOverlayGeometry _overlayGeometry() {
    const zoneWidth = 300.0;
    const zoneHeight = 430.0;
    const overlap = 118.0;
    const meshHeight = zoneHeight - 32.0;
    final centers = <Offset>[];
    final polygons = <List<Offset>>[];
    final radii = <double>[];
    for (var zone = 0; zone < 5; zone++) {
      final mesh = _PerspectiveHexMesh.artwork(
        const Size(zoneWidth, meshHeight),
        zone,
      );
      final offset = Offset(zone * (zoneWidth - overlap), 32);
      for (var local = 0; local < 6; local++) {
        final polygon = <Offset>[
          for (final point in mesh.polygons[local]) point + offset,
        ];
        final bounds = _polygonBounds(polygon);
        centers.add(mesh.centers[local] + offset);
        polygons.add(polygon);
        radii.add(math.min(bounds.width, bounds.height) / 2);
      }
    }
    return DulaCourtOverlayGeometry(
      centers: List<Offset>.unmodifiable(centers),
      polygons: List<List<Offset>>.unmodifiable(polygons),
      radii: List<double>.unmodifiable(radii),
    );
  }

  Widget _buildOriginalCourt(double scale) {
    final court = _SeamlessSiquijorCourt(
    experimentalAffinityEffect: false,
    showHexBorders: widget.controls.showHexBorders,
    showHexNumbers: widget.controls.showHexNumbers,
    courtDefinition: _courtDefinition,
    selected: _selectedHex,
    onSelect: _selectHex,
    activeBeings: _beings,
    balatKayoActiveInstanceIds: <String>{
      for (final being in widget.beings) if (being.balatKayoActive) being.instanceId,
    },
    newlySummonedInstanceIds: <String>{
      for (final being in widget.beings) if (being.summonOnMount) being.instanceId,
    },
    beingHexByInstance: _hexes,
    temporaryWaterHexes: const <int>{},
    temporaryUsokHexes: const <int>{},
    visibleTraps: const <DeployedTrapInstance>[],
    disabledTrapInstanceIds: const <String>{},
    snareTriggerHex: null,
    actionOverlayScale: 1 / (scale * (widget.liveGameplay && !widget.tutorialMode ? _newCourtZoom : 1.0)),
    selectedBeingInstanceId: _selectedBeingId,
    summonHomeZone: null,
    pendingSummonHex: null,
    trapDeployHexes: const <int>{},
    pendingTrapHex: null,
    legalMoveHexes: _moveTargets,
    actionRingBeingInstanceId: _actionBeingId,
    attackBeingInstanceId: _attackBeingId,
    pendingAttack: null,
    aoePrimaryZone: null,
    aoeAffectedZones: const <int>{},
    legalAoePrimaryZones: const <int>{},
    attackPulseByInstance: <String, int>{
      for (final being in widget.beings) being.instanceId: being.attackPulse,
      ..._attackPulses,
    },
    attackIdByInstance: <String, String>{
      for (final being in widget.beings)
        if (being.attackId != null) being.instanceId: being.attackId!,
      ..._attackIds,
    },
    onKagatImpact: (_) {},
    recoilPulseByInstance: <String, int>{
      for (final being in widget.beings) being.instanceId: being.recoilPulse,
    },
    floatingDamageByInstance: <String, int>{
      for (final being in widget.beings)
        if (being.receivedDamage > 0) being.instanceId: being.receivedDamage,
    },
    winnerPlayerId: widget.controls.winnerPlayerId,
    floatingHealByInstance: const <String, int>{},
    healPulseByInstance: <String, int>{
      for (final being in widget.beings) being.instanceId: being.healPulse,
    },
    moveVisualByInstance: _moves,
    sirenaWaterTravelInstanceIds: const <String>{},
    tutorialTargetLink: null,
    tutorialTargetBeingInstanceId: null,
    tutorialTargetHex: null,
    tutorialTargetMoveAction: false,
    tutorialTargetAttackAction: false,
    tutorialTargetAttackChoice: false,
    timeStage: _timeStage,
    weather: _CourtWeather.clear,
    onBeingTap: _selectBeing,
    onBeingLongPress: _openBeingRing,
    onBeingMove: () {
      final id = _selectedBeingId;
      if (id == null || !_isPlayerControllable(id)) return;
      setState(() {
        _moveBeingId = id;
        _actionBeingId = null;
      });
    },
    canBeingMove: (being) =>
        !_paused &&
        _moves.isEmpty &&
        widget.controls.actionsRemaining > 0 &&
        being.ownerId == _currentOwner &&
        _isPlayerControllable(being.instanceId),
    onBeingAttack: () {
      final id = _selectedBeingId;
      if (id == null || !_isPlayerControllable(id)) return;
      setState(() {
        _attackBeingId = id;
        _actionBeingId = null;
      });
    },
    onBeingDetails: _showDetails,
    onBeingRingClose: _closeRings,
    onAttackChosen: _previewAttack,
    onAttackTarget: (_) {},
  );
    if (widget.overlayBuilder == null || !widget.controls.showFogOfWar) {
      return court;
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: court),
        Positioned.fill(
          child: IgnorePointer(
            child: widget.overlayBuilder!(context, _overlayGeometry()),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, outer) {
      final shortest = math.min(outer.maxWidth, outer.maxHeight);
      final baseCoinScale = ((shortest - 420) / 620 + 1.0).clamp(1.0, 1.45).toDouble();
      final coinScale = baseCoinScale *
          ((widget.liveGameplay && !widget.tutorialMode && shortest >= 650) ? 1.45 : 1.0);
      return Stack(children: [
        const Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _Backdrop()))),
        // Original viewport slot below, lifted from the working Dula build.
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
                              child:_buildOriginalCourt(scale),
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
      ]);
    });
  }
}
