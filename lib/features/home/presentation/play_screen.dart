import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../app/accessibility_motion.dart';
import '../../../app/app_state.dart';
import '../../../app/mythic_ui.dart';
import '../../../app/orientation_policy.dart';
import '../../../app/pisonet_ui_architecture.dart';
import '../../../data/prototype_beings.dart';
import '../../../data/prototype_traps.dart';
import '../../coins/presentation/coin_detail_screen.dart';
import '../../coins/presentation/coin_art.dart';
import '../../coins/presentation/collection_screen.dart';
import 'settings_screen.dart';
import 'ui_component_gallery_screen.dart';
import '../../dula/presentation/dula_court_screen.dart';
import '../../dula/presentation/b2_35_gameplay_migration_lab_screen.dart';
import '../../dula/presentation/b1_forest_terrain_prototype_screen.dart';
import '../../dula/domain/pisonet_court_services.dart';
import '../../dula/domain/affinity_effect_type.dart';
import '../../dula/domain/dev_dula_runtime_rules.dart';
import 'approved_screens.dart';
import '../domain/dev_tray_rules.dart';
import '../domain/dev_match_config_store.dart';
import '../domain/dev_test_tray_store.dart';
import 'tutorial_tray_screen.dart';

class PlayScreen extends StatelessWidget {
  const PlayScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: const PisonetScreenHeader(title: 'PLAY', baybayin: 'ᜎᜇᜓ'),
      body: MythicBackdrop(
        child: SafeArea(
          top: false,
          child: PisonetResponsiveBuilder(builder: (context, spec) {
            final landscape = spec.isLandscape;
            final compact = spec.layout == PisonetLayoutClass.smallPhone || spec.layout == PisonetLayoutClass.compactLandscape;
            if (!landscape) {
              final tabletPortrait = spec.layout == PisonetLayoutClass.tabletPortrait;
              return Center(child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(spec.pagePadding, spec.pagePadding, spec.pagePadding, 28),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  SizedBox(height: tabletPortrait ? 360 : 260, child: _dula(context, compact: false)),
                  SizedBox(height: spec.gap),
                  SizedBox(height: tabletPortrait ? 200 : 150, child: _ai(context, compact: true)),
                  SizedBox(height: spec.gap),
                  SizedBox(height: tabletPortrait ? 200 : 150, child: _suroy(context, compact: true)),
                  SizedBox(height: spec.gap),
                  SizedBox(height: tabletPortrait ? 200 : 150, child: _howToPlay(context, compact: true)),
                  if (DeveloperTrayEntry.visible) ...[
                    SizedBox(height: spec.gap),
                    SizedBox(height: tabletPortrait ? 170 : 130, child: _devTray(context, compact: true)),
                  ],
                ]),
              )));
            }
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Padding(
                  padding: EdgeInsets.all(spec.pagePadding),
                  child: Column(children: [
                    Expanded(
                      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Expanded(flex: 47, child: _dula(context, compact: compact)),
                        SizedBox(width: compact ? 10 : 16),
                        Expanded(
                          flex: 53,
                          child: Column(children: [
                            Expanded(child: _ai(context, compact: true)),
                            SizedBox(height: compact ? 8 : 12),
                            Expanded(child: _suroy(context, compact: true)),
                            SizedBox(height: compact ? 8 : 12),
                            Expanded(child: _howToPlay(context, compact: true)),
                          ]),
                        ),
                      ]),
                    ),
                    if (DeveloperTrayEntry.visible) ...[
                      SizedBox(height: compact ? 8 : 12),
                      SizedBox(height: compact ? 72 : 100, child: _devTray(context, compact: true)),
                    ],
                  ]),
                ),
              ),
            );
          }),
        ),
      ),
    );

  Widget _dula(BuildContext context, {required bool compact}) => IllustratedDestinationPanel(key: const ValueKey('dula-mode-button'), imageAsset: 'assets/ui/mockup_graphics/play/dula.jpg', title: 'DULA', subtitle: 'PLAY AGAINST PEOPLE', compact: compact, onTap: () => openPage(context, const DulaModeScreen()));
  Widget _ai(BuildContext context, {required bool compact}) => IllustratedDestinationPanel(key: const ValueKey('dula-ai-button'), imageAsset: 'assets/ui/mockup_graphics/play/dula_ai.jpg', title: 'DULA VS AI', subtitle: 'CHALLENGE MAYA OR DIEGO', compact: compact, onTap: () => openPage(context, const DulaAiScreen()));
  Widget _suroy(BuildContext context, {required bool compact}) => IllustratedDestinationPanel(key: const ValueKey('suroy-button'), imageAsset: 'assets/ui/mockup_graphics/play/suroy.jpg', title: 'SUROY', subtitle: 'STORY ADVENTURE', compact: compact, onTap: () => openPage(context, const SuroyScreen()));
  Widget _howToPlay(BuildContext context, {required bool compact}) => IllustratedDestinationPanel(key: const ValueKey('how-to-play-button'), imageAsset: 'assets/ui/mockup_graphics/play/how_to_play.jpg', title: 'HOW TO PLAY', subtitle: 'LEARN THE GAME', compact: compact, onTap: () => openPage(context, const TutorialTrayScreen()));
  Widget _devTray(BuildContext context, {required bool compact}) => IllustratedDestinationPanel(key: const ValueKey('test-tray-button'), imageAsset: 'assets/ui/mockup_graphics/play/dev_tray.jpg', title: "DEV'S TRAY", subtitle: 'GAMEPLAY TESTING · DEV BUILD ONLY', compact: compact, onTap: () => openPage(context, const DevTrayHubScreen()));
}

const double battleTrayCoinFlipTempo=2.0;
const Duration battleTrayCoinFlipDuration=Duration(milliseconds:3000);

/// Physical-device pacing for the Battle Tray coin.
///
/// The opening hold makes the tap readable, while the closing hold prevents
/// the revealed face from flashing past on high-refresh-rate phones. The
/// motion remains elapsed-time based through [TweenAnimationBuilder].
class BattleTrayCoinFlipCurve extends Curve {
  const BattleTrayCoinFlipCurve();

  static const double anticipationEnd=.14;
  static const double resultHoldStart=.82;

  @override
  double transformInternal(double t) {
    if(t<=anticipationEnd)return 0;
    if(t>=resultHoldStart)return 1;
    final motion=(t-anticipationEnd)/(resultHoldStart-anticipationEnd);
    return motion*motion*(3-2*motion);
  }
}

enum _TrayFilter { all, beings, traps, power }

class TrayScreen extends StatefulWidget {
  const TrayScreen({super.key, required this.testTray,this.returnToLocalDula=false});
  final bool testTray;
  final bool returnToLocalDula;

  @override
  State<TrayScreen> createState() => _TrayScreenState();
}

