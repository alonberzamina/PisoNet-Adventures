part of 'b1_forest_terrain_prototype_screen.dart';

/// Suroy boss art is a dedicated Court overlay, but its actions reuse the
/// same action and attack-choice rings as ordinary Court Beings.
class SuroyPixelCourtBossActionRing extends StatelessWidget {
  const SuroyPixelCourtBossActionRing({super.key,
    required this.choosingAttack, required this.attacks,
    required this.onMove, required this.canMove,
    required this.onAttack, required this.onChoose,
    required this.onDetails, required this.onClose});
  final bool choosingAttack;
  final List<BeingAttack> attacks;
  final VoidCallback onMove;
  final bool canMove;
  final VoidCallback onAttack;
  final ValueChanged<BeingAttack> onChoose;
  final VoidCallback onDetails;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => choosingAttack
      ? _AttackChoiceRing(attackChoices: attacks, onChoose: onChoose,
          onClose: onClose, tutorialTargetLink: null)
      : _BeingActionRing(moveLabel: 'MOVE', canMove: canMove,
          onMove: onMove, onAttack: onAttack, onDetails: onDetails,
          onClose: onClose, tutorialTargetLink: null,
          targetMove: false, targetAttack: false);
}

/// Preview values owned by the already-approved Dula HUD. No match controller.
class SuroyPixelCourtControls {
  const SuroyPixelCourtControls({
    required this.cameraLocked,
    required this.showHexBorders,
    required this.showHexNumbers,
    required this.paused,
    required this.round,
    required this.mayaTurn,
    required this.actionsRemaining,
    required this.showFogOfWar,
    this.onBeingSelected,
    this.onMoveRequested,
    this.canMoveBeing,
    this.onAttackRequested,
    this.canAttackBeing,
    required this.onFeedback,
    this.winnerPlayerId,
  });
  final bool cameraLocked, showHexBorders, showHexNumbers, paused, mayaTurn;
  final int round;
  final int actionsRemaining;
  final bool showFogOfWar;
  final String? winnerPlayerId;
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
  final ValueChanged<String> onFeedback;
}

/// Input is identity/position/state only. There is intentionally no size,
/// multiplier, pixel anchor, asset path, or animation-frame choice here.
class SuroyPixelCourtOverlayGeometry {
  const SuroyPixelCourtOverlayGeometry({
    required this.centers,
    required this.polygons,
    required this.radii,
    this.actionOverlayScale = 1,
  });

  final List<Offset> centers;
  final List<List<Offset>> polygons;
  final List<double> radii;
  /// Compensates for the Court camera just like ordinary Being action rings.
  final double actionOverlayScale;
}

class SuroyPixelCourtVisualBeing {
  const SuroyPixelCourtVisualBeing({
    required this.instanceId,
    required this.beingId,
    required this.ownerId,
    required this.hex,
    required this.hp,
    required this.maxHp,
    this.summonOnMount = true,
    this.playerControllable = true,
    this.gabaManifestation = false,
    this.balatKayoActive = false,
    this.attackPulse = 0,
    this.attackId,
    this.recoilPulse = 0,
    this.receivedDamage = 0,
    this.healPulse = 0,
    this.receivedHealing = 0,
    this.moveSerial = 0,
    this.moveFromHex,
    this.defeatOnMount = false,
    this.facesRightOverride,
  });
  final String instanceId, beingId, ownerId;
  final int hex, hp, maxHp;
  /// Presentation control ownership only. This does not change team/targeting.
  /// False means the Being may still be selected/inspected, but the local
  /// player cannot open MOVE/ATTACK controls for it.
  final bool playerControllable;
  /// Presentation-only Story/QA identity. This never changes team, stats,
  /// targeting, movement, attacks, or ownership.
  final bool gabaManifestation;
  final bool summonOnMount, balatKayoActive;
  final int attackPulse, recoilPulse, receivedDamage, healPulse, receivedHealing;
  final String? attackId;
  /// External Story/PvE movement presentation. These fields only route the
  /// already-existing normal Being move animation; they do not change rules.
  final int moveSerial;
  final int? moveFromHex;
  /// Presentation-only request to play the normal Dula defeat controller
  /// when a transient defeated snapshot is mounted.
  final bool defeatOnMount;
  /// Presentation-only Dula facing override. Null preserves normal ownership
  /// facing; Suroy GABA uses this only to look toward Kapre.
  final bool? facesRightOverride;
}

