import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../app/orientation_policy.dart';

import '../../../../app/app_state.dart';

import '../../../../core/models/trap_coin.dart';

import '../../../../core/models/battle_being_instance.dart';
import '../../../../core/models/battle_state.dart';
import '../../../../core/models/being.dart';
import '../../../../core/models/being_attack.dart';
import '../../../../data/prototype_combat_profiles.dart';
import '../../../../core/models/dula_zone.dart';
import '../domain/dula_engine.dart';
import '../domain/dula_match_controller.dart';
import 'siquijor_battle_audio.dart';
import '../../../coins/presentation/coin_art.dart';

class DulaCourtScreen extends StatefulWidget {
  const DulaCourtScreen({super.key, this.battleTray = const <String, int>{}});
  final Map<String, int> battleTray;

  @override
  State<DulaCourtScreen> createState() => _DulaCourtScreenState();
}

class _DulaCourtScreenState extends State<DulaCourtScreen> {
  bool _orientationPolicyApplied = false;
  final String _localPlayerId = 'player_a';
  static const Color gold = Color(0xFFD3A84C);
  static const Color muted = Color(0xFF9EADA2);

  final DulaEngine _engine = DulaEngine();
  final SiquijorBattleAudio _battleAudio = SiquijorBattleAudio();
  late final DulaMatchController _match;
  late final BattleState battle;
  Timer? _turnTimer;
  Timer? _pauseTimer;
  int _turnSeconds = 180;
  bool _reactionOpen = false;
  bool _paused = false;
  int _pauseSeconds = 60;
  final Set<String> _pauseUsedBy = <String>{};
  int _courtView = 1;
  int _battleCoinFocus = 0;
  bool _allanGauntletOpen = true;
  int? _pendingTrapZone;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_orientationPolicyApplied) return;
    _orientationPolicyApplied = true;
    OrientationPolicy.applyCourtPolicy();
  }

  @override
  void initState() {
    super.initState();
    _battleAudio.start();
    battle = _engine.createPrototypeBattle(
      playerAName: 'Maya',
      playerBName: 'Diego',
    );
    final beingTray = <String, int>{};
    final trapTray = <String, int>{};
    for (final entry in widget.battleTray.entries) {
      final parts = entry.key.split(':');
      if (parts.length != 2) continue;
      if (parts[0] == 'being') beingTray[parts[1]] = entry.value;
      if (parts[0] == 'trap') trapTray[parts[1]] = entry.value;
    }
    _match = DulaMatchController(
      engine: _engine,
      ruleset: DulaRuleset.allanDeployment,
      beingTrayQuantities: beingTray,
      trapTrayQuantities: trapTray,
    );
    _startTurnTimer();
  }

  void _startTurnTimer({bool reset = true}) {
    _turnTimer?.cancel();
    if (reset) {
      _turnSeconds = 180;
    }

    _turnTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _reactionOpen || _paused || _match.matchOver) {
        return;
      }

      setState(() => _turnSeconds -= 1);
      if (_turnSeconds > 0) return;

      timer.cancel();
      final timedOutPlayer = _match.currentPlayerId;
      _match.passAction();

      _showTurnMessage(
        '${timedOutPlayer == 'player_a' ? 'MAYA' : 'DIEGO'} TURN ENDED · '
        'TIME OUT · ${_match.currentPlayerName.toUpperCase()} TURN',
      );
      _focusPriorityViewFor(_match.currentPlayerId);
      _startTurnTimer(reset: true);
    });
  }

  void _syncTurnTimer(String beforePlayer, int beforeRound) {
    if (_match.currentPlayerId != beforePlayer) {
      _showTurnMessage(
        '${beforePlayer == 'player_a' ? 'MAYA' : 'DIEGO'} TURN ENDED · '
        '${_match.currentPlayerName.toUpperCase()} TURN',
      );
      _focusPriorityViewFor(_match.currentPlayerId);
      _startTurnTimer(reset: true);
      return;
    }

    if (_match.round != beforeRound) {
      _showTurnMessage('ROUND ${_match.round} BEGINS');
    }
  }

  void _focusPriorityViewFor(String playerId) {
    if (!mounted) return;
    setState(() {
      _courtView = playerId == 'player_a' ? 0 : 2;
    });
  }

  void _focusHomeForSummon(String playerId) {
    if (!mounted) return;
    setState(() {
      _courtView = playerId == 'player_a' ? 0 : 2;
    });
  }

  void _pauseMatch() {
    final playerId = _match.currentPlayerId;
    if (_reactionOpen ||
        _paused ||
        _match.matchOver ||
        _pauseUsedBy.contains(playerId)) {
      return;
    }

    _pauseUsedBy.add(playerId);
    _paused = true;
    _pauseSeconds = 60;
    _pauseTimer?.cancel();
    _pauseTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || !_paused) {
        timer.cancel();
        return;
      }
      setState(() => _pauseSeconds -= 1);
      if (_pauseSeconds <= 0) {
        timer.cancel();
        _resumeMatch();
      }
    });
    if (mounted) {
      setState(() {});
    }
  }

  void _resumeMatch() {
    _pauseTimer?.cancel();
    if (!mounted) {
      _paused = false;
      return;
    }
    setState(() {
      _paused = false;
      _pauseSeconds = 60;
    });
  }

  void _showTurnMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        duration: const Duration(milliseconds: 1300),
        content: Text(message),
      ));
  }

  void _run(M3ActionResult Function() action) {
    if (_paused) return;
    final beforePlayer = _match.currentPlayerId;
    final beforeRound = _match.round;
    final result = action();
    if (!mounted) return;
    setState(() {});
    _syncTurnTimer(beforePlayer, beforeRound);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 950),
          content: Text(result.message),
        ),
      );
  }


  Future<void> _runMove(M3ActionResult Function() action) async {
    if (_paused) return;
    final beforePlayer = _match.currentPlayerId;
    final beforeRound = _match.round;
    final result = action();
    if (!mounted) return;

    setState(() {});

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 950),
          content: Text(result.message),
        ),
      );

    if (_match.hasPendingManualDeployedTrap) {
      await _showPendingDeployedTrapWindow();
    }
    _syncTurnTimer(beforePlayer, beforeRound);
  }

  Future<void> _showPendingDeployedTrapWindow() async {
    final deployed = _match.pendingDeployedTrap;
    final enteringBeing = _match.pendingTrapTriggerBeing;
    if (deployed == null ||
        enteringBeing == null ||
        deployed.trap.triggerMode != TrapTriggerMode.manualConfirm) {
      return;
    }

    final ownerName =
        deployed.ownerId == 'player_a' ? 'MAYA' : 'DIEGO';

    _reactionOpen = true;
    Timer? reactionTimer;
    reactionTimer = Timer(const Duration(seconds: 10), () {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop('__decline__');
      }
    });

    final choice = await showModalBottomSheet<String>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: const Color(0xFF09100B),
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'DEPLOYED TRAP TRIGGERED',
                style: TextStyle(
                  color: gold,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$ownerName · ${deployed.trap.name.toUpperCase()}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${enteringBeing.being.name} entered Zone ${deployed.zoneIndex + 1}. Activate the Trap?',
                style: const TextStyle(
                  color: muted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '10 SEC · TIMEOUT = DECLINE',
                style: TextStyle(color: gold, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF183122),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                onPressed: () => Navigator.pop(context, '__activate__'),
                child: const Text(
                  'ACTIVATE',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(height: 7),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, '__decline__'),
                child: const Text('DECLINE · KEEP TRAP ARMED'),
              ),
            ],
          ),
        ),
      ),
    );

    reactionTimer.cancel();
    _reactionOpen = false;
    if (!mounted) return;

    final resolved = choice == '__activate__'
        ? _match.acceptPendingDeployedTrap()
        : _match.declinePendingDeployedTrap();

    setState(() {});

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 1100),
          content: Text(resolved.message),
        ),
      );
  }


  Future<void> _chooseMove({required bool forward}) async {
    final being = _match.selectedBeing;
    if (being == null) return;

    final profile = combatProfileFor(being.being.id);
    if (profile.move == 1) {
      await _runMove(() => forward ? _match.moveForward(1) : _match.moveBack(1));
      return;
    }

    final choices = <int>[
      if (_match.canMoveDistance(forward: forward, distance: 1)) 1,
      if (_match.canMoveDistance(forward: forward, distance: 2)) 2,
    ];

    if (choices.isEmpty) {
      await _runMove(() => forward ? _match.moveForward(1) : _match.moveBack(1));
      return;
    }

    final distance = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: const Color(0xFF0B100C),
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${being.being.name.toUpperCase()} · MOVE +${profile.move}',
                style: const TextStyle(
                  color: gold,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                forward
                    ? 'Choose how far to move toward the opponent.'
                    : 'Choose how far to move toward your Home.',
                style: const TextStyle(color: muted, fontSize: 12),
              ),
              const SizedBox(height: 12),
              for (final value in choices) ...[
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF182019),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => Navigator.pop(context, value),
                  child: Text(
                    value == 1
                        ? '+1 ZONE'
                        : '+2 ZONES',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 7),
              ],
            ],
          ),
        ),
      ),
    );

    if (distance != null && mounted) {
      await _runMove(
        () => forward
            ? _match.moveForward(distance)
            : _match.moveBack(distance),
      );
    }
  }

  Future<void> _chooseAttack() async {
    final being = _match.selectedBeing;
    if (being == null) return;

    final profile = combatProfileFor(being.being.id);
    final attack = await showModalBottomSheet<BeingAttack>(
      context: context,
      backgroundColor: const Color(0xFF0B100C),
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${being.being.name.toUpperCase()} · CHOOSE ATTACK',
                style: const TextStyle(
                  color: gold,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Choose an attack, then tap a highlighted Being, legal zone, or opposing Player.',
                style: TextStyle(color: muted, fontSize: 12),
              ),
              const SizedBox(height: 10),
              for (final option in profile.attacks) ...[
                ListTile(
                  title: Text(
                    option.name.toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    'Damage ${option.damage} · Range ${option.range.name}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pop(context, option),
                ),
                const SizedBox(height: 7),
              ],
            ],
          ),
        ),
      ),
    );

    if (attack != null && mounted) {
      setState(() => _match.selectAttack(attack));
      if (attack.id == 'duwende_tabi_tabi_po') {
        _run(_match.activateTabiTabiPo);
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            duration: const Duration(milliseconds: 1000),
            content: Text(
              '${attack.name} selected. Tap a highlighted legal target.',
            ),
          ),
        );
    }
  }


  Future<void> _runPlayerAttack() async {
    if (_paused) return;
    final beforePlayer = _match.currentPlayerId;
    final beforeRound = _match.round;
    final result = _match.attackSelectedPlayer();
    if (!mounted) return;

    setState(() {});

    if (!_match.hasPendingReactiveInterception) {
      _syncTurnTimer(beforePlayer, beforeRound);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            duration: const Duration(milliseconds: 950),
            content: Text(result.message),
          ),
        );
      return;
    }

    final defender = _match.pendingDirectAttackTargetPlayerId!;
    final traps = _match.eligibleReactiveTrapsFor(defender);
    _reactionOpen = true;
    Timer? reactionTimer;
    reactionTimer = Timer(const Duration(seconds: 10), () {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop('__decline__');
      }
    });

    final choice = await showModalBottomSheet<String>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: const Color(0xFF09100B),
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'DIRECT ATTACK · TRAP WINDOW',
                style: TextStyle(
                  color: gold,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Defender ALN ${_match.allanEnergyFor(defender)}',
                style: const TextStyle(
                  color: muted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),
              for (final trap in traps) ...[
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF182019),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  onPressed: () => Navigator.pop(context, trap.id),
                  child: Text(
                    '${trap.name.toUpperCase()} · ${_reactiveCostText(trap)}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 7),
              ],
              OutlinedButton(
                onPressed: () => Navigator.pop(context, '__decline__'),
                child: const Text('DECLINE · TAKE ATTACK'),
              ),
            ],
          ),
        ),
      ),
    );

    reactionTimer.cancel();
    _reactionOpen = false;
    if (!mounted) return;

    final resolved = choice == null || choice == '__decline__'
        ? _match.declineReactiveTrapWindow()
        : _match.activateReactiveTrap(choice);

    setState(() {});
    _syncTurnTimer(beforePlayer, beforeRound);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 1100),
          content: Text(resolved.message),
        ),
      );
  }

  String _reactiveCostText(TrapCoinDefinition trap) {
    final cost = trap.reactiveCost;
    switch (cost.type) {
      case TrapCostType.none:
        return 'NO COST';
      case TrapCostType.allanEnergy:
        return '${cost.amount} ALN';
      case TrapCostType.beingSacrifice:
        return 'BEING SACRIFICE';
      case TrapCostType.heartSacrifice:
        return '${cost.amount} HEART';
    }
  }

  @override
  void dispose() {
    _turnTimer?.cancel();
    _pauseTimer?.cancel();
    _battleAudio.stop();
    _battleAudio.dispose();
    OrientationPolicy.applyMenuPolicy();
    super.dispose();
  }


  DeployedTrapInstance? _visibleTrapAt(int zoneIndex) {
    for (final trap in _match.deployedTrapsFor(_localPlayerId)) {
      if (trap.zoneIndex == zoneIndex) {
        return trap;
      }
    }
    return null;
  }

  void _tapBeing(BattleBeingInstance being) {
    final isEnemy = being.ownerId != _match.currentPlayerId;
    setState(() => _match.selectBattleBeing(being));

    if (!isEnemy || _match.selectedAttack == null) {
      return;
    }

    if (_match.selectedAttackIsAoe) {
      _run(_match.resolveSelectedAoe);
    } else {
      _run(_match.attackSelectedTarget);
    }
  }

  void _tapZone(int zoneIndex) {
    if (_match.selectedTrap != null) {
      if (!_match.isLegalTrapDeploymentZone(zoneIndex)) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              duration: Duration(milliseconds: 900),
              content: Text('TRAP CANNOT BE DEPLOYED TO THIS ZONE'),
            ),
          );
        return;
      }

      if (_pendingTrapZone != zoneIndex) {
        setState(() => _pendingTrapZone = zoneIndex);
        return;
      }

      final result = _match.deploySelectedTrap(zoneIndex);
      setState(() => _pendingTrapZone = null);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(result.message)));
      return;
    }

    if (_match.selectedAttackIsAoe) {
      setState(() => _match.selectTargetZone(zoneIndex));
      _run(_match.resolveSelectedAoe);
    }
  }

  void _tapPlayerTarget(String playerId) {
    final name = playerId == 'player_a' ? 'MAYA' : 'DIEGO';
    final hearts = _match.lifeFor(playerId);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$name · $hearts HEARTS')),
      );
  }

  Future<void> _showBeingActions(BattleBeingInstance being) async {
    if (_match.matchOver || being.ownerId != _match.currentPlayerId) {
      return;
    }

    setState(() => _match.selectBattleBeing(being));

    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              title: Text(being.being.name.toUpperCase()),
              subtitle: Text('${being.hp}/${being.maxHp} HP'),
            ),
            ListTile(
              title: const Text('MOVE FORWARD'),
              onTap: () => Navigator.pop(sheetContext, 'forward'),
            ),
            ListTile(
              title: const Text('MOVE BACK'),
              onTap: () => Navigator.pop(sheetContext, 'back'),
            ),
            ListTile(
              leading: const Icon(Icons.flash_on),
              title: const Text('ATTACK BEING'),
              onTap: () => Navigator.pop(sheetContext, 'attack_being'),
            ),
            ListTile(
              leading: const Icon(Icons.favorite_border),
              title: const Text('ATTACK PLAYER'),
              onTap: () => Navigator.pop(sheetContext, 'attack_player'),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('VIEW DETAILS'),
              onTap: () => Navigator.pop(sheetContext, 'details'),
            ),
          ],
        ),
      ),
    );

    if (!mounted) {
      return;
    }
    if (choice == 'forward') {
      await _chooseMove(forward: true);
    } else if (choice == 'back') {
      await _chooseMove(forward: false);
    } else if (choice == 'attack_being') {
      await _chooseAttack();
    } else if (choice == 'attack_player') {
      await _chooseDirectPlayerAttack(being);
    } else if (choice == 'details') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${being.being.name} · ${being.hp}/${being.maxHp} HP',
          ),
        ),
      );
    }
  }

  Future<void> _chooseDirectPlayerAttack(
    BattleBeingInstance attacker,
  ) async {
    if (_paused || _match.matchOver) return;

    setState(() => _match.selectBattleBeing(attacker));

    final opponent = _match.opponentPlayerId;
    final profile = combatProfileFor(attacker.being.id);
    final eligible = profile.attacks.where((attack) {
      if (attack.area != AreaPattern.single) return false;
      if (_match.hasHomeGuard(opponent)) return false;
      return _engine.canDirectlyReachPlayer(
        attacker: attacker,
        targetPlayerId: opponent,
        attack: attack,
      );
    }).toList(growable: false);

    if (eligible.isEmpty) {
      if (!mounted) return;
      final reason = _match.hasHomeGuard(opponent)
          ? 'ATTACK PLAYER is blocked by Home Guard.'
          : 'No attack can currently reach the opposing Player.';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(reason)));
      return;
    }

    final attack = await showModalBottomSheet<BeingAttack>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              title: Text(
                '${attacker.being.name.toUpperCase()} · ATTACK PLAYER',
              ),
              subtitle: Text(
                'Choose an attack for '
                '${opponent == 'player_a' ? 'MAYA' : 'DIEGO'}.',
              ),
            ),
            for (final option in eligible)
              ListTile(
                title: Text(
                  option.name.toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  'Damage ${option.damage} · Range ${option.range.name}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pop(sheetContext, option),
              ),
          ],
        ),
      ),
    );

    if (!mounted || attack == null) return;

    setState(() {
      _match.selectBattleBeing(attacker);
      _match.selectAttack(attack);
      _match.selectTargetPlayer(opponent);
    });
    await _runPlayerAttack();
  }

  Future<void> _showBeingCoinActions(Being being) async {
    setState(() => _match.selectCoin(being));
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(title: Text(being.name.toUpperCase())),
            ListTile(
              leading: const Icon(Icons.add_circle_outline),
              title: const Text('SUMMON'),
              onTap: () => Navigator.pop(sheetContext, 'summon'),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('VIEW DETAILS'),
              onTap: () => Navigator.pop(sheetContext, 'details'),
            ),
          ],
        ),
      ),
    );

    if (!mounted) {
      return;
    }
    if (choice == 'summon') {
      _focusHomeForSummon(_match.currentPlayerId);
      _run(_match.summonSelectedCoin);
    } else if (choice == 'details') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${being.name} · ${being.chargeCost} ALN')),
      );
    }
  }

  Future<void> _showTrapCoinActions(TrapCoinDefinition trap) async {
    setState(() => _match.selectTrap(trap.id));
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(title: Text(trap.name.toUpperCase())),
            ListTile(
              leading: const Icon(Icons.place_outlined),
              title: const Text('DEPLOY'),
              subtitle: const Text('Then tap a legal Court zone.'),
              onTap: () => Navigator.pop(sheetContext, 'deploy'),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('VIEW DETAILS'),
              onTap: () => Navigator.pop(sheetContext, 'details'),
            ),
          ],
        ),
      ),
    );

    if (!mounted) {
      return;
    }
    if (choice == 'details') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(trap.description)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final palette = _courtPaletteFor(appState.courtDesign);

    return Scaffold(
      backgroundColor: palette.background,
      body: Stack(
        children: [
          SafeArea(
            child: LayoutBuilder(
          builder: (context, constraints) {
            final visibleZones =
                battle.location.zones.asMap().entries.toList(growable: false);

            return Column(
              children: [
                _CourtTopHud(
                  palette: palette,
                  courtName: battle.location.name,
                  round: _match.round,
                  currentPlayer: _match.currentPlayerName,
                  actions: _match.currentActionsRemaining,
                  allan: _match.currentCharge,
                  seconds: _turnSeconds,
                  mayaLife: _match.playerALife,
                  diegoLife: _match.playerBLife,
                  pauseUsed: _pauseUsedBy.contains(_match.currentPlayerId),
                  paused: _paused,
                  onPause: _pauseMatch,
                  onBack: () => Navigator.of(context).pop(),
                  onMayaTap: () => _tapPlayerTarget('player_a'),
                  onDiegoTap: () => _tapPlayerTarget('player_b'),
                ),
                if (_match.matchOver)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${(_match.winnerPlayerName ?? 'PLAYER').toUpperCase()} WINS',
                      style: TextStyle(
                        color: palette.accent,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -.25),
                        radius: 1.15,
                        colors: [
                          Color.lerp(
                            palette.background,
                            palette.zoneAlt,
                            .22,
                          )!,
                          Color.lerp(
                            palette.background,
                            palette.zone,
                            .10,
                          )!,
                          palette.background,
                        ],
                        stops: const [0, .58, 1],
                      ),
                    ),
                    child: Row(
                      children: [
                      _CourtArrow(
                        icon: Icons.chevron_left,
                        enabled: _courtView > 0,
                        palette: palette,
                        onPressed: () => setState(() => _courtView = (_courtView - 1).clamp(0, 2)),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onHorizontalDragEnd: (details) {
                            final velocity = details.primaryVelocity ?? 0;
                            if (velocity < -120 && _courtView < 2) {
                              setState(
                                () => _courtView =
                                    (_courtView + 1).clamp(0, 2),
                              );
                            } else if (velocity > 120 && _courtView > 0) {
                              setState(
                                () => _courtView =
                                    (_courtView - 1).clamp(0, 2),
                              );
                            }
                          },
                          child: LayoutBuilder(
                            builder: (context, courtConstraints) {
                              final zoneWidth =
                                  (courtConstraints.maxWidth / 4.55)
                                      .clamp(138.0, 235.0);
                              final stripWidth = zoneWidth * 5;
                              final overflow =
                                  (stripWidth - courtConstraints.maxWidth)
                                      .clamp(0.0, double.infinity);
                              final panFraction = _courtView / 2.0;
                              final translateX = -overflow * panFraction;

                              return ClipRect(
                                child: OverflowBox(
                                  alignment: Alignment.centerLeft,
                                  minWidth: stripWidth,
                                  maxWidth: stripWidth,
                                  minHeight: 0,
                                  maxHeight: courtConstraints.maxHeight,
                                  child: Transform.translate(
                                    offset: Offset(translateX, 0),
                                    child: SizedBox(
                                      width: stripWidth,
                                      height: courtConstraints.maxHeight,
                                      child: Row(
                                        children: [
                                          for (final entry in visibleZones)
                                            SizedBox(
                                              width: zoneWidth,
                                              child: _HexZoneCluster(
                                                zoneIndex: entry.key,
                                                zone: entry.value,
                                                match: _match,
                                                palette: palette,
                                                visibleTrap:
                                                    _visibleTrapAt(entry.key),
                                                trapDeploymentActive:
                                                    _match.selectedTrap != null,
                                                legalTrapDeployment:
                                                    _match.selectedTrap != null &&
                                                    _match
                                                        .isLegalTrapDeploymentZone(
                                                      entry.key,
                                                    ),
                                                pendingTrapDeployment:
                                                    _pendingTrapZone == entry.key,
                                                onTap: () =>
                                                    _tapZone(entry.key),
                                                onBeingTap: _tapBeing,
                                                onBeingLongPress:
                                                    _showBeingActions,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      _CourtArrow(
                        icon: Icons.chevron_right,
                        enabled: _courtView < 2,
                        palette: palette,
                        onPressed: () => setState(() => _courtView = (_courtView + 1).clamp(0, 2)),
                      ),
                    ],
                    ),
                  ),
                ),
                _AllanGauntlet(
                  open: _allanGauntletOpen,
                  allanCharge: _match.currentCharge,
                  palette: palette,
                  onToggle: () => setState(
                    () => _allanGauntletOpen = !_allanGauntletOpen,
                  ),
                  onPass: _match.matchOver ? null : () => _run(_match.passAction),
                  child: _BattleCoinCarousel(
                    match: _match,
                    palette: palette,
                    focusIndex: _battleCoinFocus,
                    onFocusChanged: (value) =>
                        setState(() => _battleCoinFocus = value),
                    // Development Battle Tray activation:
                    // first tap focuses/selects the coin; tapping the already
                    // selected coin again opens its approved gameplay action.
                    // Long-press remains as a shortcut to the same action.
                    onBeingTap: (being) {
                      final alreadySelected =
                          _match.selectedCoinBeingId == being.id;
                      if (alreadySelected) {
                        _showBeingCoinActions(being);
                      } else {
                        setState(() => _match.selectCoin(being));
                      }
                    },
                    onBeingLongPress: _showBeingCoinActions,
                    onTrapTap: (trap) {
                      final alreadySelected = _match.selectedTrapId == trap.id;
                      if (alreadySelected) {
                        _showTrapCoinActions(trap);
                      } else {
                        setState(() {
                          _pendingTrapZone = null;
                          _match.selectTrap(trap.id);
                        });
                      }
                    },
                    onTrapLongPress: _showTrapCoinActions,
                  ),
                ),
              ],
            );
          },
            ),
          ),
          if (_match.selectedTrap != null && !_paused)
            Positioned(
              top: 59,
              left: 92,
              right: 92,
              child: IgnorePointer(
                ignoring: false,
                child: Center(
                  child: Container(
                    key: const ValueKey('trap-deployment-banner'),
                    padding: const EdgeInsets.fromLTRB(12, 5, 6, 5),
                    decoration: BoxDecoration(
                      color: palette.panel.withValues(alpha: .96),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: palette.accent.withValues(alpha: .72),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: palette.accent.withValues(alpha: .14),
                          blurRadius: 14,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 16,
                          color: palette.accent,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _pendingTrapZone == null
                              ? 'TRAP DEPLOYMENT · CHOOSE A GLOWING ZONE'
                              : 'ZONE SELECTED · TAP AGAIN TO DEPLOY',
                          style: TextStyle(
                            color: palette.ink,
                            fontWeight: FontWeight.w900,
                            fontSize: 9,
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          key: const ValueKey('trap-deployment-cancel'),
                          onPressed: () => setState(() {
                            _pendingTrapZone = null;
                            final trap = _match.selectedTrap;
                            if (trap != null) {
                              _match.selectTrap(trap.id);
                            }
                          }),
                          child: Text(
                            'CANCEL',
                            style: TextStyle(
                              color: palette.accent,
                              fontWeight: FontWeight.w900,
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (_paused)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black.withValues(alpha: .72),
                child: Center(
                  child: Container(
                    width: 330,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: palette.panel,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: palette.accent.withValues(alpha: .55),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.pause_circle_filled,
                          size: 46,
                          color: palette.accent,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'PAUSED',
                          style: TextStyle(
                            color: palette.ink,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '00:${_pauseSeconds.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            color: palette.ink,
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'Pause time remaining',
                          style: TextStyle(color: palette.muted),
                        ),
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: _resumeMatch,
                          style: FilledButton.styleFrom(
                            backgroundColor: palette.accent,
                            foregroundColor: palette.onAccent,
                          ),
                          child: const Text('RESUME'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}


class _CourtPalette {
  const _CourtPalette({
    required this.background,
    required this.panel,
    required this.zone,
    required this.zoneAlt,
    required this.accent,
    required this.ink,
    required this.muted,
    required this.onAccent,
  });

  final Color background;
  final Color panel;
  final Color zone;
  final Color zoneAlt;
  final Color accent;
  final Color ink;
  final Color muted;
  final Color onAccent;
}

_CourtPalette _courtPaletteFor(CourtDesign design) {
  switch (design) {
    case CourtDesign.classicDark:
      return const _CourtPalette(
        background: Color(0xFF07110E),
        panel: Color(0xFF0D1915),
        zone: Color(0xFF173126),
        zoneAlt: Color(0xFF214635),
        accent: Color(0xFFD0A84E),
        ink: Color(0xFFF4F2E8),
        muted: Color(0xFF9FB0A7),
        onAccent: Color(0xFF17130A),
      );
    case CourtDesign.earthTones:
      return const _CourtPalette(
        background: Color(0xFF211A13),
        panel: Color(0xFF30251A),
        zone: Color(0xFF5A432D),
        zoneAlt: Color(0xFF73563A),
        accent: Color(0xFFD49A57),
        ink: Color(0xFFFFF4E3),
        muted: Color(0xFFCDBCA7),
        onAccent: Color(0xFF24180E),
      );
    case CourtDesign.mysticPurple:
      return const _CourtPalette(
        background: Color(0xFF160C24),
        panel: Color(0xFF241238),
        zone: Color(0xFF3D2458),
        zoneAlt: Color(0xFF573276),
        accent: Color(0xFFC084FC),
        ink: Color(0xFFF7EFFF),
        muted: Color(0xFFC7B4D9),
        onAccent: Color(0xFF1A0B28),
      );
    case CourtDesign.oceanBreeze:
      return const _CourtPalette(
        background: Color(0xFF082330),
        panel: Color(0xFF0D3442),
        zone: Color(0xFF15566B),
        zoneAlt: Color(0xFF1E7187),
        accent: Color(0xFF65D6E8),
        ink: Color(0xFFF0FCFF),
        muted: Color(0xFFA8D7DF),
        onAccent: Color(0xFF06232C),
      );
    case CourtDesign.natureGreen:
      return const _CourtPalette(
        background: Color(0xFF102117),
        panel: Color(0xFF183222),
        zone: Color(0xFF2D5A3B),
        zoneAlt: Color(0xFF3B714A),
        accent: Color(0xFF8CCB67),
        ink: Color(0xFFF3FAEE),
        muted: Color(0xFFB3C9B5),
        onAccent: Color(0xFF112113),
      );
    case CourtDesign.goldBlack:
      return const _CourtPalette(
        background: Color(0xFF080808),
        panel: Color(0xFF111111),
        zone: Color(0xFF24211A),
        zoneAlt: Color(0xFF393125),
        accent: Color(0xFFE5B94B),
        ink: Color(0xFFFFF8E4),
        muted: Color(0xFFBDB49F),
        onAccent: Color(0xFF17130A),
      );
    case CourtDesign.minimalLight:
      return const _CourtPalette(
        background: Color(0xFFF2F6F8),
        panel: Color(0xFFFFFFFF),
        zone: Color(0xFFDDE8ED),
        zoneAlt: Color(0xFFC9DCE4),
        accent: Color(0xFF3F7C94),
        ink: Color(0xFF172A33),
        muted: Color(0xFF607780),
        onAccent: Colors.white,
      );
    case CourtDesign.sunsetWarm:
      return const _CourtPalette(
        background: Color(0xFF2A1612),
        panel: Color(0xFF3A1E18),
        zone: Color(0xFF713A2D),
        zoneAlt: Color(0xFF94503A),
        accent: Color(0xFFF0A24C),
        ink: Color(0xFFFFF2E8),
        muted: Color(0xFFD5B4A3),
        onAccent: Color(0xFF2B160D),
      );
    case CourtDesign.iceStone:
      return const _CourtPalette(
        background: Color(0xFF17232B),
        panel: Color(0xFF22323D),
        zone: Color(0xFF405866),
        zoneAlt: Color(0xFF58717F),
        accent: Color(0xFF9ED7EA),
        ink: Color(0xFFF2FAFD),
        muted: Color(0xFFB8CBD4),
        onAccent: Color(0xFF15252D),
      );
    case CourtDesign.bloodIron:
      return const _CourtPalette(
        background: Color(0xFF170B0B),
        panel: Color(0xFF251010),
        zone: Color(0xFF452222),
        zoneAlt: Color(0xFF623030),
        accent: Color(0xFFCF4D45),
        ink: Color(0xFFFFF0EE),
        muted: Color(0xFFD0AAA7),
        onAccent: Colors.white,
      );
  }
}

class _CourtTopHud extends StatelessWidget {
  const _CourtTopHud({
    required this.palette,
    required this.courtName,
    required this.round,
    required this.currentPlayer,
    required this.actions,
    required this.allan,
    required this.seconds,
    required this.mayaLife,
    required this.diegoLife,
    required this.pauseUsed,
    required this.paused,
    required this.onPause,
    required this.onBack,
    required this.onMayaTap,
    required this.onDiegoTap,
  });

  final _CourtPalette palette;
  final String courtName;
  final int round;
  final String currentPlayer;
  final int actions;
  final int allan;
  final int seconds;
  final int mayaLife;
  final int diegoLife;
  final bool pauseUsed;
  final bool paused;
  final VoidCallback onPause;
  final VoidCallback onBack;
  final VoidCallback onMayaTap;
  final VoidCallback onDiegoTap;

  String get _timerText {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.lerp(palette.panel, palette.background, .22)!,
            palette.panel,
            Color.lerp(palette.panel, palette.accent, .08)!,
          ],
        ),
        border: Border(
          bottom: BorderSide(
            color: palette.accent.withValues(alpha: .32),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .20),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 1020,
              height: 50,
              child: Row(
                children: [
                  IconButton(
                    onPressed: onBack,
                    icon: Icon(Icons.arrow_back, color: palette.ink),
                  ),
                  Text(
                    '${courtName.toUpperCase()} · COURT 01',
                    style: TextStyle(
                      color: palette.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(width: 4),
                  _PlayerChip(
                    name: 'MAYA',
                    life: mayaLife,
                    onTap: onMayaTap,
                    palette: palette,
                  ),
                  const Spacer(),
                  _HudChip('ROUND $round', palette: palette),
                  const SizedBox(width: 3),
                  _HudChip(
                    '${currentPlayer.toUpperCase()} TURN',
                    palette: palette,
                  ),
                  const SizedBox(width: 3),
                  _HudChip('$actions ACTIONS', palette: palette),
                  const SizedBox(width: 3),
                  _HudChip('ALN $allan/5', palette: palette),
                  const SizedBox(width: 3),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: seconds <= 15
                          ? const Color(0xFF8D2727)
                          : palette.background.withValues(alpha: .64),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: seconds <= 15
                            ? const Color(0xFFFF8A80)
                            : palette.accent.withValues(alpha: .5),
                      ),
                    ),
                    child: Text(
                      _timerText,
                      style: TextStyle(
                        color: seconds <= 15 ? Colors.white : palette.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 3),
                  IconButton(
                    tooltip: pauseUsed ? 'Pause already used' : 'Pause match',
                    onPressed: pauseUsed || paused ? null : onPause,
                    icon: Icon(
                      pauseUsed
                          ? Icons.pause_circle_outline
                          : Icons.pause_circle_filled,
                      color: pauseUsed
                          ? palette.muted.withValues(alpha: .45)
                          : palette.accent,
                    ),
                  ),
                  const Spacer(),
                  _PlayerChip(
                    name: 'DIEGO',
                    life: diegoLife,
                    onTap: onDiegoTap,
                    palette: palette,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PlayerChip extends StatelessWidget {
  const _PlayerChip({
    required this.name,
    required this.life,
    required this.onTap,
    required this.palette,
  });

  final String name;
  final int life;
  final VoidCallback onTap;
  final _CourtPalette palette;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: palette.background.withValues(alpha: .34),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: palette.accent.withValues(alpha: .14),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name,
              style: TextStyle(
                color: palette.ink,
                fontWeight: FontWeight.w900,
                fontSize: 9,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              List<String>.filled(life, '♥').join(),
              style: const TextStyle(
                color: Color(0xFFFF5454),
                fontWeight: FontWeight.w900,
                fontSize: 10,
                letterSpacing: .5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HudChip extends StatelessWidget {
  const _HudChip(
    this.text, {
    required this.palette,
  });

  final String text;
  final _CourtPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: palette.background.withValues(alpha: .5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: palette.accent.withValues(alpha: .3),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: palette.ink,
          fontSize: 9,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _CourtArrow extends StatelessWidget {
  const _CourtArrow({
    required this.icon,
    required this.enabled,
    required this.palette,
    required this.onPressed,
  });

  final IconData icon;
  final bool enabled;
  final _CourtPalette palette;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: palette.panel.withValues(alpha: enabled ? .72 : .24),
        shape: const CircleBorder(),
        child: IconButton(
          onPressed: enabled ? onPressed : null,
          icon: Icon(
            icon,
            size: 28,
            color: enabled
                ? palette.ink
                : palette.muted.withValues(alpha: .3),
          ),
        ),
      ),
    );
  }
}

class _HexZoneCluster extends StatelessWidget {
  const _HexZoneCluster({
    required this.zoneIndex,
    required this.zone,
    required this.match,
    required this.palette,
    required this.visibleTrap,
    required this.trapDeploymentActive,
    required this.legalTrapDeployment,
    required this.pendingTrapDeployment,
    required this.onTap,
    required this.onBeingTap,
    required this.onBeingLongPress,
  });

  final int zoneIndex;
  final DulaZone zone;
  final DulaMatchController match;
  final _CourtPalette palette;
  final DeployedTrapInstance? visibleTrap;
  final bool trapDeploymentActive;
  final bool legalTrapDeployment;
  final bool pendingTrapDeployment;
  final VoidCallback onTap;
  final ValueChanged<BattleBeingInstance> onBeingTap;
  final ValueChanged<BattleBeingInstance> onBeingLongPress;

  @override
  Widget build(BuildContext context) {
    final beings = match.activeBeings
        .where((being) => !being.isDefeated && being.zoneIndex == zoneIndex)
        .take(6)
        .toList(growable: false);

    final dimmed = trapDeploymentActive && !legalTrapDeployment;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: dimmed ? .32 : 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 3),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: pendingTrapDeployment
                      ? Color.lerp(palette.panel, palette.accent, .18)
                      : palette.panel.withValues(alpha: .88),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: pendingTrapDeployment
                        ? palette.accent
                        : legalTrapDeployment
                            ? palette.accent.withValues(alpha: .82)
                            : palette.accent.withValues(alpha: .22),
                    width: pendingTrapDeployment ? 2.5 : legalTrapDeployment ? 2 : 1,
                  ),
                  boxShadow: legalTrapDeployment
                      ? [
                          BoxShadow(
                            color: palette.accent.withValues(
                              alpha: pendingTrapDeployment ? .34 : .20,
                            ),
                            blurRadius: pendingTrapDeployment ? 16 : 10,
                            spreadRadius: pendingTrapDeployment ? 2 : 0,
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  children: [
                    Text(
                      pendingTrapDeployment
                          ? 'CONFIRM TRAP'
                          : legalTrapDeployment
                              ? 'PLACE TRAP'
                              : zone.label.toUpperCase(),
                      style: TextStyle(
                        color: legalTrapDeployment
                            ? palette.accent
                            : palette.ink,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      pendingTrapDeployment || legalTrapDeployment
                          ? zone.label.toUpperCase()
                          : zone.biome.name.toUpperCase(),
                      style: TextStyle(
                        color: palette.muted,
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (visibleTrap != null)
                Container(
                  margin: const EdgeInsets.only(top: 3),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: palette.panel.withValues(alpha: .90),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: palette.accent.withValues(alpha: .55),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.adjust,
                        size: 9,
                        color: palette.accent,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        visibleTrap!.trap.name.toUpperCase(),
                        style: TextStyle(
                          color: palette.accent,
                          fontSize: 7,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: 2),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final tileFromHeight = (constraints.maxHeight - 4) / 2.36;
                  final tileFromWidth = constraints.maxWidth / 1.72;
                  final tile = tileFromHeight
                      .clamp(40.0, 108.0)
                      .clamp(40.0, tileFromWidth)
                      .toDouble();
                  final horizontalStep = tile * .72;
                  final verticalStep = tile * .62;
                  final islandWidth = tile * 1.72;
                  final islandHeight = tile * 2.36;

                  return Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(40),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: .34),
                            blurRadius: 24,
                            offset: const Offset(0, 18),
                          ),
                        ],
                      ),
                      child: SizedBox(
                        width: islandWidth,
                        height: islandHeight,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: IgnorePointer(
                                child: _ZoneScenery(
                                  biomeName: zone.biome.name,
                                  palette: palette,
                                  zoneIndex: zoneIndex,
                                ),
                              ),
                            ),
                            if (legalTrapDeployment)
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(38),
                                      border: Border.all(
                                        color: palette.accent.withValues(
                                          alpha: pendingTrapDeployment ? .92 : .52,
                                        ),
                                        width: pendingTrapDeployment ? 3 : 2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: palette.accent.withValues(
                                            alpha: pendingTrapDeployment ? .28 : .16,
                                          ),
                                          blurRadius: pendingTrapDeployment ? 22 : 14,
                                          spreadRadius: pendingTrapDeployment ? 4 : 1,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            for (var index = 0; index < 6; index++)
                              Positioned(
                                key: ValueKey('zone-$zoneIndex-hex-$index'),
                                left: (index % 2) * horizontalStep +
                                    ((index ~/ 2).isOdd ? tile * .12 : 0),
                                top: (index ~/ 2) * verticalStep,
                                child: _HexSlot(
                                  size: tile,
                                  palette: palette,
                                  alternate: (index + zoneIndex).isOdd,
                                  biomeName: zone.biome.name,
                                  slotIndex: index,
                                  being: index < beings.length
                                      ? beings[index]
                                      : null,
                                  selected: index < beings.length &&
                                      match.selectedBeingInstanceId ==
                                          beings[index].instanceId,
                                  onTap: index < beings.length
                                      ? () => onBeingTap(beings[index])
                                      : null,
                                  onLongPress: index < beings.length
                                      ? () => onBeingLongPress(beings[index])
                                      : null,
                                ),
                              ),
                            if (pendingTrapDeployment)
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: Center(
                                    child: Container(
                                      key: ValueKey(
                                        'trap-zone-confirm-$zoneIndex',
                                      ),
                                      width: tile * .72,
                                      height: tile * .72,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: palette.panel.withValues(alpha: .88),
                                        border: Border.all(
                                          color: palette.accent,
                                          width: 3,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: palette.accent.withValues(alpha: .38),
                                            blurRadius: 18,
                                            spreadRadius: 3,
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.location_on,
                                            color: palette.accent,
                                            size: tile * .26,
                                          ),
                                          Text(
                                            'TAP AGAIN',
                                            style: TextStyle(
                                              color: palette.ink,
                                              fontSize: tile * .075,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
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
            ],
          ),
        ),
      ),
    );
  }
}

class _ZoneScenery extends StatelessWidget {
  const _ZoneScenery({
    required this.biomeName,
    required this.palette,
    required this.zoneIndex,
  });

  final String biomeName;
  final _CourtPalette palette;
  final int zoneIndex;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ZoneSceneryPainter(
        biomeName: biomeName,
        palette: palette,
        zoneIndex: zoneIndex,
      ),
    );
  }
}

class _ZoneSceneryPainter extends CustomPainter {
  const _ZoneSceneryPainter({
    required this.biomeName,
    required this.palette,
    required this.zoneIndex,
  });

  final String biomeName;
  final _CourtPalette palette;
  final int zoneIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .58);

    // Ground halo / island footprint.
    final ground = Paint()
      ..shader = RadialGradient(
        colors: [
          Color.lerp(palette.zone, palette.accent, .13)!.withValues(alpha: .28),
          palette.background.withValues(alpha: .02),
        ],
      ).createShader(
        Rect.fromCircle(
          center: center,
          radius: size.width * .62,
        ),
      );
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(0, size.height * .10),
        width: size.width * 1.22,
        height: size.height * .72,
      ),
      ground,
    );

    final line = Paint()
      ..color = palette.accent.withValues(alpha: .14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final detail = Paint()
      ..color = Color.lerp(palette.zoneAlt, palette.accent, .18)!
          .withValues(alpha: .55);

    if (biomeName == 'forest') {
      for (var i = 0; i < 7; i++) {
        final x = size.width * (.08 + ((i * 17 + zoneIndex * 9) % 84) / 100);
        final y = size.height * (.20 + ((i * 23 + zoneIndex * 7) % 55) / 100);
        final r = size.width * (.035 + (i % 3) * .008);
        canvas.drawCircle(Offset(x, y), r, detail);
        canvas.drawLine(
          Offset(x, y + r * .5),
          Offset(x, y + r * 1.6),
          line,
        );
      }
    } else if (biomeName == 'village') {
      for (var i = 0; i < 3; i++) {
        final x = size.width * (.12 + i * .33);
        final y = size.height * (.20 + (i.isOdd ? .06 : 0));
        final w = size.width * .14;
        final h = size.height * .10;
        final body = Rect.fromLTWH(x, y, w, h);
        canvas.drawRRect(
          RRect.fromRectAndRadius(body, const Radius.circular(3)),
          detail,
        );
        final roof = Path()
          ..moveTo(x - w * .08, y)
          ..lineTo(x + w * .50, y - h * .55)
          ..lineTo(x + w * 1.08, y)
          ..close();
        canvas.drawPath(roof, Paint()..color = palette.accent.withValues(alpha: .34));
      }
    } else if (biomeName == 'coast' || biomeName == 'water') {
      final wave = Paint()
        ..color = Colors.white.withValues(alpha: .15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      for (var row = 0; row < 5; row++) {
        final y = size.height * (.18 + row * .14);
        final path = Path()..moveTo(size.width * .04, y);
        for (var x = 0.04; x <= .96; x += .08) {
          final xx = size.width * x;
          final yy = y + ((x * 100 + row * 11).round().isEven ? 2.5 : -2.5);
          path.lineTo(xx, yy);
        }
        canvas.drawPath(path, wave);
      }
    } else if (biomeName == 'clearing') {
      for (var i = 0; i < 9; i++) {
        final x = size.width * (.08 + ((i * 29 + zoneIndex * 5) % 84) / 100);
        final y = size.height * (.20 + ((i * 13 + zoneIndex * 11) % 58) / 100);
        canvas.drawCircle(
          Offset(x, y),
          size.width * .012,
          detail,
        );
      }
      canvas.drawCircle(
        Offset(size.width * .50, size.height * .22),
        size.width * .055,
        Paint()..color = palette.accent.withValues(alpha: .18),
      );
    } else {
      for (var i = 0; i < 6; i++) {
        final x = size.width * (.10 + ((i * 23 + zoneIndex * 7) % 78) / 100);
        final y = size.height * (.18 + ((i * 19 + zoneIndex * 9) % 60) / 100);
        canvas.drawCircle(Offset(x, y), size.width * .018, detail);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ZoneSceneryPainter oldDelegate) {
    return oldDelegate.biomeName != biomeName ||
        oldDelegate.palette != palette ||
        oldDelegate.zoneIndex != zoneIndex;
  }
}

class _HexSlot extends StatelessWidget {
  const _HexSlot({
    required this.size,
    required this.palette,
    required this.alternate,
    required this.biomeName,
    required this.slotIndex,
    this.being,
    this.selected = false,
    this.onTap,
    this.onLongPress,
  });

  final double size;
  final _CourtPalette palette;
  final bool alternate;
  final String biomeName;
  final int slotIndex;
  final BattleBeingInstance? being;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final base = alternate ? palette.zoneAlt : palette.zone;
    final tint = switch (biomeName) {
      'coast' => const Color(0xFF2E6F78),
      'water' => const Color(0xFF205E78),
      'forest' => const Color(0xFF315D32),
      'village' => const Color(0xFF6B5634),
      'clearing' => const Color(0xFF746136),
      _ => base,
    };
    final fill = Color.lerp(base, tint, .34)!;
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: CustomPaint(
        painter: _ExtrudedHexPainter(
          top: fill,
          side: Color.alphaBlend(
            Colors.black.withValues(alpha: .28),
            fill,
          ),
          stroke: selected
              ? palette.accent
              : palette.accent.withValues(alpha: .28),
          strokeWidth: selected ? 3 : 1,
          depth: size * .18,
          textureSeed: slotIndex,
          biomeName: biomeName,
        ),
        child: SizedBox(
          width: size,
          height: size,
          child: Align(
            alignment: const Alignment(0, -.12),
            child: being == null
                ? null
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: size * .42,
                        height: size * .42,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected
                                ? palette.accent
                                : palette.ink.withValues(alpha: .50),
                            width: selected ? 3 : 1.4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: selected
                                  ? palette.accent.withValues(alpha: .34)
                                  : Colors.black.withValues(alpha: .36),
                              blurRadius: selected ? 12 : 7,
                              spreadRadius: selected ? 1 : 0,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: CoinArt(coinKey: 'being:${being!.being.id}'),
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 1),
                        padding: EdgeInsets.symmetric(
                          horizontal: size * .055,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: palette.panel.withValues(alpha: .88),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: palette.accent.withValues(alpha: .34),
                          ),
                        ),
                        child: Text(
                          '${being!.hp} HP',
                          style: TextStyle(
                            color: palette.ink,
                            fontWeight: FontWeight.w900,
                            fontSize: size * .075,
                            height: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _ExtrudedHexPainter extends CustomPainter {
  const _ExtrudedHexPainter({
    required this.top,
    required this.side,
    required this.stroke,
    required this.strokeWidth,
    required this.depth,
    required this.textureSeed,
    required this.biomeName,
  });

  final Color top;
  final Color side;
  final Color stroke;
  final double strokeWidth;
  final double depth;
  final int textureSeed;
  final String biomeName;

  Path _hex(Size size, double yOffset) {
    final usableHeight = size.height - depth;
    return Path()
      ..moveTo(size.width * .25, yOffset)
      ..lineTo(size.width * .75, yOffset)
      ..lineTo(size.width, yOffset + usableHeight * .5)
      ..lineTo(size.width * .75, yOffset + usableHeight)
      ..lineTo(size.width * .25, yOffset + usableHeight)
      ..lineTo(0, yOffset + usableHeight * .5)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final usableHeight = size.height - depth;
    final topPath = _hex(size, 0);

    final p0 = Offset(size.width * .25, 0);
    final p1 = Offset(size.width * .75, 0);
    final p2 = Offset(size.width, usableHeight * .5);
    final p3 = Offset(size.width * .75, usableHeight);
    final p4 = Offset(size.width * .25, usableHeight);
    final p5 = Offset(0, usableHeight * .5);

    final q2 = p2.translate(0, depth);
    final q3 = p3.translate(0, depth);
    final q4 = p4.translate(0, depth);
    final q5 = p5.translate(0, depth);

    // Real visible extrusion facets instead of a second flat hex.
    final rightFace = Path()
      ..moveTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy)
      ..lineTo(q3.dx, q3.dy)
      ..lineTo(q2.dx, q2.dy)
      ..close();
    final bottomFace = Path()
      ..moveTo(p3.dx, p3.dy)
      ..lineTo(p4.dx, p4.dy)
      ..lineTo(q4.dx, q4.dy)
      ..lineTo(q3.dx, q3.dy)
      ..close();
    final leftFace = Path()
      ..moveTo(p4.dx, p4.dy)
      ..lineTo(p5.dx, p5.dy)
      ..lineTo(q5.dx, q5.dy)
      ..lineTo(q4.dx, q4.dy)
      ..close();

    canvas.drawPath(
      leftFace,
      Paint()..color = Color.lerp(side, Colors.black, .14)!,
    );
    canvas.drawPath(
      bottomFace,
      Paint()..color = Color.lerp(side, Colors.black, .24)!,
    );
    canvas.drawPath(
      rightFace,
      Paint()..color = Color.lerp(side, Colors.white, .05)!,
    );

    final topPaint = Paint()
      ..shader = LinearGradient(
        begin: const Alignment(-.7, -.8),
        end: const Alignment(.8, .9),
        colors: [
          Color.lerp(top, Colors.white, .15)!,
          top,
          Color.lerp(top, Colors.black, .14)!,
        ],
        stops: const [0, .52, 1],
      ).createShader(
        Rect.fromLTWH(0, 0, size.width, usableHeight),
      );
    canvas.drawPath(topPath, topPaint);

    // Deterministic biome texture.
    canvas.save();
    canvas.clipPath(topPath);

    final detail = Paint()
      ..color = (biomeName == 'coast' || biomeName == 'water'
              ? Colors.white
              : Colors.black)
          .withValues(alpha: .11);
    for (var i = 0; i < 7; i++) {
      final x = size.width * (.14 + (((i * 29 + textureSeed * 13) % 70) / 100));
      final y = usableHeight *
          (.16 + (((i * 17 + textureSeed * 23) % 62) / 100));
      canvas.drawCircle(Offset(x, y), size.width * .018, detail);
    }

    if (biomeName == 'forest') {
      final moss = Paint()..color = const Color(0xFF94C96F).withValues(alpha: .12);
      canvas.drawCircle(
        Offset(size.width * .34, usableHeight * .36),
        size.width * .11,
        moss,
      );
      canvas.drawCircle(
        Offset(size.width * .63, usableHeight * .64),
        size.width * .09,
        moss,
      );
    } else if (biomeName == 'coast' || biomeName == 'water') {
      final waterLine = Paint()
        ..color = Colors.white.withValues(alpha: .16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      for (var r = 0; r < 3; r++) {
        final y = usableHeight * (.30 + r * .20);
        canvas.drawArc(
          Rect.fromLTWH(size.width * .18, y, size.width * .62, size.width * .18),
          3.25,
          2.4,
          false,
          waterLine,
        );
      }
    } else if (biomeName == 'village') {
      final stone = Paint()
        ..color = Colors.white.withValues(alpha: .08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      canvas.drawLine(
        Offset(size.width * .27, usableHeight * .38),
        Offset(size.width * .70, usableHeight * .58),
        stone,
      );
      canvas.drawLine(
        Offset(size.width * .34, usableHeight * .65),
        Offset(size.width * .66, usableHeight * .31),
        stone,
      );
    }
    canvas.restore();

    // Beveled rim.
    canvas.drawPath(
      topPath,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
    canvas.drawLine(
      p0,
      p1,
      Paint()
        ..color = Colors.white.withValues(alpha: .18)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _ExtrudedHexPainter oldDelegate) {
    return oldDelegate.top != top ||
        oldDelegate.side != side ||
        oldDelegate.stroke != stroke ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.depth != depth ||
        oldDelegate.textureSeed != textureSeed ||
        oldDelegate.biomeName != biomeName;
  }
}

class _BattleCoinItem {
  const _BattleCoinItem.being(this.being, this.quantity) : trap = null;
  const _BattleCoinItem.trap(this.trap, this.quantity) : being = null;

  final Being? being;
  final TrapCoinDefinition? trap;
  final int quantity;

  String get name => being?.name ?? trap!.name;
  String get coinKey => being != null ? 'being:${being!.id}' : 'trap:${trap!.id}';
}

class _AllanGauntlet extends StatelessWidget {
  const _AllanGauntlet({
    required this.open,
    required this.allanCharge,
    required this.palette,
    required this.onToggle,
    required this.onPass,
    required this.child,
  });

  final bool open;
  final int allanCharge;
  final _CourtPalette palette;
  final VoidCallback onToggle;
  final VoidCallback? onPass;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!open) {
      return Container(
        height: 54,
        margin: const EdgeInsets.fromLTRB(8, 0, 8, 6),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: palette.panel.withValues(alpha: .96),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: palette.accent.withValues(alpha: .16),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                key: const ValueKey('allan-gauntlet-toggle'),
                borderRadius: BorderRadius.circular(14),
                onTap: onToggle,
                child: SizedBox(
                  height: 44,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'ALN Gauntlet',
                      style: TextStyle(
                        color: palette.ink,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _GauntletPassButton(
              palette: palette,
              onPass: onPass,
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.lerp(palette.panel, palette.background, .18)!,
            palette.panel.withValues(alpha: .98),
            Color.lerp(palette.panel, palette.accent, .07)!,
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: palette.accent.withValues(alpha: .30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .32),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: palette.accent.withValues(alpha: .08),
            blurRadius: 12,
          ),
        ],
      ),
      child: Row(
        children: [
          InkWell(
            key: const ValueKey('allan-gauntlet-toggle'),
            borderRadius: BorderRadius.circular(18),
            onTap: onToggle,
            child: Container(
              width: 62,
              height: 56,
              margin: const EdgeInsets.only(left: 5),
              decoration: BoxDecoration(
                color: palette.background.withValues(alpha: .70),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: palette.accent.withValues(alpha: .48),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'ALN',
                    style: TextStyle(
                      color: palette.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 9,
                      letterSpacing: .4,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '$allanCharge / 5',
                    key: const ValueKey('allan-gauntlet-charge'),
                    style: TextStyle(
                      color: palette.accent,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: child),
          const SizedBox(width: 4),
          _GauntletPassButton(
            palette: palette,
            onPass: onPass,
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

class _GauntletPassButton extends StatelessWidget {
  const _GauntletPassButton({
    required this.palette,
    required this.onPass,
  });

  final _CourtPalette palette;
  final VoidCallback? onPass;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      key: const ValueKey('battle-tray-pass'),
      onPressed: onPass,
      style: FilledButton.styleFrom(
        backgroundColor: palette.accent,
        foregroundColor: palette.onAccent,
        minimumSize: const Size(84, 42),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: const Text(
        'PASS',
        style: TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 14,
        ),
      ),
    );
  }
}

class _BattleCoinCarousel extends StatefulWidget {
  const _BattleCoinCarousel({
    required this.match,
    required this.palette,
    required this.focusIndex,
    required this.onFocusChanged,
    required this.onBeingTap,
    required this.onBeingLongPress,
    required this.onTrapTap,
    required this.onTrapLongPress,
  });

  final DulaMatchController match;
  final _CourtPalette palette;
  final int focusIndex;
  final ValueChanged<int> onFocusChanged;
  final ValueChanged<Being> onBeingTap;
  final ValueChanged<Being> onBeingLongPress;
  final ValueChanged<TrapCoinDefinition> onTrapTap;
  final ValueChanged<TrapCoinDefinition> onTrapLongPress;

  @override
  State<_BattleCoinCarousel> createState() => _BattleCoinCarouselState();
}

class _BattleCoinCarouselState extends State<_BattleCoinCarousel> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController(
      initialPage: widget.focusIndex,
      viewportFraction: .16,
    );
  }

  @override
  void didUpdateWidget(covariant _BattleCoinCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusIndex != widget.focusIndex &&
        _controller.hasClients) {
      final page = (_controller.page ?? widget.focusIndex.toDouble()).round();
      if (page != widget.focusIndex) {
        _controller.animateToPage(
          widget.focusIndex,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_BattleCoinItem> _items() {
    final items = <_BattleCoinItem>[];
    for (final being in widget.match.loadout) {
      final quantity = widget.match.beingCopiesRemaining(
        widget.match.currentPlayerId,
        being.id,
      );
      if (quantity > 0) {
        items.add(_BattleCoinItem.being(being, quantity));
      }
    }
    for (final trap in widget.match.battleTraps) {
      final quantity = widget.match.trapCopiesRemaining(
        widget.match.currentPlayerId,
        trap.id,
      );
      if (quantity > 0) {
        items.add(_BattleCoinItem.trap(trap, quantity));
      }
    }
    return items;
  }

  void _animateTo(int page, int itemCount) {
    if (itemCount == 0 || !_controller.hasClients) return;
    final target = page.clamp(0, itemCount - 1).toInt();
    _controller.animateToPage(
      target,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  void _activateItem(_BattleCoinItem item, int index) {
    _animateTo(index, _items().length);
    widget.onFocusChanged(index);
    if (item.being != null) {
      widget.onBeingTap(item.being!);
    } else {
      widget.onTrapTap(item.trap!);
    }
  }

  void _longPressItem(_BattleCoinItem item, int index) {
    _animateTo(index, _items().length);
    widget.onFocusChanged(index);
    if (item.being != null) {
      widget.onBeingLongPress(item.being!);
    } else {
      widget.onTrapLongPress(item.trap!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _items();
    final safeFocus = items.isEmpty
        ? 0
        : widget.focusIndex.clamp(0, items.length - 1).toInt();

    return SizedBox(
      height: 68,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            _TrayArrow(
              key: const ValueKey('battle-tray-left-arrow'),
              icon: Icons.chevron_left,
              enabled: items.isNotEmpty && safeFocus > 0,
              palette: widget.palette,
              onPressed: () => _animateTo(safeFocus - 1, items.length),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        'NO BATTLE COINS REMAIN',
                        style: TextStyle(
                          color: widget.palette.muted,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    )
                  : PageView.builder(
                      key: const ValueKey('allan-coin-carousel'),
                      controller: _controller,
                      physics: const PageScrollPhysics(),
                      itemCount: items.length,
                      onPageChanged: widget.onFocusChanged,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return AnimatedBuilder(
                          animation: _controller,
                          builder: (context, child) {
                            final page = _controller.hasClients
                                ? (_controller.page ?? safeFocus.toDouble())
                                : safeFocus.toDouble();
                            final distance = (page - index).abs().clamp(0.0, 2.0);
                            final scale = 1.0 - (distance * .18);
                            final opacity =
                                (1.0 - (distance * .27)).clamp(.42, 1.0);
                            final focused = distance < .45;
                            final coinSize = focused ? 50.0 : 40.0;

                            return Transform.scale(
                              scale: scale,
                              child: Opacity(
                                opacity: opacity,
                                child: GestureDetector(
                                  key: ValueKey('allan-coin-page-$index'),
                                  onTap: () => _activateItem(item, index),
                                  onLongPress: () =>
                                      _longPressItem(item, index),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 100),
                                        width: coinSize,
                                        height: coinSize,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: widget.palette.background,
                                          border: Border.all(
                                            color: focused
                                                ? widget.palette.accent
                                                : widget.palette.muted
                                                    .withValues(alpha: .62),
                                            width: focused ? 3 : 1,
                                          ),
                                          boxShadow: focused
                                              ? [
                                                  BoxShadow(
                                                    color: widget.palette.accent
                                                        .withValues(alpha: .28),
                                                    blurRadius: 14,
                                                    spreadRadius: 2,
                                                  ),
                                                ]
                                              : null,
                                        ),
                                        clipBehavior: Clip.antiAlias,
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            CoinArt(coinKey: item.coinKey),
                                            Align(
                                              alignment: Alignment.bottomCenter,
                                              child: Container(
                                                width: double.infinity,
                                                padding: const EdgeInsets.fromLTRB(
                                                  2,
                                                  6,
                                                  2,
                                                  2,
                                                ),
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors: [
                                                      Colors.transparent,
                                                      Colors.black.withValues(
                                                        alpha: .82,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                child: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    FittedBox(
                                                      fit: BoxFit.scaleDown,
                                                      child: Text(
                                                        item.name.toUpperCase(),
                                                        maxLines: 1,
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 7,
                                                          fontWeight:
                                                              FontWeight.w900,
                                                        ),
                                                      ),
                                                    ),
                                                    Text(
                                                      '×${item.quantity}',
                                                      style: TextStyle(
                                                        color:
                                                            widget.palette.accent,
                                                        fontSize: 7,
                                                        height: .9,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
            // Locked placement: right carousel arrow is immediately LEFT of PASS.
            _TrayArrow(
              key: const ValueKey('battle-tray-right-arrow'),
              icon: Icons.chevron_right,
              enabled: items.isNotEmpty && safeFocus < items.length - 1,
              palette: widget.palette,
              onPressed: () => _animateTo(safeFocus + 1, items.length),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrayArrow extends StatelessWidget {
  const _TrayArrow({
    super.key,
    required this.icon,
    required this.enabled,
    required this.palette,
    required this.onPressed,
  });

  final IconData icon;
  final bool enabled;
  final _CourtPalette palette;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.background.withValues(alpha: enabled ? .72 : .28),
      shape: const CircleBorder(),
      child: IconButton(
        visualDensity: VisualDensity.compact,
        onPressed: enabled ? onPressed : null,
        icon: Icon(
          icon,
          size: 28,
          color: enabled
              ? palette.ink
              : palette.muted.withValues(alpha: .32),
        ),
      ),
    );
  }
}