class _TrayScreenState extends State<TrayScreen> {
  late PageController _carouselController;
  double _carouselViewportFraction = .60;
  int _focusedIndex = 0;
  int _carouselPage = 10000;
  _TrayFilter _filter = _TrayFilter.all;
  final Set<String> _flippedCoins = <String>{};
  String? _ringCoinKey;
  final AudioPlayer _traySfx = AudioPlayer();
  double _traySwipeDistanceX = 0;
  late String _selectedCourtId;
  final AffinityEffectType _affinityEffectType=AffinityEffectType.type1;

    int get _devTrayLimit => DevTrayRulesStore.current.battleTrayCoinLimit;

  Map<String, int> _activeTray(AppState state) =>
      widget.testTray ? DevTestTrayStore.trayForLimit(_devTrayLimit) : state.tray;

  int _activeTrayCount(AppState state) => widget.testTray
      ? DevTestTrayStore.countForLimit(_devTrayLimit)
      : state.trayCount;

  int _activeTrayQty(AppState state, String key) => widget.testTray
      ? DevTestTrayStore.quantityForLimit(_devTrayLimit, key)
      : state.trayQty(key);



  void _activeRemove(AppState state, String key, [int amount = 1]) {
    if (widget.testTray) {
      DevTestTrayStore.remove(_devTrayLimit, key, amount);
      setState(() {});
    } else {
      state.remove(key, amount);
    }
  }

  void _ensureDevTrayFilled() {
    if (!widget.testTray) return;
    DevTestTrayStore.ensureFilledForLimit(_devTrayLimit);
  }

  Future<void> _restorePersistentDevTray() async {
    if (!widget.testTray) return;

    await DevTrayRulesStore.restorePersisted();
    await DevMatchConfigStore.restoreCourt();
    await DevTestTrayStore.restorePersisted();
    DevTestTrayStore.ensureFilledForLimit(_devTrayLimit);

    if (!mounted) return;
    setState(() {
      _selectedCourtId = DevMatchConfigStore.selectedCourtId;
      _focusedIndex = 0;
      _carouselPage = 10000;
      _ringCoinKey = null;
    });
    if (_carouselController.hasClients) {
      _carouselController.jumpToPage(_carouselPage);
    }
  }

  void _setDevTrayLimit(int limit) {
    if (!widget.testTray ||
        limit == DevTrayRulesStore.current.battleTrayCoinLimit) {
      return;
    }

    final rules = DevTrayRulesStore.current;
    DevTrayRulesStore.save(
      DevTrayRules(
        initialEnergy: rules.initialEnergy,
        energyGainPerRound: rules.energyGainPerRound,
        maxMoveOrAttackPerBeing: rules.maxMoveOrAttackPerBeing,
        maxActionsPerTurn: rules.maxActionsPerTurn,
        maxSummonedBeingsPerGame: rules.maxSummonedBeingsPerGame,
        battleTrayCoinLimit: limit,
      ),
    );
    DevTestTrayStore.ensureFilledForLimit(limit);

    setState(() {
      _focusedIndex = 0;
      _carouselPage = 10000;
      _ringCoinKey = null;
    });
    if (_carouselController.hasClients) {
      _carouselController.jumpToPage(_carouselPage);
    }
  }

@override
  void initState() {
    super.initState();
    _ensureDevTrayFilled();
    _selectedCourtId = widget.testTray
        ? BibayCourtManifest.siquijorHexCourt15.id
        : BibayCourtManifest.defaultCourtId;
    _carouselController = PageController(initialPage: _carouselPage, viewportFraction: _carouselViewportFraction);
    _restorePersistentDevTray();
  }

  @override
  void dispose() {
    _carouselController.dispose();
    _traySfx.dispose();
    super.dispose();
  }

  String _name(String key) {
    final p = key.split(':');
    return p[0] == 'being'
        ? prototypeBeings.firstWhere((b) => b.id == p[1]).name
        : prototypeTraps.firstWhere((t) => t.id == p[1]).name;
  }