/// Literal Court 15/16/17 presentation baseline. The original Dula court
/// widget owns its mesh, map art, figure bounds, proportions, foot anchors,
/// sprite runtimes, status overlays, weather, and action-ring rendering.
/// Only ephemeral visual state is held here, never a Dula/Suroy match engine.
class SuroyPixelCourt extends StatefulWidget {
  const SuroyPixelCourt({
    super.key,
    required this.mapAsset,
    required this.beings,
    required this.controls,
    this.defeatedGabaInstanceIds = const <String>{},
    this.defeatedAlliedInstanceIds = const <String>{},
    this.initialSelectedHex,
    this.initialSelectedBeingId,
    this.overlayBuilder,
    this.sceneOverlayBuilder,
    this.interactiveOverlayBuilder,
    this.externalMoveHexes = const <int>{},
    this.sceneFocusHex,
    this.liveGameplay = true,
    this.tutorialMode = false,
    this.introductionPanRequest = 0,
    this.introductionPanRestoreRequest = 0,
    this.animateIntroductionPanRestore = false,
    this.onIntroductionPanComplete,
    this.impactShakeActive = false,
    this.impactShakeSerial = 0,
    this.accessibleHexes,
  });
  final String mapAsset;
  final List<SuroyPixelCourtVisualBeing> beings;
  final SuroyPixelCourtControls controls;
  /// Explicit gameplay truth from Suroy. A GABA disappearing from a visual
  /// list is never enough to mean defeat.
  final Set<String> defeatedGabaInstanceIds;
  /// Explicit allied gameplay truth. Controlled/allied disappearance is also
  /// not treated as defeat unless Suroy's party runtime marks it defeated.
  final Set<String> defeatedAlliedInstanceIds;
  final int? initialSelectedHex;
  final String? initialSelectedBeingId;
  final Widget Function(BuildContext, SuroyPixelCourtOverlayGeometry)? overlayBuilder;
  /// Camera-bound Story presentation painted above the live Court regardless
  /// of the player's fog toggle. Input remains owned by the calling screen.
  final Widget Function(BuildContext, SuroyPixelCourtOverlayGeometry)?
      sceneOverlayBuilder;
  /// Suroy Court choices use the same camera geometry without enabling input
  /// on the story-only scene overlay.
  final Widget Function(BuildContext, SuroyPixelCourtOverlayGeometry)?
      interactiveOverlayBuilder;
  /// Story-controlled movement uses the same Court hex highlighting as Beings.
  final Set<int> externalMoveHexes;
  /// Optional Story-only camera focus. The Court moves its existing camera so
  /// an anchored message remains visible; gameplay position is untouched.
  final int? sceneFocusHex;

  // These select the existing Dula camera presentation branch, not game rules.
  final bool liveGameplay, tutorialMode;
  // Presentation-only request; zero means ordinary play or snapshot restore.
  final int introductionPanRequest;
  final int introductionPanRestoreRequest;
  /// Story-only return tracking. False preserves the established immediate
  /// Manananggal camera restore; true lets a Court-bound projectile travel
  /// with the camera back from the right edge toward its target.
  final bool animateIntroductionPanRestore;
  final VoidCallback? onIntroductionPanComplete;
  /// Suroy story-only impact feedback. This moves the rendered Court, never
  /// its gameplay geometry, camera owner, HUD, or cinematic bars.
  final bool impactShakeActive;
  final int impactShakeSerial;
  /// Optional Suroy Story-access boundary. When supplied, MOVE presentation
  /// only advertises destinations that the live gameplay gate can accept.
  final Set<int>? accessibleHexes;

  @override
  State<SuroyPixelCourt> createState() => _SuroyPixelCourtState();
}