  void _details(BuildContext context, String key) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CoinDetailScreen(coinKey: key)),
      );

  Future<void> _flipCoin(String key) async {
    if (_ringCoinKey != null) return;
    try {
      await _traySfx.stop();
      await _traySfx.play(AssetSource('audio/sfx/coin_flip.wav'), volume: .82);
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      if (!_flippedCoins.add(key)) _flippedCoins.remove(key);
    });
  }

  void _openTrayRing(String key) {
    setState(() {
      _ringCoinKey = key;
      _flippedCoins.remove(key);
    });
  }

  void _closeTrayRing() {
    if (_ringCoinKey != null) setState(() => _ringCoinKey = null);
  }

  void _ringDetails(BuildContext context, String key) {
    _closeTrayRing();
    _details(context, key);
  }

  void _ringRemove(BuildContext context, String key) {
    final state = AppStateScope.of(context);
    if (_activeTrayQty(state, key) > 0) _activeRemove(state, key);
    _closeTrayRing();
  }

  Future<void> _ringReplace(BuildContext context, String key) async {
    _closeTrayRing();
    if (!widget.testTray) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const CollectionScreen()),
      );
      return;
    }
    await _openDevCoinPicker(context, replaceKey: key);
  }

  String _devCoinName(String key) {
    final parts = key.split(':');
    if (parts.length < 2) return key.toUpperCase();
    final type = parts.first;
    final id = parts.sublist(1).join(':');

    if (type == 'being') {
      for (final being in prototypeBeings) {
        if (being.id == id) return being.name;
      }
    }

    for (final trap in prototypeTraps) {
      if (trap.id == id) return trap.name;
    }

    return id
        .replaceAll('_', ' ')
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map(
          (word) =>
              '${word.substring(0, 1).toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  Future<void> _openDevCoinPicker(
    BuildContext context, {
    String? replaceKey,
  }) async {
    if (!widget.testTray) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CollectionScreen()),
      );
      return;
    }

    final state = AppStateScope.of(context);
    final replacing = replaceKey != null;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(replacing ? 'REPLACE TEST COIN' : 'TEST COIN COLLECTION'),
        content: SizedBox(
          width: 720,
          height: 500,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                replacing
                    ? 'Choose one isolated Dev coin to replace '
                        '${_devCoinName(replaceKey)}.'
                    : 'Choose a coin from the isolated Dev inventory. '
                        'Production Collection and Battle Tray are unchanged.',
                style: const TextStyle(color: MythicColors.muted),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 180,
                    mainAxisExtent: 205,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemCount: DevTestTrayStore.inventoryKeys.length,
                  itemBuilder: (context, index) {
                    final key = DevTestTrayStore.inventoryKeys[index];
                    final currentQty =
                        DevTestTrayStore.quantityForLimit(_devTrayLimit, key);
                    final inventoryQty =
                        DevTestTrayStore.inventoryQuantity(key);
                    final allowed = replacing
                        ? DevTestTrayStore.canReplace(
                            _devTrayLimit,
                            replaceKey,
                            key,
                          )
                        : DevTestTrayStore.canAdd(_devTrayLimit, key);

                    return Opacity(
                      opacity: allowed ? 1 : .42,
                      child: InkWell(
                        onTap: !allowed
                            ? null
                            : () {
                                if (replacing) {
                                  DevTestTrayStore.replace(
                                    _devTrayLimit,
                                    replaceKey,
                                    key,
                                  );
                                } else {
                                  DevTestTrayStore.add(_devTrayLimit, key);
                                }
                                Navigator.pop(dialogContext);
                              },
                        child: OrnateFrame(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            children: [
                              Expanded(
                                child: Image.asset(
                                  coinAssetPath(key),
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.toll_outlined,
                                    color: MythicColors.brassBright,
                                    size: 56,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _devCoinName(key).toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'Cinzel',
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '$currentQty / $inventoryQty IN TEST TRAY',
                                style: const TextStyle(
                                  color: MythicColors.muted,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_activeTrayCount(state)} / $_devTrayLimit TEST COINS',
                      style: const TextStyle(
                        color: MythicColors.brassBright,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      DevTestTrayStore.resetFormat(_devTrayLimit);
                      Navigator.pop(dialogContext);
                    },
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('RESET TEST LOADOUT'),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('CLOSE'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted) return;
    setState(() {
      _focusedIndex = 0;
      _carouselPage = 10000;
      _ringCoinKey = null;
    });
    if (_carouselController.hasClients) {
      _carouselController.jumpToPage(_carouselPage);
    }
  }

  void _onTraySwipeStart(DragStartDetails details) {
    if (_ringCoinKey != null) return;
    _traySwipeDistanceX = 0;
  }

  void _onTraySwipeUpdate(DragUpdateDetails details) {
    if (_ringCoinKey != null) return;
    // B2.47.6: collect gesture distance only. Coins stay parked in their
    // resting positions instead of following the finger continuously.
    _traySwipeDistanceX += details.delta.dx;
  }

  void _onTraySwipeCancel() {
    _traySwipeDistanceX = 0;
  }

  void _onTraySwipeEnd(DragEndDetails details, int entryCount) {
    if (entryCount <= 1 || _ringCoinKey != null) {
      _traySwipeDistanceX = 0;
      return;
    }
    final velocity = details.primaryVelocity ?? 0;
    final distance = _traySwipeDistanceX;
    _traySwipeDistanceX = 0;

    // A deliberate swipe advances exactly one coin. Short finger movement is
    // left to tap/long-press recognizers for flip and Action Ring behavior.
    final shouldAdvance = distance.abs() >= 24 || velocity.abs() >= 220;
    if (!shouldAdvance || !_carouselController.hasClients) return;
    final direction = velocity.abs() >= 220
        ? (velocity < 0 ? 1 : -1)
        : (distance < 0 ? 1 : -1);
    _carouselController.animateToPage(
      _carouselPage + direction,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

      Widget _buildDevMatchSettingsPanel(BuildContext context) {
    final rules = DevTrayRulesStore.current;

    Widget ruleCell(String label, String value) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: MythicColors.border),
            color: MythicColors.background.withValues(alpha: .34),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: MythicColors.muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                value,
                style: const TextStyle(
                  color: MythicColors.brassBright,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        );

    return OrnateFrame(
      key: const ValueKey('dev-test-match-settings-panel'),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.tune, color: MythicColors.brassBright, size: 18),
              SizedBox(width: 8),
              Text(
                'TEST MATCH SETTINGS',
                style: TextStyle(
                  fontFamily: 'Cinzel',
                  color: MythicColors.brassBright,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final cells = <Widget>[
                ruleCell('INITIAL ENERGY', '${rules.initialEnergy}'),
                ruleCell('GAIN / ROUND', '+${rules.energyGainPerRound}'),
                ruleCell(
                  'MOVE / ATTACK PER BEING',
                  '${rules.maxMoveOrAttackPerBeing}',
                ),
                ruleCell('ACTIONS / TURN', '${rules.maxActionsPerTurn}'),
                ruleCell(
                  'SUMMONS / GAME',
                  '${rules.maxSummonedBeingsPerGame}',
                ),
                ruleCell('TRAY LIMIT', '${rules.battleTrayCoinLimit}'),
              ];

              if (constraints.maxWidth < 300) {
                return Column(
                  children: [
                    for (var i = 0; i < cells.length; i++) ...[
                      cells[i],
                      if (i != cells.length - 1) const SizedBox(height: 5),
                    ],
                  ],
                );
              }

              return GridView.count(
                crossAxisCount: 2,
                childAspectRatio: 3.25,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: cells,
              );
            },
          ),
          const SizedBox(height: 10),
          PisonetOrnateButton(
            label: 'EDIT TEST SETTINGS',
            icon: Icons.tune,
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const DevTestSettingsScreen(),
                ),
              );
              if (!mounted) return;
              _ensureDevTrayFilled();
              setState(() {
                _focusedIndex = 0;
                _carouselPage = 10000;
                _ringCoinKey = null;
              });
            },
          ),
        ],
      ),
    );
  }

@override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Scaffold(
      appBar: PisonetScreenHeader(
        title: widget.testTray ? "DEV'S TRAY" : 'BATTLE TRAY',
        baybayin: 'ᜎᜄ᜔ᜎᜄᜈ᜔',
        actions: widget.testTray ? [
          const Padding(
            padding: EdgeInsets.only(right: 6),
            child: Center(
              child: StatusBadge(
                label: 'DEV BUILD ONLY',
                color: Color(0xFF70A7FF),
                icon: Icons.science_outlined,
              ),
            ),
          ),
          IconButton(
            tooltip: 'UI Component Gallery',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UiComponentGalleryScreen())),
            icon: const Icon(Icons.dashboard_customize_outlined),
          ),
          TextButton.icon(
            onPressed: () => _openDevCoinPicker(context),
            icon: const Icon(Icons.collections_bookmark_outlined, size: 18),
            label: const Text(
              'COLLECTION',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(width: 6),
        ] : [
          IconButton(
            tooltip: 'Change Summoning Device',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SummoningDeviceScreen()),
            ),
            icon: const Icon(Icons.back_hand_outlined),
          ),
          IconButton(
            tooltip: 'Open Collection',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CollectionScreen()),
            ),
            icon: const Icon(Icons.collections_bookmark_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      bottomNavigationBar: widget.testTray ? _TrayBottomNav(
        selected: 1,
        onAccount: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountScreen())),
        onTray: () {},
        onSettings: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
      ) : null,
      body: MythicBackdrop(
        child: Container(
        decoration: widget.testTray
            ? const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    MythicColors.background,
                    MythicColors.surface,
                  ],
                ),
              )
            : null,
        child: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final p = paletteFor(state.design);
          final entries = _activeTray(state).entries.where((entry) {
            return switch (_filter) {
              _TrayFilter.all => true,
              _TrayFilter.beings => entry.key.startsWith('being:'),
              _TrayFilter.traps => entry.key.startsWith('trap:') && entry.key != 'trap:guardian_veil',
              _TrayFilter.power => entry.key.startsWith('power:') || entry.key == 'trap:guardian_veil',
            };
          }).toList();
          if (_focusedIndex >= entries.length && entries.isNotEmpty) {
            _focusedIndex = entries.length - 1;
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final landscape = constraints.maxWidth > constraints.maxHeight;
              final tablet = OrientationPolicy.isTablet;
              final shortLandscape = landscape && constraints.maxHeight < 620;
              final portraitPhone = !landscape && !tablet;
              final tabletPortrait = tablet && !landscape;
              final tabletLandscape = tablet && landscape;

              // B2.47.3 responsive carousel architecture.
              // Phone portrait keeps a true 210px center coin with one visible
              // neighbor on each side. Tablet portrait keeps 280px + two side
              // coins each side. Tablet landscape follows the real device width
              // and targets ~7+ visible positions without shrinking the center.
              final desiredViewport = widget.testTray
                  ? (portraitPhone
                      ? .30
                      : (tabletPortrait
                          ? .21
                          : (tabletLandscape ? .135 : .34)))
                  : (portraitPhone
                      ? .30
                      : (tabletPortrait
                          ? .21
                          : (tabletLandscape ? .135 : .34)));
              if ((_carouselViewportFraction - desiredViewport).abs() > .001) {
                final old = _carouselController;
                _carouselViewportFraction = desiredViewport;
                _carouselController = PageController(
                  initialPage: _carouselPage,
                  viewportFraction: desiredViewport,
                );
                WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
              }

              final compactTrayLandscape = widget.testTray && tabletLandscape;
                  final focusedCoinSize = widget.testTray
                  ? (portraitPhone
                      ? 210.0
                      : (tabletPortrait
                          ? 280.0
                          : (tabletLandscape
                              ? (constraints.maxHeight * .47).clamp(240.0, 300.0)
                              : 176.0)))
                  : (portraitPhone
                      ? 210.0
                      : (tabletPortrait
                          ? 280.0
                          : (tabletLandscape
                              ? (constraints.maxHeight * .47).clamp(240.0, 300.0)
                              : 176.0)));
              final sideCoinSize = widget.testTray
                  ? (portraitPhone
                      ? 58.0
                      : (tabletPortrait
                          ? 100.0
                          : (tabletLandscape ? 100.0 : 122.0)))
                  : (portraitPhone
                      ? 58.0
                      : (tabletPortrait
                          ? 100.0
                          : (tabletLandscape ? 100.0 : 122.0)));
final actionVertical = compactTrayLandscape || shortLandscape ? 3.0 : 15.0;
Widget testTrayCarousel() {
                if (entries.isEmpty) {
                  return Center(
                    child: Text(
                      'TRAY EMPTY',
                      style: TextStyle(color: p.muted, fontWeight: FontWeight.w800),
                    ),
                  );
                }

                final focusedEntry = entries[_focusedIndex.clamp(0, entries.length - 1)];
                final infinite = entries.length > 1;

                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragStart: _onTraySwipeStart,
                  onHorizontalDragUpdate: _onTraySwipeUpdate,
                  onHorizontalDragEnd: (details) => _onTraySwipeEnd(details, entries.length),
                  onHorizontalDragCancel: _onTraySwipeCancel,
                  child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                    // Side-coin rail. The focused slot is deliberately blank;
                    // the real focused coin is painted afterward so it is always
                    // the topmost object even when neighbors tuck behind it.
                    PageView.builder(
                      controller: _carouselController,
                      physics: const NeverScrollableScrollPhysics(),
                      clipBehavior: Clip.none,
                      padEnds: true,
                      itemCount: infinite ? null : 1,
                      onPageChanged: (page) {
                        final logical = page % entries.length;
                        setState(() {
                          _carouselPage = page;
                          _focusedIndex = logical;
                          _ringCoinKey = null;
                        });
                      },
                      itemBuilder: (context, page) {
                        final logical = page % entries.length;
                        final entry = entries[logical];
                        final currentPage = page == _carouselPage;
                        if (currentPage) return const SizedBox.shrink();
                        return Center(
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 160),
                            opacity: .74,
                            child: _TestTrayCoin(
                              coinKey: entry.key,
                              name: _name(entry.key),
                              quantity: entry.value,
                              size: sideCoinSize,
                              focused: false,
                              flipped: false,
                              onTap: () => _carouselController.animateToPage(
                                page,
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                              ),
                              onLongPress: () {},
                            ),
                          ),
                        );
                      },
                    ),
                    // The focused coin gets an explicit device-class size and is
                    // independent of PageView slot width, so side coins can never
                    // force it smaller.
                    _TestTrayCoin(
                      coinKey: focusedEntry.key,
                      name: _name(focusedEntry.key),
                      quantity: focusedEntry.value,
                      size: focusedCoinSize,
                      focused: true,
                      flipped: _flippedCoins.contains(focusedEntry.key),
                      onTap: () => _flipCoin(focusedEntry.key),
                      onLongPress: () => _openTrayRing(focusedEntry.key),
                    ),
                    if (_ringCoinKey != null && focusedEntry.key == _ringCoinKey) ...[
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _closeTrayRing,
                          child: Container(color: Colors.black.withValues(alpha: .18)),
                        ),
                      ),
                      _TrayRingAction(
                        alignment: const Alignment(-.72, -.18),
                        icon: Icons.info_outline,
                        label: 'DETAILS',
                        onTap: () => _ringDetails(context, _ringCoinKey!),
                      ),
                      _TrayRingAction(
                        alignment: const Alignment(.72, -.18),
                        icon: Icons.swap_horiz_rounded,
                        label: 'REPLACE',
                        onTap: () => _ringReplace(context, _ringCoinKey!),
                      ),
                      _TrayRingAction(
                        alignment: const Alignment(0, .82),
                        icon: Icons.remove_circle_outline,
                        label: 'REMOVE',
                        onTap: () => _ringRemove(context, _ringCoinKey!),
                      ),
                    ],
                      ],
                    ),
                );
              }

              Widget carousel() => testTrayCarousel();

              final header = Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'YOUR TRAY',
                    style: TextStyle(
                      color: p.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: shortLandscape ? 14 : 18,
                    ),
                  ),
                  Text(
                    '${_activeTrayCount(state)} / ${widget.testTray ? DevTrayRulesStore.current.battleTrayCoinLimit : state.selectedTrayCapacity}',
                    style: TextStyle(
                      color: p.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              );

              final categories = widget.testTray ? Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 6),
                child: Row(children: [
                  for (final item in const [
                    (_TrayFilter.all, 'ALL'),
                    (_TrayFilter.beings, 'BEINGS'),
                    (_TrayFilter.traps, 'TRAPS'),
                    (_TrayFilter.power, 'POWER'),
                  ]) Expanded(child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: ChoiceChip(
                      label: Center(child: Text(item.$2, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900))),
                      selected: _filter == item.$1,
                      onSelected: (_) {
                        setState(() { _filter = item.$1; _focusedIndex = 0; _carouselPage = 10000; });
                        if (_carouselController.hasClients) _carouselController.jumpToPage(_carouselPage);
                      },
                    ),
                  )),
                ]),
              ) : const SizedBox.shrink();

                            final selectedCourt = BibayCourtManifest.byId(_selectedCourtId);
              final courtSelector = widget.testTray
                  ? Container(
                      key: const ValueKey('test-tray-court-selector'),
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            compactTrayLandscape || shortLandscape ? 10 : 12,
                        vertical:
                            compactTrayLandscape || shortLandscape ? 5 : 7,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: p.border),
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white.withValues(alpha: .58),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.map_outlined, size: 18, color: p.muted),
                          const SizedBox(width: 8),
                          Text(
                            'COURT',
                            style: TextStyle(
                              color: p.muted,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                key: const ValueKey('court-registry-dropdown'),
                                value: selectedCourt.id,
                                isExpanded: true,
                                isDense: true,
                                items: BibayCourtManifest.devDulaCourts
                                    .map(
                                      (court) => DropdownMenuItem<String>(
                                        value: court.id,
                                        child: Text(
                                          '${court.location.toUpperCase()} — '
                                          '${court.name.toUpperCase()}',
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(growable: false),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _selectedCourtId = value);
                                    DevMatchConfigStore.saveCourt(value);
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink();

              final pagination = entries.length <= 1
                  ? const SizedBox.shrink()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        entries.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: index == _focusedIndex ? 8 : 6,
                          height: index == _focusedIndex ? 8 : 6,
                          margin: EdgeInsets.symmetric(
                            horizontal: shortLandscape ? 3 : 4,
                          ),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index == _focusedIndex
                                ? p.primary
                                : p.border,
                          ),
                        ),
                      ),
                    );

              final rawDulaButton = FilledButton(
                style: (compactTrayLandscape || shortLandscape)
                    ? FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(38),
                        padding: EdgeInsets.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      )
                    : null,
                onPressed: () async {                  if (widget.testTray) {
                    final requiredCoins =
                        DevTrayRulesStore.current.battleTrayCoinLimit;
                    _ensureDevTrayFilled();
                    if (_activeTrayCount(state) != requiredCoins) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'DEV TRAY REQUIRES $requiredCoins COINS. '
                            'CURRENT: ${_activeTrayCount(state)}.',
                          ),
                        ),
                      );
                      return;
                    }
                  }

                  if(widget.testTray) B1ForestTerrainPrototypeScreen.clearSavedDulaSession();
if (widget.testTray) {
  DevDulaRuntimeScope.begin(
    DevDulaRuntimeRules(
      initialEnergy: DevTrayRulesStore.current.initialEnergy,
      energyGainPerRound: DevTrayRulesStore.current.energyGainPerRound,
      maxActionsPerTurn: DevTrayRulesStore.current.maxActionsPerTurn,
      maxMoveOrAttackPerBeing:
          DevTrayRulesStore.current.maxMoveOrAttackPerBeing,
      maxSummonedBeingsPerGame:
          DevTrayRulesStore.current.maxSummonedBeingsPerGame,
    ),
  );
}

                  await Navigator.push(context,MaterialPageRoute(
                    builder:(_)=>widget.testTray
                      ?B235GameplayMigrationLabScreen(battleTray:Map<String,int>.from(_activeTray(state)),courtId:_selectedCourtId,affinityEffectType:_affinityEffectType)
                      :DulaCourtScreen(battleTray:Map<String,int>.from(_activeTray(state))),
                  ));
                  if (widget.testTray) DevDulaRuntimeScope.clear();
if(mounted)setState((){});
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: actionVertical),
                  child: Text(
                    widget.testTray ? 'BEGIN TEST DULA' : 'DULA',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              );

                            final dulaButton = rawDulaButton;

              // Tablet landscape deliberately uses the full safe-area width.
              // There is no portrait max-width wrapper on the Tray screen.
              final horizontalPadding = tabletLandscape ? 28.0 : 20.0;
              final devFormatSelector = Column(
                key: const ValueKey('dev-tray-format-selector'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'TEST TRAY FORMAT',
                    style: TextStyle(
                      fontFamily: 'Cinzel',
                      color: MythicColors.brassBright,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      for (final format in BattleTrayFormat.values)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: ChoiceChip(
                              key: ValueKey('dev-tray-format-${format.name}'),
                              label: Center(
                                child: Text(
                                  format.label,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              selected: _devTrayLimit == format.capacity,
                              onSelected: (_) =>
                                  _setDevTrayLimit(format.capacity),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              );

              final devHasBeing = _activeTray(state).entries.any(
                (entry) =>
                    entry.key.startsWith('being:') && entry.value > 0,
              );
              final devTrayReady =
                  _activeTrayCount(state) == _devTrayLimit && devHasBeing;

              final devValidation = OrnateFrame(
                key: const ValueKey('dev-test-tray-check-panel'),
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'TEST TRAY CHECK',
                      style: TextStyle(
                        fontFamily: 'Cinzel',
                        color: MythicColors.brassBright,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _BattleTrayValidationItem(
                      label:
                          '${_activeTrayCount(state)} / $_devTrayLimit TEST COINS',
                      valid: _activeTrayCount(state) == _devTrayLimit,
                    ),
                    _BattleTrayValidationItem(
                      label: 'AT LEAST 1 BEING COIN',
                      valid: devHasBeing,
                    ),
                    const _BattleTrayValidationItem(
                      label: 'TEST INVENTORY ISOLATED',
                      valid: true,
                    ),
                    _BattleTrayValidationItem(
                      label: 'COURT SELECTED',
                      valid: _selectedCourtId.isNotEmpty,
                    ),
                    const _BattleTrayValidationItem(
                      label: 'DEV SETTINGS ACTIVE',
                      valid: true,
                    ),
                  ],
                ),
              );


              if (!widget.testTray) {
                final trayReady = state.isActiveTrayComplete;
                final formatSelector = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'TRAY FORMAT',
                      style: TextStyle(
                        fontFamily: 'Cinzel',
                        color: MythicColors.brassBright,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(children: [
                      for(final format in BattleTrayFormat.values)
                        Expanded(child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: ChoiceChip(
                            key: ValueKey('battle-tray-format-${format.name}'),
                            label: Center(child: Text(format.label,style:const TextStyle(fontSize:10,fontWeight:FontWeight.w900))),
                            selected: state.battleTrayFormat==format,
                            onSelected:(_)=>state.setBattleTrayFormat(format),
                          ),
                        )),
                    ]),
                    if(_activeTrayCount(state)>state.selectedTrayCapacity)...[
                      const SizedBox(height:6),
                      Text(
                        'REMOVE ${_activeTrayCount(state)-state.selectedTrayCapacity} COIN${_activeTrayCount(state)-state.selectedTrayCapacity==1?'':'S'} TO FIT ${state.battleTrayFormat.label}.',
                        textAlign:TextAlign.center,
                        style:const TextStyle(color:MythicColors.warning,fontSize:10,fontWeight:FontWeight.w800),
                      ),
                    ],
                  ],
                );
                Widget deviceIdentity({required double artworkWidth, required double artworkHeight}) => Row(children: [
                      SummoningDeviceArtwork(
                        name: state.equippedSummoningDevice,
                        width: artworkWidth,
                        height: artworkHeight,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'SUMMONING DEVICE',
                            style: TextStyle(
                              fontFamily: 'Cinzel',
                              color: MythicColors.brassBright,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            state.equippedSummoningDevice.toUpperCase(),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: MythicColors.muted),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'COSMETIC ONLY',
                            style: TextStyle(
                              color: MythicColors.success,
                              fontSize: 9,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      )),
                    ]);
                Widget changeDeviceButton({required String label}) => PisonetOrnateButton(
                      label: label,
                      icon: Icons.swap_horiz,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SummoningDeviceScreen()),
                      ),
                    );
                final deviceSummary = OrnateFrame(
                  padding: const EdgeInsets.all(10),
                  child: LayoutBuilder(builder: (context, deviceConstraints) {
                    final compactDevice = deviceConstraints.maxWidth < 430;
                    if (compactDevice) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          deviceIdentity(artworkWidth: 70, artworkHeight: 52),
                          const SizedBox(height: 8),
                          changeDeviceButton(label: 'CHANGE DEVICE'),
                        ],
                      );
                    }
                    return Row(children: [
                      Expanded(child: deviceIdentity(artworkWidth: 92, artworkHeight: 64)),
                      const SizedBox(width: 12),
                      changeDeviceButton(label: 'CHANGE DEVICE'),
                    ]);
                  }),
                );
                final interactionHint = Semantics(
                  label: 'Coin controls. Tap the focused Coin for its reverse side. Hold it for Details, Replace, or Remove.',
                  child: const ExcludeSemantics(
                    child: Text(
                      'TAP TO FLIP  •  HOLD FOR DETAILS, REPLACE OR REMOVE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: MythicColors.muted,
                        fontSize: 10,
                        letterSpacing: .7,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
                final validation = OrnateFrame(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'TRAY CHECK',
                        style: TextStyle(
                          fontFamily: 'Cinzel',
                          color: MythicColors.brassBright,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _BattleTrayValidationItem(
                        label: '${_activeTrayCount(state)} / ${state.selectedTrayCapacity} COINS · ${state.battleTrayFormat.label}',
                        valid: _activeTrayCount(state) == state.selectedTrayCapacity,
                      ),
                      _BattleTrayValidationItem(
                        label: 'AT LEAST 1 BEING COIN',
                        valid: state.hasBeingCoin,
                      ),
                      _BattleTrayValidationItem(
                        label: 'SUMMONING DEVICE EQUIPPED',
                        valid: state.equippedSummoningDevice.isNotEmpty,
                      ),
                      _BattleTrayValidationItem(
                        label: 'COLLECTION OWNERSHIP VERIFIED',
                        valid: state.collectionOwnershipVerified,
                      ),
                      _BattleTrayValidationItem(
                        label: 'RANKED ELIGIBLE',
                        valid: trayReady && state.battleTrayFormat==BattleTrayFormat.full12,
                      ),
                    ],
                  ),
                );
                final collectionButton = PisonetOrnateButton(
                  label: 'OPEN COLLECTION',
                  icon: Icons.collections_bookmark_outlined,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CollectionScreen()),
                  ),
                );
                final saveButton = PisonetOrnateButton(
                  label: 'SAVE ACTIVE BATTLE TRAY',
                  icon: Icons.check_circle_outline,
                  primary: true,
                  onPressed: trayReady
                      ? () async {
                          final saved=await state.saveActiveBattleTray();
                          if(!context.mounted)return;
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content:Text(saved?'ACTIVE BATTLE TRAY SAVED':'BATTLE TRAY COULD NOT BE SAVED'),
                          ));
                        }
                      : null,
                );
                final localDulaBackButton=PisonetOrnateButton(
                  label:'BACK TO LOCAL DULA',
                  icon:Icons.arrow_back,
                  onPressed:()=>Navigator.of(context).pop(),
                );

                final carouselPanel = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header,
                    const SizedBox(height: 4),
                    formatSelector,
                    const SizedBox(height: 4),
                    Expanded(child: carousel()),
                    if (entries.length > 1) pagination,
                    const SizedBox(height: 8),
                    interactionHint,
                  ],
                );

                if (tabletLandscape) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(28, 8, 28, 20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 7, child: carouselPanel),
                        const SizedBox(width: 18),
                        SizedBox(
                          width: 360,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              deviceSummary,
                              const SizedBox(height: 10),
                              collectionButton,
                              const SizedBox(height: 10),
                              Expanded(child: SingleChildScrollView(child: validation)),
                              const SizedBox(height: 10),
                              saveButton,
                              if(widget.returnToLocalDula)...[const SizedBox(height:8),localDulaBackButton],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(horizontalPadding, 6, horizontalPadding, 18),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        header,
                        const SizedBox(height: 8),
                        formatSelector,
                        const SizedBox(height: 8),
                        deviceSummary,
                        const SizedBox(height: 6),
                        SizedBox(
                          height: portraitPhone ? 250 : 360,
                          child: carousel(),
                        ),
                        if (entries.length > 1) pagination,
                        const SizedBox(height: 6),
                        interactionHint,
                        const SizedBox(height: 8),
                        validation,
                        const SizedBox(height: 8),
                        if (portraitPhone) ...[
                          collectionButton,
                          const SizedBox(height: 8),
                          saveButton,
                        ] else
                          Row(children: [
                            Expanded(child: collectionButton),
                            const SizedBox(width: 8),
                            Expanded(child: saveButton),
                          ]),
                        if(widget.returnToLocalDula)...[const SizedBox(height:8),localDulaBackButton],
                      ],
                    ),
                );
              }

              return Builder(
                builder: (context) {
                  final wideDevLandscape =
                      landscape && constraints.maxWidth >= 900;

                  final carouselPanel = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      header,
                      const SizedBox(height: 6),
                      devFormatSelector,
                      const SizedBox(height: 6),
                      courtSelector,
                      const SizedBox(height: 6),
                      categories,
                      const SizedBox(height: 4),
                      Expanded(child: carousel()),
                      if (entries.length > 1) pagination,
                    ],
                  );

                  final rightPanel = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildDevMatchSettingsPanel(context),
                      const SizedBox(height: 10),
                      Expanded(
                        child: SingleChildScrollView(
                          child: devValidation,
                        ),
                      ),
                      if (B1ForestTerrainPrototypeScreen
                          .hasSavedDulaSession) ...[
                        const SizedBox(height: 10),
                        PisonetOrnateButton(
                          label: 'CONTINUE TEST DULA',
                          icon: Icons.play_arrow,
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    B235GameplayMigrationLabScreen(
                                  battleTray: Map<String, int>.from(
                                    _activeTray(state),
                                  ),
                                  resumeSavedSession: true,
                                  courtId: _selectedCourtId,
                                  affinityEffectType: _affinityEffectType,
                                ),
                              ),
                            );
                            if (mounted) setState(() {});
                          },
                        ),
                      ],
                      const SizedBox(height: 10),
                      IgnorePointer(
                        ignoring: !devTrayReady,
                        child: Opacity(
                          opacity: devTrayReady ? 1 : .48,
                          child: dulaButton,
                        ),
                      ),
                    ],
                  );

                  if (wideDevLandscape) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(28, 8, 28, 20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(flex: 7, child: carouselPanel),
                          const SizedBox(width: 18),
                          SizedBox(width: 360, child: rightPanel),
                        ],
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      8,
                      horizontalPadding,
                      18,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        header,
                        const SizedBox(height: 8),
                        devFormatSelector,
                        const SizedBox(height: 8),
                        courtSelector,
                        const SizedBox(height: 6),
                        categories,
                        const SizedBox(height: 8),
                        SizedBox(
                          height: portraitPhone ? 250 : 360,
                          child: carousel(),
                        ),
                        if (entries.length > 1) ...[
                          const SizedBox(height: 2),
                          pagination,
                        ],
                        const SizedBox(height: 10),
                        _buildDevMatchSettingsPanel(context),
                        const SizedBox(height: 10),
                        devValidation,
                        if (B1ForestTerrainPrototypeScreen
                            .hasSavedDulaSession) ...[
                          const SizedBox(height: 10),
                          PisonetOrnateButton(
                            label: 'CONTINUE TEST DULA',
                            icon: Icons.play_arrow,
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      B235GameplayMigrationLabScreen(
                                    battleTray: Map<String, int>.from(
                                      _activeTray(state),
                                    ),
                                    resumeSavedSession: true,
                                    courtId: _selectedCourtId,
                                    affinityEffectType:
                                        _affinityEffectType,
                                  ),
                                ),
                              );
                              if (mounted) setState(() {});
                            },
                          ),
                        ],
                        const SizedBox(height: 10),
                        IgnorePointer(
                          ignoring: !devTrayReady,
                          child: Opacity(
                            opacity: devTrayReady ? 1 : .48,
                            child: dulaButton,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
        ),
      ),
    );
  }
}