class _SuroyPixelCourtState extends State<SuroyPixelCourt>
    with SingleTickerProviderStateMixin {
  final TransformationController _newCourtCameraController =
      TransformationController();
  final ScrollController _courtScrollController = ScrollController();
  double _newCourtZoom = 1.0;
  late final AnimationController _introductionPan = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 1700),
  )..addListener(_tickIntroductionPan)..addStatusListener(_panStatus);
  int _lastIntroductionPanRequest = 0;
  bool _introductionPanRunning = false;
  bool _introductionPanReturning = false;
  double _panViewportWidth = 0;
  double _panWorldWidth = 0;
  double _panViewportHeight = 0;
  double _panZoom = 1;
  double _panStartY = 0;
  Matrix4? _panOrigin;
  double _panStartX = 0;
  double _panEndX = 0;
  int? _lastSceneFocusHex;

  void _queueSceneFocus(double courtScale, double edgeInset) {
    final hex = widget.sceneFocusHex;
    if (hex == null || hex == _lastSceneFocusHex ||
        hex < 0 || hex >= SuroyPixelCourt3x10Foundation.hexCount) return;
    _lastSceneFocusHex = hex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.sceneFocusHex != hex ||
          _introductionPanRunning || _panViewportWidth <= 0) return;
      final center = _overlayGeometry().centers[hex];
      final zoom = _newCourtCameraController.value.getMaxScaleOnAxis();
      final worldX = edgeInset + center.dx * courtScale;
      final minimum = math.min(0.0, _panViewportWidth - _panWorldWidth * zoom);
      final x = (_panViewportWidth / 2 - worldX * zoom)
          .clamp(minimum, 0.0)
          .toDouble();
      final next = _newCourtCameraController.value.clone()
        ..setEntry(0, 3, x);
      _newCourtCameraController.value = next;
    });
  }

  void _queueIntroductionPan() {
    final request = widget.introductionPanRequest;
    if (request <= _lastIntroductionPanRequest) return;
    _lastIntroductionPanRequest = request;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.introductionPanRequest != request) return;
      if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
        widget.onIntroductionPanComplete?.call();
        return;
      }
      _panOrigin = _newCourtCameraController.value.clone();
      final originScale = _panOrigin!.getMaxScaleOnAxis();
      // Guarantee useful horizontal travel even when the normal Court fits.
      _panZoom = math.max(originScale * 1.45,
          _panViewportWidth / _panWorldWidth * 1.6);
      final ratio = _panZoom / originScale;
      final minimum = math.min(0.0, _panViewportWidth - _panWorldWidth * _panZoom);
      _panStartX = (_panViewportWidth / 2 -
          (_panViewportWidth / 2 - _panOrigin!.entry(0, 3)) * ratio)
          .clamp(minimum, 0.0).toDouble();
      _panStartY = (_panViewportHeight / 2 -
          (_panViewportHeight / 2 - _panOrigin!.entry(1, 3)) * ratio)
          .clamp(_panViewportHeight * (1 - _panZoom), 0.0).toDouble();
      // Reserve a visible sweep after zoom, even if center anchoring would
      // already clamp the camera to the right edge on a wide viewport.
      final reservedTravel = math.min(_panViewportWidth * .42, -minimum);
      _panStartX = math.max(_panStartX, minimum + reservedTravel);
      _panEndX = minimum;
      setState(() => _introductionPanRunning = true);
      _introductionPan.forward(from: 0);
    });
  }

  void _tickIntroductionPan() {
    if (!_introductionPanRunning || _panOrigin == null) return;
    final elapsed = _introductionPan.value * 1700;
    final zoomT = Curves.easeInOutCubic.transform((elapsed / 450).clamp(0.0, 1.0).toDouble());
    final panT = Curves.easeInOutCubic.transform(((elapsed - 450) / 1000).clamp(0.0, 1.0).toDouble());
    final originScale = _panOrigin!.getMaxScaleOnAxis();
    final scale = originScale + (_panZoom - originScale) * zoomT;
    final x = _panOrigin!.entry(0, 3) + (_panStartX - _panOrigin!.entry(0, 3)) * zoomT +
        (_panEndX - _panStartX) * panT;
    final y = _panOrigin!.entry(1, 3) + (_panStartY - _panOrigin!.entry(1, 3)) * zoomT;
    final matrix = Matrix4.identity();
    matrix.setEntry(0, 0, scale);
    matrix.setEntry(1, 1, scale);
    matrix.setEntry(2, 2, scale);
    matrix.setEntry(0, 3, x.clamp(math.min(0.0,
        _panViewportWidth - _panWorldWidth * scale), 0.0).toDouble());
    matrix.setEntry(1, 3, y.clamp(math.min(0.0,
        _panViewportHeight * (1 - scale)), 0.0).toDouble());
    _newCourtCameraController.value = matrix;
  }

  void _restoreIntroductionCamera() {
    if (_panOrigin == null) return;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (widget.animateIntroductionPanRestore && !reduceMotion) {
      _introductionPanReturning = true;
      _introductionPanRunning = true;
      _introductionPan.reverse(from: 1);
      return;
    }
    _introductionPan.stop();
    _introductionPanRunning = false;
    _introductionPanReturning = false;
    _newCourtCameraController.value = _panOrigin!.clone();
    _newCourtZoom = _panOrigin!.getMaxScaleOnAxis();
    _panOrigin = null;
  }

  void _panStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_introductionPanReturning) {
      _completeIntroductionPan();
    } else if (status == AnimationStatus.dismissed &&
        _introductionPanReturning) {
      _introductionPanReturning = false;
      _introductionPanRunning = false;
      if (_panOrigin != null) {
        _newCourtCameraController.value = _panOrigin!.clone();
        _newCourtZoom = _panOrigin!.getMaxScaleOnAxis();
        _panOrigin = null;
      }
      if (mounted) setState(() {});
    }
  }

  void _completeIntroductionPan() {
    if (!_introductionPanRunning) return;
    _introductionPanRunning = false;
    final request = _lastIntroductionPanRequest;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.introductionPanRequest != request) return;
      setState(() {});
      widget.onIntroductionPanComplete?.call();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_introductionPanRunning &&
        (MediaQuery.maybeOf(context)?.disableAnimations ?? false)) {
      _introductionPan.stop();
      _completeIntroductionPan();
    }
  }

  late int? _selectedHex = widget.initialSelectedHex;
  late String? _selectedBeingId = widget.initialSelectedBeingId;
  String? _actionBeingId;
  String? _attackBeingId;
  String? _moveBeingId;
  int _moveSerial = 0;
  bool _moveRequestPending = false;
  final Map<String, int> _attackPulses = <String, int>{};
  final Map<String, String> _attackIds = <String, String>{};
  final Map<String, _B258MoveVisual> _moves = <String, _B258MoveVisual>{};
  final Map<String, int> _visualHexOverrides = <String, int>{};
  BeingAttack? _pendingAttack;
  // M77.27.4: Ikot-Ikot copies Dula's two-step AOE interaction.
  // First tap previews the selected center + six adjacent hexes; tapping the
  // same center again commits the attack. This is presentation-only state.
  int? _pendingHexAttackPreview;
  bool _attackRequestPending = false;
  final Set<String> _pendingSummonIds = <String>{};
  Timer? _moveTimer;
  Timer? _summonTimer;
  final Map<String, Timer> _externalMoveTimers = <String, Timer>{};
  // M76.22.2: external Suroy healing pulses reuse the copied Dula affinity
  // burst/floating-heal presentation; no gameplay healing state is stored here.
  final Map<String, int> _externalHealingByInstance = <String, int>{};
  final Map<String, Timer> _externalHealingTimers = <String, Timer>{};
  // K35: transient labels belong to presentation, not persisted damage totals.
  final Map<String, int> _externalDamageByInstance = <String, int>{};
  final Map<String, Timer> _externalDamageTimers = <String, Timer>{};

  void _clearExternalDamage() {
    for (final timer in _externalDamageTimers.values) {
      timer.cancel();
    }
    _externalDamageTimers.clear();
    _externalDamageByInstance.clear();
  }


  // M76.20: copied Dula defeat lifecycle. Gameplay removes a defeated GABA
  // from activeEnemies immediately; presentation retains only the visual
  // snapshot long enough for the existing BeingBattleFigure defeat animation.
  final Map<String, SuroyPixelCourtVisualBeing> _defeatedPresentation =
      <String, SuroyPixelCourtVisualBeing>{};
  final Map<String, Timer> _defeatedPresentationTimers = <String, Timer>{};

  List<SuroyPixelCourtVisualBeing> get _presentationVisuals =>
      <SuroyPixelCourtVisualBeing>[
        ...widget.beings,
        ..._defeatedPresentation.values,
      ];

  int _effectiveHex(SuroyPixelCourtVisualBeing being) =>
      _visualHexOverrides[being.instanceId] ?? being.hex;

  bool? _gabaFacingTowardKapre(
    SuroyPixelCourtVisualBeing gaba,
    Iterable<SuroyPixelCourtVisualBeing> scene,
  ) {
    if (!gaba.gabaManifestation) return gaba.facesRightOverride;

    SuroyPixelCourtVisualBeing? kapre;
    for (final being in scene) {
      if (!being.gabaManifestation && being.beingId == 'kapre' && being.hp > 0) {
        kapre = being;
        break;
      }
    }
    if (kapre == null) return gaba.facesRightOverride;

    final geometry = _overlayGeometry();
    final gabaHex = _effectiveHex(gaba);
    final kapreHex = _effectiveHex(kapre);
    if (gabaHex < 0 ||
        gabaHex >= geometry.centers.length ||
        kapreHex < 0 ||
        kapreHex >= geometry.centers.length) {
      return gaba.facesRightOverride;
    }

    final gabaX = geometry.centers[gabaHex].dx;
    final kapreX = geometry.centers[kapreHex].dx;
    if ((gabaX - kapreX).abs() < .01) {
      return gaba.facesRightOverride;
    }
    return gabaX < kapreX;
  }

  Map<String, bool> get _facesRightOverrideByInstance {
    final result = <String, bool>{};
    final scene = _presentationVisuals;
    for (final being in scene) {
      final facing = being.gabaManifestation
          ? (being.facesRightOverride ??
              _gabaFacingTowardKapre(being, widget.beings))
          : being.facesRightOverride;
      if (facing != null) result[being.instanceId] = facing;
    }
    return result;
  }

  bool get _manualCameraLocked => widget.controls.cameraLocked;
  bool get _paused => widget.controls.paused;
  String get _currentOwner => widget.controls.mayaTurn ? 'player_a' : 'player_b';
  CourtDefinition get _courtDefinition => CourtRegistry.devCourts.singleWhere(
    (court) => court.usesHexEngagement && court.mapAsset == widget.mapAsset,
    orElse: () => throw StateError('No approved exact-hex Dula court for ${widget.mapAsset}'),
  );

  List<BattleBeingInstance> get _beings => <BattleBeingInstance>[
    for (final visual in _presentationVisuals)
      BattleBeingInstance(
        instanceId: visual.instanceId,
        ownerId: visual.ownerId,
        being: prototypeBeings.firstWhere((being) => being.id == visual.beingId),
        zoneIndex: visual.hex ~/ 6,
        hp: visual.hp,
        maxHp: visual.maxHp,
      ),
  ];

  Map<String, int> get _hexes => <String, int>{
    for (final visual in _presentationVisuals)
      visual.instanceId:
          _visualHexOverrides[visual.instanceId] ?? visual.hex,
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
          !SuroyPixelCourt3x10Foundation.isValidHex(being.hex) ||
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
    _pendingSummonIds.addAll(
      widget.beings
          .where((being) => being.summonOnMount)
          .map((being) => being.instanceId),
    );
    _scheduleSummonClear();
  }

  void _scheduleSummonClear() {
    _summonTimer?.cancel();
    if (_pendingSummonIds.isEmpty) return;
    _summonTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(_pendingSummonIds.clear);
    });
  }

  @override
  void didUpdateWidget(covariant SuroyPixelCourt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.introductionPanRestoreRequest != oldWidget.introductionPanRestoreRequest &&
        widget.introductionPanRestoreRequest == _lastIntroductionPanRequest) {
      _restoreIntroductionCamera();
    }
    if (oldWidget.mapAsset != widget.mapAsset) {
      _introductionPan.stop();
      _introductionPanRunning = false;
      _introductionPanReturning = false;
      _panOrigin = null;
      _moveTimer?.cancel();
      _summonTimer?.cancel();
      _newCourtCameraController.value = Matrix4.identity();
      _newCourtZoom = 1;
      _moves.clear();
      _visualHexOverrides.clear();
      _attackPulses.clear();
      _attackIds.clear();
      for (final timer in _externalHealingTimers.values) {
        timer.cancel();
      }
      _externalHealingTimers.clear();
      _externalHealingByInstance.clear();
      _clearExternalDamage();
      _pendingAttack = null;
      for (final timer in _defeatedPresentationTimers.values) {
        timer.cancel();
      }
      _defeatedPresentationTimers.clear();
      _defeatedPresentation.clear();
      _selectedHex = widget.initialSelectedHex;
      _selectedBeingId = widget.initialSelectedBeingId;
      _actionBeingId = _attackBeingId = _moveBeingId = null;
      _pendingSummonIds
        ..clear()
        ..addAll(
          widget.beings
              .where((being) => being.summonOnMount)
              .map((being) => being.instanceId),
        );
      _scheduleSummonClear();
    } else {
      final oldIds = oldWidget.beings.map((being) => being.instanceId).toSet();
      final added = widget.beings.where(
        (being) => being.summonOnMount && !oldIds.contains(being.instanceId),
      );
      if (added.isNotEmpty) {
        _pendingSummonIds.addAll(added.map((being) => being.instanceId));
        _scheduleSummonClear();
      }

      final oldById = <String, SuroyPixelCourtVisualBeing>{
        for (final being in oldWidget.beings) being.instanceId: being,
      };
      final newIds = widget.beings.map((being) => being.instanceId).toSet();

      for (final id in _externalDamageTimers.keys.toList()) {
        if (!newIds.contains(id)) {
          _externalDamageTimers.remove(id)?.cancel();
          _externalDamageByInstance.remove(id);
        }
      }
      for (final visual in widget.beings) {
        final previous = oldById[visual.instanceId];
        if (previous == null || visual.receivedDamage <= 0 ||
            visual.recoilPulse == previous.recoilPulse) continue;
        final id = visual.instanceId;
        _externalDamageTimers.remove(id)?.cancel();
        _externalDamageByInstance[id] = visual.receivedDamage;
        _externalDamageTimers[id] = Timer(
          const Duration(milliseconds: 820),
          () {
            if (!mounted) return;
            setState(() => _externalDamageByInstance.remove(id));
            _externalDamageTimers.remove(id);
          },
        );
      }

      // Reuse the already-working copied Dula affinity healing presentation.
      // A changed external healPulse opens the same temporary healing window;
      // receivedHealing supplies the real Story heal amount for floating text.
      for (final visual in widget.beings) {
        final old = oldById[visual.instanceId];
        if (old == null ||
            visual.healPulse <= 0 ||
            visual.healPulse == old.healPulse ||
            visual.receivedHealing <= 0) {
          continue;
        }
        final id = visual.instanceId;
        _externalHealingByInstance[id] = visual.receivedHealing;
        _externalHealingTimers[id]?.cancel();
        _externalHealingTimers[id] = Timer(
          const Duration(milliseconds: 1100),
          () {
            if (!mounted) return;
            setState(() => _externalHealingByInstance.remove(id));
            _externalHealingTimers.remove(id)?.cancel();
          },
        );
      }

      // Dula retains defeated figures for 1550 ms before removing their court
      // position. Do the same here, but only as presentation state.
      for (final oldVisual in oldWidget.beings) {
        if (newIds.contains(oldVisual.instanceId)) {
          continue;
        }
        // M76.21.2/M76.27: presentation disappearance is NOT defeat. Only
        // explicit Suroy gameplay truth may enter the copied Dula death
        // lifecycle, for either GABA or allied/controlled Beings.
        if (oldVisual.gabaManifestation) {
          if (!widget.defeatedGabaInstanceIds.contains(oldVisual.instanceId)) {
            continue;
          }
        } else if (!widget.defeatedAlliedInstanceIds
            .contains(oldVisual.instanceId)) {
          continue;
        }

        final id = oldVisual.instanceId;
        _defeatedPresentation[id] = SuroyPixelCourtVisualBeing(
          instanceId: oldVisual.instanceId,
          beingId: oldVisual.beingId,
          ownerId: oldVisual.ownerId,
          hex: oldVisual.hex,
          hp: 0,
          maxHp: oldVisual.maxHp,
          summonOnMount: false,
          playerControllable: false,
          gabaManifestation: oldVisual.gabaManifestation,
          balatKayoActive: oldVisual.balatKayoActive,
          attackPulse: oldVisual.attackPulse,
          attackId: oldVisual.attackId,
          recoilPulse: oldVisual.recoilPulse + 1,
          receivedDamage: oldVisual.receivedDamage,
          healPulse: oldVisual.healPulse,
          receivedHealing: oldVisual.receivedHealing,
          moveSerial: 0,
          defeatOnMount: true,
          facesRightOverride:
              _gabaFacingTowardKapre(oldVisual, oldWidget.beings),
        );

        _defeatedPresentationTimers[id]?.cancel();
        _defeatedPresentationTimers[id] =
            Timer(const Duration(milliseconds: 1550), () {
          if (!mounted) return;
          setState(() {
            _defeatedPresentation.remove(id);
            _visualHexOverrides.remove(id);
            _moves.remove(id);
          });
          _defeatedPresentationTimers.remove(id)?.cancel();
        });
      }

      // If the runtime id becomes live again, live state wins immediately.
      for (final id in newIds) {
        if (_defeatedPresentation.remove(id) != null) {
          _defeatedPresentationTimers.remove(id)?.cancel();
        }
      }

      for (final visual in widget.beings) {
        final old = oldById[visual.instanceId];
        if (old == null ||
            visual.moveSerial == 0 ||
            visual.moveSerial == old.moveSerial ||
            visual.moveFromHex == null ||
            visual.moveFromHex == visual.hex) {
          continue;
        }

        final id = visual.instanceId;
        final serial = visual.moveSerial;
        _visualHexOverrides[id] = visual.moveFromHex!;
        _moves[id] = _B258MoveVisual(
          fromHex: visual.moveFromHex!,
          toHex: visual.hex,
          serial: serial,
        );

        _externalMoveTimers[id]?.cancel();
        _externalMoveTimers[id] =
            Timer(const Duration(milliseconds: 700), () {
          if (!mounted) return;
          final current = _moves[id];
          if (current == null || current.serial != serial) return;
          setState(() {
            _moves.remove(id);
            _visualHexOverrides.remove(id);
          });
          _externalMoveTimers.remove(id)?.cancel();
        });
      }
    }
    if (oldWidget.controls.round != widget.controls.round ||
        oldWidget.controls.mayaTurn != widget.controls.mayaTurn) {
      _actionBeingId = _attackBeingId = _moveBeingId = null;
      _pendingAttack = null;
    }
    final selected = widget.initialSelectedBeingId;
    if (selected != _selectedBeingId) {
      _selectedBeingId = selected;
      _actionBeingId = _attackBeingId = _moveBeingId = null;
      _pendingAttack = null;
    }
    _validateScene();
  }

  @override
  void dispose() {
    _moveTimer?.cancel();
    _summonTimer?.cancel();
    for (final timer in _externalMoveTimers.values) {
      timer.cancel();
    }
    _externalMoveTimers.clear();
    for (final timer in _externalHealingTimers.values) {
      timer.cancel();
    }
    _externalHealingTimers.clear();
    _externalHealingByInstance.clear();
    _clearExternalDamage();
    for (final timer in _defeatedPresentationTimers.values) {
      timer.cancel();
    }
    _defeatedPresentationTimers.clear();
    _defeatedPresentation.clear();
    _introductionPan.dispose();
    _courtScrollController.dispose();
    _newCourtCameraController.dispose();
    super.dispose();
  }

  Set<int> get _moveTargets {
    final id = _moveBeingId;
    final origin = _hexes[id];
    if (id == null || origin == null) return const <int>{};

    SuroyPixelCourtVisualBeing? visual;
    for (final candidate in widget.beings) {
      if (candidate.instanceId == id) {
        visual = candidate;
        break;
      }
    }
    if (visual == null) return const <int>{};

    final occupied = <int>{
      for (final entry in _hexes.entries)
        if (entry.key != id) entry.value,
    };
    final enemyHexes = <int>{
      for (final candidate in widget.beings)
        if (candidate.ownerId != visual.ownerId &&
            _hexes[candidate.instanceId] != null)
          _hexes[candidate.instanceId]!,
    };

    final legal = CourtExactHexTerrainResolver.legalMovementHexes(
      court: _courtDefinition,
      beingId: visual.beingId,
      origin: origin,
      baseMove: combatProfileFor(visual.beingId).move,
      newlySummoned: _pendingSummonIds.contains(id),
      occupiedHexes: occupied,
      enemyHexes: enemyHexes,
    );
    final accessible = widget.accessibleHexes;
    return accessible == null ? legal : legal.intersection(accessible);
  }

  bool _canRequestMove(String instanceId) =>
      !_paused &&
      !_moveRequestPending &&
      _moves.isEmpty &&
      _isPlayerControllable(instanceId) &&
      widget.controls.onMoveRequested != null &&
      (widget.controls.canMoveBeing?.call(instanceId) ?? false);

  bool _canRequestAttack(String instanceId) =>
      !_paused &&
      !_attackRequestPending &&
      _moves.isEmpty &&
      _isPlayerControllable(instanceId) &&
      widget.controls.onAttackRequested != null &&
      (widget.controls.canAttackBeing?.call(instanceId) ?? false);

  bool _isHexTargetAttack(String attackId) =>
      attackId == 'kapre_smoke_burst' ||
      attackId == 'duwende_earth_ripple' ||
      attackId == 'sirena_water_lash' ||
      attackId == 'tikbalang_lost_trail';

  bool _isImmediateAttack(String attackId) =>
      attackId == 'aswang_balat_kayo' ||
      attackId == 'manananggal_pagaspas' ||
      attackId == 'duwende_tabi_tabi_po' ||
      attackId == 'tiyanak_cry';

  void _commitAttackPresentation(String id, BeingAttack attack) {
    final prior = widget.beings
        .firstWhere((being) => being.instanceId == id)
        .attackPulse;
    setState(() {
      _attackPulses[id] = (_attackPulses[id] ?? prior) + 1;
      _attackIds[id] = attack.id;
      _pendingAttack = null;
      _pendingHexAttackPreview = null;
      _attackBeingId = null;
      _actionBeingId = null;
    });
  }

  Future<bool> _requestAttack({
    required String attackerId,
    required BeingAttack attack,
    String? targetId,
    int? targetHex,
  }) async {
    if (!_canRequestAttack(attackerId)) return false;
    final request = widget.controls.onAttackRequested!;
    var accepted = false;
    setState(() => _attackRequestPending = true);
    try {
      accepted = await request(
        attackerId,
        attack.id,
        targetId,
        targetHex,
      );
    } finally {
      if (mounted) setState(() => _attackRequestPending = false);
    }
    if (!mounted || !accepted) return false;
    _commitAttackPresentation(attackerId, attack);
    return true;
  }

  // M76.16.4.1: a visual move is shown only after Suroy accepts the command.
  // There is no local hex override and no second action counter to mutate.
  Future<void> _selectHex(int hex) async {
    if (_paused ||
        _moves.isNotEmpty ||
        _moveRequestPending ||
        _attackRequestPending) {
      return;
    }

    final pending = _pendingAttack;
    final attackerId = _attackBeingId ?? _selectedBeingId;
    if (pending != null &&
        attackerId != null &&
        _isHexTargetAttack(pending.id)) {
      final attackerHex = _hexes[attackerId];
      if (attackerHex == null ||
          !HexEngagementRules.canAttack(
            attackerHex: attackerHex,
            targetHex: hex,
            attack: pending,
          )) {
        widget.controls.onFeedback(
          '${pending.name.toUpperCase()} target hex is out of range.',
        );
        return;
      }

      // M77.27.4: Dula-parity Ikot-Ikot AOE preview/confirm.
      if (pending.id == 'tikbalang_lost_trail') {
        final affected = HexEngagementRules.affectedHexes(
          primaryHex: hex,
          area: pending.area,
        );
        // Dula only accepts an Ikot-Ikot center with the full seven-hex
        // footprint: selected center plus all six adjacent hexes.
        if (affected.length != 7) {
          widget.controls.onFeedback(
            'IKOT-IKOT needs a center hex with all 6 adjacent hexes.',
          );
          return;
        }
        if (_pendingHexAttackPreview != hex) {
          setState(() {
            _pendingHexAttackPreview = hex;
            _selectedHex = hex;
          });
          widget.controls.onFeedback(
            'IKOT-IKOT AREA PREVIEW - tap the center hex again to confirm.',
          );
          return;
        }
      }

      await _requestAttack(
        attackerId: attackerId,
        attack: pending,
        targetHex: hex,
      );
      return;
    }

    final id = _moveBeingId;
    if (id != null && _moveTargets.contains(hex)) {
      if (!_canRequestMove(id)) return;
      final request = widget.controls.onMoveRequested!;
      final from = _hexes[id]!;
      var accepted = false;

      // Dula presentation order: the match may commit immediately, but the
      // figure remains visually anchored to the origin until its 700 ms
      // movement animation completes.
      setState(() {
        _moveRequestPending = true;
        _visualHexOverrides[id] = from;
      });
      try {
        accepted = await request(id, hex);
      } finally {
        if (mounted) setState(() => _moveRequestPending = false);
      }
      if (!mounted) return;
      if (!accepted) {
        setState(() => _visualHexOverrides.remove(id));
        return;
      }

      final serial = ++_moveSerial;
      setState(() {
        _moves[id] = _B258MoveVisual(
          fromHex: from,
          toHex: hex,
          serial: serial,
        );
        _moveBeingId = null;
        _selectedHex = hex;
      });
      _moveTimer?.cancel();
      _moveTimer = Timer(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        final visual = _moves[id];
        if (visual == null || visual.serial != serial) return;
        setState(() {
          _moves.remove(id);
          _visualHexOverrides.remove(id);
        });
      });
      return;
    }
    setState(() { _selectedHex = hex; _actionBeingId = null; });
  }

  void _selectBeing(BattleBeingInstance being) {
    if (_paused || _moves.isNotEmpty || _moveRequestPending) return;
    widget.controls.onBeingSelected?.call(being.instanceId);
    setState(() {
      if (being.ownerId == _currentOwner) {
        _selectedBeingId = being.instanceId;
      }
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
        _moveRequestPending ||
        being.ownerId != _currentOwner ||
        !_isPlayerControllable(being.instanceId)) {
      return;
    }
    widget.controls.onBeingSelected?.call(being.instanceId);
    setState(() {
      _selectedBeingId = _actionBeingId = being.instanceId;
      _attackBeingId = _moveBeingId = null;
    });
  }

  void _closeRings() => setState(() {
    _actionBeingId = _attackBeingId = _moveBeingId = null;
    _pendingAttack = null;
    _pendingHexAttackPreview = null;
  });

  Future<void> _chooseAttack(BeingAttack attack) async {
    final id = _attackBeingId ?? _selectedBeingId;
    if (id == null || !_canRequestAttack(id)) {
      widget.controls.onFeedback('ATTACK is not available for this Being.');
      return;
    }

    if (_isImmediateAttack(attack.id)) {
      await _requestAttack(attackerId: id, attack: attack);
      return;
    }

    setState(() {
      _attackBeingId = id;
      _pendingAttack = attack;
      _pendingHexAttackPreview = null;
      _actionBeingId = null;
      _moveBeingId = null;
    });
  }

  Future<void> _resolveAttackOn(BattleBeingInstance target) async {
    final attack = _pendingAttack;
    final attackerId = _attackBeingId ?? _selectedBeingId;
    if (attack == null || attackerId == null) return;
    if (target.ownerId == _currentOwner) {
      widget.controls.onFeedback('Choose a GABA Being target.');
      return;
    }

    final attackerHex = _hexes[attackerId];
    final targetHex = _hexes[target.instanceId];
    if (attackerHex == null ||
        targetHex == null ||
        !HexEngagementRules.canAttack(
          attackerHex: attackerHex,
          targetHex: targetHex,
          attack: attack,
        )) {
      widget.controls.onFeedback(
        '${attack.name.toUpperCase()} target is out of range.',
      );
      return;
    }

    widget.controls.onBeingSelected?.call(target.instanceId);
    await _requestAttack(
      attackerId: attackerId,
      attack: attack,
      targetId: target.instanceId,
    );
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

  Set<int> get _previewAoeAffectedHexes {
    final attack = _pendingAttack;
    final center = _pendingHexAttackPreview;
    if (attack == null ||
        center == null ||
        attack.id != 'tikbalang_lost_trail') {
      return const <int>{};
    }
    return HexEngagementRules.affectedHexes(
      primaryHex: center,
      area: attack.area,
    );
  }

  Set<int> get _legalAoePrimaryHexes {
    final attack = _pendingAttack;
    final attackerId = _attackBeingId ?? _selectedBeingId;
    if (attack == null || attackerId == null || attack.area == AreaPattern.single) {
      return const <int>{};
    }
    if (attack.id != 'tikbalang_lost_trail') {
      return <int>{for (var hex = 0; hex < 30; hex++) hex};
    }
    final attackerHex = _hexes[attackerId];
    if (attackerHex == null) return const <int>{};
    return <int>{
      for (var hex = 0; hex < 30; hex++)
        if (HexEngagementRules.canAttack(
              attackerHex: attackerHex,
              targetHex: hex,
              attack: attack,
            ) &&
            HexEngagementRules.affectedHexes(
                  primaryHex: hex,
                  area: attack.area,
                ).length ==
                7)
          hex,
    };
  }

  SuroyPixelCourtOverlayGeometry _overlayGeometry({double scale = 1}) {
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
    return SuroyPixelCourtOverlayGeometry(
      centers: List<Offset>.unmodifiable(centers),
      polygons: List<List<Offset>>.unmodifiable(polygons),
      radii: List<double>.unmodifiable(radii),
      actionOverlayScale: 1 / (scale *
          (widget.liveGameplay && !widget.tutorialMode ? _newCourtZoom : 1)),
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
    facesRightOverrideByInstance: _facesRightOverrideByInstance,
    gabaManifestationInstanceIds: <String>{
      for (final being in _presentationVisuals)
        if (being.gabaManifestation) being.instanceId,
    },
    balatKayoActiveInstanceIds: <String>{
      for (final being in widget.beings) if (being.balatKayoActive) being.instanceId,
    },
    newlySummonedInstanceIds: Set<String>.unmodifiable(_pendingSummonIds),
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
    legalMoveHexes: <int>{..._moveTargets, ...widget.externalMoveHexes},
    actionRingBeingInstanceId: _actionBeingId,
    attackBeingInstanceId: _attackBeingId,
    pendingAttack: _pendingAttack,
    aoePrimaryZone: _pendingAttack?.id == 'tikbalang_lost_trail'
        ? _pendingHexAttackPreview
        : null,
    aoeAffectedZones: _previewAoeAffectedHexes,
    legalAoePrimaryZones: _legalAoePrimaryHexes,
    attackPulseByInstance: <String, int>{
      for (final being in _presentationVisuals)
        being.instanceId: being.attackPulse,
      ..._attackPulses,
    },
    attackIdByInstance: <String, String>{
      for (final being in _presentationVisuals)
        if (being.attackId != null) being.instanceId: being.attackId!,
      ..._attackIds,
    },
    onKagatImpact: (_) {},
    recoilPulseByInstance: <String, int>{
      for (final being in _presentationVisuals)
        being.instanceId: being.recoilPulse,
    },
    floatingDamageByInstance: _externalDamageByInstance,
    winnerPlayerId: widget.controls.winnerPlayerId,
    floatingHealByInstance: _externalHealingByInstance,
    healPulseByInstance: <String, int>{
      for (final being in _presentationVisuals)
        being.instanceId: being.healPulse,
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
      if (id == null || !_canRequestMove(id)) return;
      setState(() {
        _moveBeingId = id;
        _actionBeingId = null;
      });
    },
    canBeingMove: (being) =>
        being.ownerId == _currentOwner &&
        _canRequestMove(being.instanceId),
    onBeingAttack: () {
      final id = _selectedBeingId;
      if (id == null || !_canRequestAttack(id)) {
        widget.controls.onFeedback('ATTACK is not available for this Being.');
        return;
      }
      setState(() {
        _attackBeingId = id;
        _actionBeingId = null;
        _pendingAttack = null;
      });
    },
    onBeingDetails: _showDetails,
    onBeingRingClose: _closeRings,
    onAttackChosen: _chooseAttack,
    onAttackTarget: _resolveAttackOn,
  );
    final showFogOverlay =
        widget.overlayBuilder != null && widget.controls.showFogOfWar;
    if (!showFogOverlay && widget.sceneOverlayBuilder == null &&
        widget.interactiveOverlayBuilder == null) {
      return court;
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: court),
        if (showFogOverlay)
          Positioned.fill(
            child: IgnorePointer(
              child: widget.overlayBuilder!(context, _overlayGeometry(scale: scale)),
            ),
          ),
        if (widget.sceneOverlayBuilder != null)
          Positioned.fill(
            child: IgnorePointer(
              child: widget.sceneOverlayBuilder!(
                context,
                _overlayGeometry(scale: scale),
              ),
            ),
          ),
        if (widget.interactiveOverlayBuilder != null)
          Positioned.fill(child: widget.interactiveOverlayBuilder!(
            context, _overlayGeometry(scale: scale),
          )),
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
                  _panViewportWidth = viewport.maxWidth;
                  _panViewportHeight = viewport.maxHeight;
                  _panWorldWidth = scaledWidth + edgeInset * 2;
                  _queueSceneFocus(scale, edgeInset);
                  _queueIntroductionPan();
                  final interactiveCourt = InteractiveViewer(
                    key:ValueKey(_newCourtCameraController),
                    transformationController:_newCourtCameraController,
                    minScale:1.0,
                    maxScale:math.max(1.8, _panOrigin == null ? 1.8 : _panZoom),
                    // B2.55: Zoom Lock freezes scale and vertical manual movement,
                    // but horizontal panning stays available so players can navigate
                    // across Court zones/biomes that do not fit in one viewport.
                    panEnabled:!_introductionPanRunning,
                    panAxis:_manualCameraLocked ? PanAxis.horizontal : PanAxis.free,
                    scaleEnabled:!_manualCameraLocked && !_introductionPanRunning,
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
                  if (!widget.impactShakeActive ||
                      (MediaQuery.maybeOf(context)?.disableAnimations ?? false)) {
                    return interactiveCourt;
                  }
                  return TweenAnimationBuilder<double>(
                    key:ValueKey<String>(
                      'k10612-court-impact-${widget.impactShakeSerial}',
                    ),
                    duration:const Duration(milliseconds:2800),
                    tween:Tween<double>(begin:0,end:1),
                    child:interactiveCourt,
                    builder:(context,value,child){
                      final impact=((value-.56)/.24)
                          .clamp(0.0,1.0).toDouble();
                      final envelope=math.sin(impact*math.pi)*
                          (1-impact*.35);
                      final x=math.sin(impact*math.pi*12)*10*envelope;
                      final y=math.cos(impact*math.pi*9)*5*envelope;
                      return Transform.translate(
                        key:const Key('k10612_kapre_impact_court_shake'),
                        offset:Offset(x,y),
                        child:child,
                      );
                    },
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