class _BattleTrayValidationItem extends StatelessWidget {
  const _BattleTrayValidationItem({required this.label, required this.valid});

  final String label;
  final bool valid;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$label, ${valid ? 'valid' : 'needs attention'}',
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              Icon(
                valid ? Icons.check_circle_outline : Icons.error_outline,
                color: valid ? MythicColors.success : MythicColors.warning,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ),
            ]),
          ),
        ),
      );
}


class _TrayRingAction extends StatelessWidget {
  const _TrayRingAction({required this.alignment, required this.icon, required this.label, required this.onTap});
  final Alignment alignment;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = paletteFor(AppStateScope.of(context).design);
    final destructive = label == 'REMOVE';
    final accent = destructive ? const Color(0xFFC46657) : MythicColors.brassBright;
    return Align(
      alignment: alignment,
      child: Material(
        color: const Color(0xFF09171D),
        elevation: 10,
        shadowColor: const Color(0xCC000000),
        shape: CircleBorder(side: BorderSide(color: accent, width: 1.5)),
        child: InkWell(
          customBorder: const CircleBorder(),
          splashColor: accent.withValues(alpha: .18),
          highlightColor: accent.withValues(alpha: .10),
          onTap: onTap,
          child: SizedBox(
            width: 68,
            height: 68,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: accent, size: 23),
                const SizedBox(height: 2),
                Text(label, style: TextStyle(color: destructive ? accent : p.ink, fontSize: 8, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TestTrayCoin extends StatelessWidget {
  const _TestTrayCoin({
    required this.coinKey,
    required this.name,
    required this.quantity,
    required this.size,
    required this.focused,
    required this.flipped,
    required this.onTap,
    required this.onLongPress,
  });

  final String coinKey;
  final String name;
  final int quantity;
  final double size;
  final bool focused;
  final bool flipped;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final p = paletteFor(AppStateScope.of(context).design);
    final rim = focused ? const Color(0xFFD5AC48) : const Color(0xFF9A8661);
    // B2.49.1: preserve the original circular artwork as an undistorted face.
    // Depth is intentionally subtle at rest and becomes readable during the flip.
    final depth = focused
        ? (size * .032).clamp(6.0, 10.0)
        : (size * .022).clamp(2.5, 5.0);
    const baseYaw = 0.0;
    const basePitch = 0.0;

    // B2.49.2: the artwork is clipped to the INNER coin face, not merely
    // the outside token diameter. The metallic rim lives outside this clip,
    // so artwork pixels can never bleed into or beyond the rim.
    Widget face({required bool back}) {
      final faceInset = focused
          ? (size * .020).clamp(3.5, 5.5)
          : (size * .016).clamp(1.8, 3.2);

      Widget artworkFace = Stack(
        fit: StackFit.expand,
        children: [
          ColorFiltered(
            colorFilter: back
                ? const ColorFilter.matrix(<double>[
                    .2126,.7152,.0722,0,0,
                    .2126,.7152,.0722,0,0,
                    .2126,.7152,.0722,0,0,
                    0,0,0,1,0,
                  ])
                : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
            child: Image.asset(
              coinAssetPath(coinKey),
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
              errorBuilder: (context, error, stackTrace) =>
                  const ColoredBox(color: Color(0xFFAA936D)),
            ),
          ),
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-.42, -.48),
                  radius: .95,
                  colors: [
                    Colors.white.withValues(alpha: focused ? .045 : .025),
                    Colors.transparent,
                    Colors.black.withValues(alpha: focused ? .055 : .035),
                  ],
                  stops: const [0, .62, 1],
                ),
              ),
            ),
          ),
          if (back)
            Center(
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: size * .07,
                  vertical: size * .035,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: .70),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'PISONET',
                  maxLines: 1,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: (size * .085).clamp(8.0, 18.0),
                  ),
                ),
              ),
            ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                size * .06,
                size * .18,
                size * .06,
                size * .055,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    const Color(0xFF191711).withValues(alpha: .94),
                  ],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      name.toUpperCase(),
                      maxLines: 1,
                      style: TextStyle(
                        color: const Color(0xFFF4EAD7),
                        fontSize: size * .112,
                        height: 1,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '×$quantity',
                    style: TextStyle(
                      color: focused ? p.primary : const Color(0xFFE0CDAA),
                      fontSize: size * .112,
                      height: .9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );

      return SizedBox(
        width: size,
        height: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Thin metal rim behind the artwork face.
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: rim,
                border: Border.all(
                  color: focused
                      ? const Color(0xFFF0D078)
                      : const Color(0xFFBBA06A),
                  width: focused ? 1.2 : .8,
                ),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.all(faceInset),
                child: ClipOval(
                  clipBehavior: Clip.antiAlias,
                  child: artworkFace,
                ),
              ),
            ),
            // Inner bevel sits ABOVE the clipped face and masks the seam.
            Positioned.fill(
              child: IgnorePointer(
                child: Padding(
                  padding: EdgeInsets.all(faceInset - .6),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFFFE6A0)
                            .withValues(alpha: focused ? .36 : .22),
                        width: focused ? 1.15 : .75,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    Widget edgeDisc(double t) {
      final shade = Color.lerp(
        const Color(0xFF4A3111),
        const Color(0xFFE6BD54),
        .28 + .55 * (1 - t),
      )!;
      return Transform.translate(
        offset: Offset(depth * .55 * t, depth * .08 * t),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: shade,
            border: Border.all(
              color: Color.lerp(const Color(0xFF5B3E13), const Color(0xFFF2D27B), 1 - t)!,
              width: focused ? 1.2 : .7,
            ),
          ),
        ),
      );
    }

    Widget physicalCoin({required bool back, required double edgeAmount}) {
      final layers = focused ? 5 : 3;
      final children = <Widget>[
        if (focused)
          Positioned(
            left: size * .08,
            right: size * .08,
            bottom: -depth * .55,
            height: depth * .75,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x66000000),
                    blurRadius: 8,
                    spreadRadius: 0,
                  ),
                ],
              ),
            ),
          ),
      ];
      for (var i = layers; i >= 1; i--) {
        children.add(edgeDisc(i / layers));
      }
      children.add(face(back: back));
      return SizedBox(
        width: size + depth + 4,
        height: size + depth + 4,
        child: Stack(clipBehavior: Clip.none, children: children),
      );
    }

    return GestureDetector(
      key: ValueKey('test-tray-coin-$coinKey'),
      onTap: onTap,
      onLongPress: onLongPress,
      child: SizedBox(
        width: size + depth + 6,
        height: size + depth + 6,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: flipped ? 1 : 0),
          duration: AccessibilityMotion.duration(
            context,
            battleTrayCoinFlipDuration,
          ),
          curve: const BattleTrayCoinFlipCurve(),
          builder: (context, value, _) {
            const pi = 3.141592653589793;
            final flipAngle = value * pi;
            final showBack = value >= .5;
            final correctedFlip = showBack ? flipAngle + pi : flipAngle;
            final edgeAmount = (1 - (value - .5).abs() * 2).clamp(0.0, 1.0);

            // Mid-flip: show a deliberately thick, ribbed metal edge instead of
            // allowing the token to collapse into a paper-thin line.
            if ((value - .5).abs() < .055) {
              return Center(
                child: Container(
                  width: depth,
                  height: size * .96,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(depth / 2),
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xFF3D280D),
                        Color(0xFF8C5F1C),
                        Color(0xFFF0CC6D),
                        Color(0xFFA16D22),
                        Color(0xFFFFE49A),
                        Color(0xFF5A3A10),
                      ],
                    ),
                    boxShadow: focused
                        ? const [
                            BoxShadow(
                              color: Color(0x77000000),
                              blurRadius: 8,
                              offset: Offset(3, 4),
                            ),
                          ]
                        : null,
                  ),
                  foregroundDecoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(depth / 2),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: List.generate(
                        11,
                        (i) => i.isEven
                            ? Colors.black.withValues(alpha: .13)
                            : Colors.transparent,
                      ),
                    ),
                  ),
                ),
              );
            }

            final coin = physicalCoin(back: showBack, edgeAmount: edgeAmount);
            final transform = Matrix4.identity()
              ..setEntry(3, 2, .0019)
              ..rotateX(basePitch)
              ..rotateY(baseYaw + correctedFlip);

            return Center(
              child: Transform(
                alignment: Alignment.center,
                transform: transform,
                child: coin,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TrayBottomNav extends StatelessWidget {
  const _TrayBottomNav({required this.selected, required this.onAccount, required this.onTray, required this.onSettings});
  final int selected; final VoidCallback onAccount,onTray,onSettings;
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final landscape = size.width > size.height;
    final compact=landscape;
    final textScale=(MediaQuery.textScalerOf(context).scale(9)/9).clamp(1.0,1.5).toDouble();
    final navHeight=(compact?54.0:70.0)+(textScale-1)*36;
    return SafeArea(
      top: false,
      child: Container(
        height:navHeight,
        decoration: const BoxDecoration(
          color: MythicColors.surface,
          border: Border(top: BorderSide(color: MythicColors.border)),
        ),
        child: Row(children: [
          _item(context,0,Icons.person_outline,'ACCOUNT',onAccount,compact:compact),
          _item(context,1,Icons.back_hand_outlined,'TRAY',onTray,gauntlet:true,compact:compact),
          _item(context,2,Icons.settings_outlined,'SETTINGS',onSettings,compact:compact),
        ]),
      ),
    );
  }
  Widget _item(BuildContext context,int i,IconData icon,String label,VoidCallback tap,{bool gauntlet=false,bool compact=false}) {
    final active=i==selected; final p=paletteFor(AppStateScope.of(context).design);
    return Expanded(child: InkWell(onTap:tap, child: Container(
      margin: EdgeInsets.symmetric(horizontal:6,vertical:compact?2:5),
      decoration: active?BoxDecoration(color:p.primary.withValues(alpha:.10),borderRadius:BorderRadius.circular(14),border:Border.all(color:p.primary.withValues(alpha:.55))):null,
      child: Column(mainAxisAlignment:MainAxisAlignment.center,children:[
        Icon(icon,size:compact?(gauntlet?22:20):(gauntlet?27:24),color:active?p.primary:p.muted),
        SizedBox(height:compact?0:2), Text(label,style:TextStyle(fontSize:compact?8:9,fontWeight:FontWeight.w900,color:active?p.primary:p.muted)),
      ]),
    )));
  }
}
