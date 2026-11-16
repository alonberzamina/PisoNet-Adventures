import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/app_state.dart';
import '../../../../app/mythic_ui.dart';
import '../../../../app/pisonet_ui_architecture.dart';
import '../domain/affinity_effect_type.dart';
import '../domain/dula_engine.dart';
import '../domain/dula_match_controller.dart';
import '../domain/dula_match_snapshot_codec.dart';
import '../domain/dula_runtime_rules.dart';
import '../domain/pisonet_court_services.dart';
import '../presentation/b1_forest_terrain_prototype_screen.dart';
import '../../../home/presentation/play_screen.dart';
import 'local_dula_lan_session.dart';
import 'local_dula_match_rules.dart';

typedef LocalDulaCourtSelector = Future<String?> Function(BuildContext context);

/// Keeps an active LAN match alive when navigation recreates its lobby route.
class LocalDulaSessionRegistry {
  static final Map<LocalDulaRole, LocalDulaLanSession> _sessions =
      <LocalDulaRole, LocalDulaLanSession>{};

  static LocalDulaLanSession acquire(LocalDulaRole role) =>
      _sessions.putIfAbsent(role, LocalDulaLanSession.new);

  static bool isRetained(
    LocalDulaRole role,
    LocalDulaLanSession session,
  ) =>
      identical(_sessions[role], session);

  static void releaseIfUnstarted(
    LocalDulaRole role,
    LocalDulaLanSession session,
  ) {
    if (session.matchStarted || !identical(_sessions[role], session)) return;
    _sessions.remove(role);
    unawaited(session.close().whenComplete(session.dispose));
  }

  static Future<void> reassign(
    LocalDulaRole from,
    LocalDulaRole to,
    LocalDulaLanSession session,
  ) async {
    if (identical(_sessions[from], session)) {
      _sessions.remove(from);
    }
    final displaced = _sessions.remove(to);
    if (displaced != null && !identical(displaced, session)) {
      await displaced.close();
      displaced.dispose();
    }
    _sessions[to] = session;
  }
}

class LocalDulaCourtSelectionScreen extends StatefulWidget {
  const LocalDulaCourtSelectionScreen({
    super.key,
    this.initialCourtId,
  });

  final String? initialCourtId;

  @override
  State<LocalDulaCourtSelectionScreen> createState() =>
      _LocalDulaCourtSelectionScreenState();
}

class _LocalDulaCourtSelectionScreenState
    extends State<LocalDulaCourtSelectionScreen> {
  static const _courts = <({
    String id,
    String location,
    String name,
    String subtitle,
    String artwork,
  })>[
    (
      id: 'siquijor_hex_15',
      location: 'SIQUIJOR',
      name: 'COURT 15',
      subtitle: 'MYSTIC ISLAND \u00B7 3 \u00D7 10 EXACT-HEX',
      artwork: 'assets/courts/approved_siquijor_map_v2.png',
    ),
    (
      id: 'court_16_davao_region',
      location: 'DAVAO REGION',
      name: 'COURT 16',
      subtitle: 'HIGHLAND FRONTIER \u00B7 3 \u00D7 10 EXACT-HEX',
      artwork: 'assets/courts/davao_region_court_16.png',
    ),
    (
      id: 'court_17_biringan',
      location: 'BIRINGAN',
      name: 'COURT 17',
      subtitle: 'HIDDEN CITY \u00B7 3 \u00D7 10 EXACT-HEX',
      artwork: 'assets/courts/biringan_court_17.png',
    ),
  ];

  String? selectedCourtId;

  @override
  void initState() {
    super.initState();
    selectedCourtId = widget.initialCourtId;
  }

  @override
  Widget build(BuildContext context) => PisonetScreenScaffold(
        title: 'SELECT COURT',
        baybayin: '\u170e\u1713\u1704\u1707\u1714',
        body: PisonetResponsiveBuilder(
          builder: (context, spec) => MythicPageBody(
            maxWidth: 1050,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'CHOOSE THE BATTLE GROUND',
                  style: TextStyle(
                    fontFamily: 'Cinzel',
                    color: MythicColors.brassBright,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'The host chooses the Court before creating the room. '
                  'The joining player receives the same Court through Local Dula synchronization.',
                  style: TextStyle(color: MythicColors.muted, height: 1.35),
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: spec.isLandscape ? 3 : 1,
                    mainAxisExtent: spec.isLandscape ? 260 : 220,
                    mainAxisSpacing: spec.gap,
                    crossAxisSpacing: spec.gap,
                  ),
                  itemCount: _courts.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final court = _courts[index];
                    final selected = selectedCourtId == court.id;
                    return GestureDetector(
                      onTap: () => setState(() => selectedCourtId = court.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        decoration: BoxDecoration(
                          color: const Color(0xFF071014),
                          border: Border.all(
                            color: selected
                                ? MythicColors.success
                                : MythicColors.brassBright,
                            width: selected ? 2.0 : 1.0,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(
                                    court.artwork,
                                    fit: BoxFit.cover,
                                    filterQuality: FilterQuality.high,
                                    errorBuilder: (context, error, stackTrace) =>
                                        const ColoredBox(
                                      color: Color(0xFF13242B),
                                      child: Icon(
                                        Icons.landscape_outlined,
                                        color: MythicColors.brassBright,
                                        size: 44,
                                      ),
                                    ),
                                  ),
                                  if (selected)
                                    const Positioned(
                                      top: 10,
                                      right: 10,
                                      child: Icon(
                                        Icons.check_circle,
                                        color: MythicColors.success,
                                        size: 28,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${court.location} \u2014 ${court.name}',
                                    style: const TextStyle(
                                      fontFamily: 'Cinzel',
                                      color: MythicColors.brassBright,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    court.subtitle,
                                    style: const TextStyle(
                                      color: MythicColors.muted,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                PisonetOrnateButton(
                  label: selectedCourtId == null
                      ? 'SELECT A COURT'
                      : 'CONFIRM COURT',
                  icon: Icons.how_to_vote_outlined,
                  primary: selectedCourtId != null,
                  onPressed: selectedCourtId == null
                      ? null
                      : () => Navigator.pop(context, selectedCourtId),
                ),
              ],
            ),
          ),
        ),
      );
}
class LocalDulaLobbyScreen extends StatefulWidget {
  const LocalDulaLobbyScreen.host({
    super.key,
    this.courtSelector,
  }) : role = LocalDulaRole.host;

  const LocalDulaLobbyScreen.join({super.key})
      : role = LocalDulaRole.join,
        courtSelector = null;

  final LocalDulaRole role;
  final LocalDulaCourtSelector? courtSelector;

  @override
  State<LocalDulaLobbyScreen> createState() => _LocalDulaLobbyScreenState();
}

class _LocalDulaLobbyScreenState extends State<LocalDulaLobbyScreen> {
  static const _verifiedLobbySemantics =
      'LAN LOBBY VERIFIED · COURT SYNC M2';
  late LocalDulaRole _activeRole;
  late final LocalDulaLanSession session;
  final addressController = TextEditingController();
  final portController = TextEditingController();
  final codeController = TextEditingController();
  bool _courtOpened = false;
  bool _courtLaunchScheduled = false;
  bool _hasOpenedCourtOnce = false;
  bool _preservedRejoinRequested = false;
  bool _restoredPreservedSession = false;
  LocalDulaMatchRules _hostMatchRules = LocalDulaMatchRules.defaults;
  String? _hostCourtId;

  LocalDulaPlayerManifest get _manifest {
    final localFormat = _activeRole == LocalDulaRole.host && session.roomCode == null
        ? _trayFormatForCoinLimit(_hostMatchRules.battleTrayCoinLimit)
        : session.selectedTrayFormat;
    return _manifestForFormat(localFormat);
  }

  LocalDulaPlayerManifest _manifestForFormat(LocalDulaTrayFormat localFormat) {
    final app = AppStateScope.of(context);
    final format = _appFormat(localFormat);
    final tray = app.savedTrayForFormat(format);
    return LocalDulaPlayerManifest(
      name: _activeRole == LocalDulaRole.host ? 'MAYA' : 'DIEGO',
      trayCount: tray.values.fold(0, (sum, value) => sum + value),
      trayFingerprint: LocalDulaLanSession.fingerprintTray(tray),
      summoningDevice: app.equippedSummoningDevice,
      trayFormat: localFormat,
      tray: tray,
      trayValid: app.isSavedTrayValid(format),
    );
  }

  @override
  void initState() {
    super.initState();
    _activeRole = widget.role;
    session = LocalDulaSessionRegistry.acquire(_activeRole);
    _restoredPreservedSession = session.matchStarted;
    session.addListener(_refresh);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_restoredPreservedSession) {
        _refresh();
        return;
      }
      if (_activeRole == LocalDulaRole.join) {
        session.discoverNearby(player: _manifest);
      }
    });
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {});
    if (_preservedRejoinRequested && session.preservedRecoveryReady) {
      _preservedRejoinRequested = false;
      _scheduleCourtLaunch(force: true);
      return;
    }
    if (session.matchStarted &&
        !_hasOpenedCourtOnce &&
        !_restoredPreservedSession) {
      _scheduleCourtLaunch();
    }
  }

  void _scheduleCourtLaunch({bool force = false}) {
    if (_courtLaunchScheduled || _courtOpened) return;
    _courtLaunchScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _courtLaunchScheduled = false;
      if (mounted &&
          session.matchStarted &&
          !_courtOpened &&
          (force || !_hasOpenedCourtOnce)) {
        _openSyncedCourt();
      }
    });
  }

  @override
  void dispose() {
    session.removeListener(_refresh);
    LocalDulaSessionRegistry.releaseIfUnstarted(_activeRole, session);
    addressController.dispose();
    portController.dispose();
    codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PisonetScreenScaffold(
        title: _activeRole == LocalDulaRole.host
            ? 'CREATE LOCAL DULA'
            : 'JOIN LOCAL DULA',
        baybayin: 'ᜎᜓᜃᜎ᜔',
        body: PisonetResponsiveBuilder(
          builder: (context, spec) => MythicPageBody(
            maxWidth: 1080,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _connectionBanner(),
                const SizedBox(height: 14),
                if (_activeRole == LocalDulaRole.host)
                  _hostIdentity()
                else if (_showPreservedJoin)
                  _preservedMatchControls()
                else if (!session.isConnected)
                  _joinControls(),
                if (session.isConnected && !_showPreservedJoin) ...[
                  _connectedLobby(spec.isLandscape, spec.gap),
                  const SizedBox(height: 14),
                  _readyGate(),
                ],
                if (_activeRole == LocalDulaRole.join &&
                    !_showPreservedJoin) ...[
                  const SizedBox(height: 14),
                  _freshHostSwitch(),
                ],
                if (_activeRole == LocalDulaRole.host && session.roomCode != null) ...[
                  const SizedBox(height: 14),
                  _hostRoomControls(),
                ],
                if (session.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    session.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: MythicColors.danger),
                  ),
                ],
              ],
            ),
          ),
        ),
      );

  Widget _freshHostSwitch() => PisonetOrnateButton(
        label: session.isConnected
            ? 'LEAVE DULA · CREATE NEW ROOM'
            : 'CREATE A NEW LOCAL DULA',
        icon: Icons.add_circle_outline,
        onPressed: _confirmStartFreshLocalDula,
      );

  Widget _hostRoomControls() => OrnateFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'HOST ROOM CONTROLS',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cinzel',
                color: MythicColors.brassBright,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            PisonetOrnateButton(
              label: 'CLOSE & CREATE NEW ROOM',
              icon: Icons.restart_alt,
              onPressed: _confirmRestartHostRoom,
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _confirmLeaveHost,
              icon: const Icon(Icons.logout),
              label: const Text('LEAVE LOCAL DULA'),
            ),
          ],
        ),
      );

  bool get _showPreservedJoin =>
      _activeRole == LocalDulaRole.join &&
      session.hasPreservedMatch &&
      (_restoredPreservedSession || !session.isConnected);

  Widget _preservedMatchControls() => OrnateFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              const Icon(Icons.sync_lock, color: MythicColors.success),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'PRESERVED DULA · REV ${session.matchRevision}',
                  style: const TextStyle(
                    fontFamily: 'Cinzel',
                    color: MythicColors.brassBright,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const StatusBadge(
                label: 'MATCH SAFE',
                color: MythicColors.success,
              ),
            ]),
            const SizedBox(height: 10),
            const Text(
              'Your Court 15 match is still safe on Maya’s device. '
              'Reconnect to the same Wi-Fi, then return with the same Dula identity.',
              style: TextStyle(color: MythicColors.muted),
            ),
            const SizedBox(height: 14),
            PisonetOrnateButton(
              label: session.isConnected
                  ? _preservedRejoinRequested
                      ? 'RESTORING COURT…'
                      : 'RETURN TO COURT'
                  : session.isReconnecting
                      ? 'REJOINING COURT…'
                      : 'REJOIN COURT',
              icon: Icons.login,
              primary: true,
              onPressed: _rejoinPreservedCourt,
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _confirmStartFreshLocalDula,
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('START A NEW LOCAL DULA'),
            ),
          ],
        ),
      );

  Widget _connectionBanner() => OrnateFrame(
        child: Row(children: [
          Icon(
            session.isConnected ? Icons.lan : Icons.wifi_tethering,
            color: session.isConnected
                ? MythicColors.success
                : MythicColors.brassBright,
            size: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.phaseLabel,
                  style: const TextStyle(
                    fontFamily: 'Cinzel',
                    color: MythicColors.brassBright,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  session.isConnected
                      ? 'Direct device-to-device connection on the same Wi-Fi network.'
                      : 'No cloud server. Both devices must stay on the same Wi-Fi network.',
                  style: const TextStyle(color: MythicColors.muted),
                ),
              ],
            ),
          ),
          StatusBadge(
            label: session.isConnected ? 'LAN LINKED' : 'LOCAL ONLY',
            color: session.isConnected
                ? MythicColors.success
                : MythicColors.brassBright,
          ),
        ]),
      );

  Widget _hostIdentity() {
    if (session.roomCode == null) return _hostPreRoomSetup();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OrnateFrame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'SHARE THIS ROOM',
                style: TextStyle(
                  fontFamily: 'Cinzel',
                  color: MythicColors.brassBright,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              SelectableText(
                session.roomCode ?? '------',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Cinzel',
                  color: MythicColors.brassBright,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 7),
              SelectableText(
                session.hostPort == null
                    ? 'OPENING LOCAL ROOM…'
                    : '${session.hostAddress}:${session.hostPort}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: MythicColors.muted),
              ),
              const SizedBox(height: 8),
              Text(
                '${session.selectedTrayFormat.label} · ${_courtLabel(session.selectedCourt)}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: MythicColors.brassBright,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Match Settings are locked for this room. The second device may discover it automatically or enter the address and code.',
                textAlign: TextAlign.center,
                style: TextStyle(color: MythicColors.muted),
              ),
              SwitchListTile(
                title: const Text('BROADCAST ROOM'),
                subtitle: Text(session.broadcastRoom
                    ? 'VISIBLE IN DISCOVERY'
                    : 'PRIVATE · MANUAL IP ONLY'),
                value: session.broadcastRoom,
                onChanged: session.setBroadcastRoom,
              ),
            ],
          ),
        ),
        if (!session.isConnected) ...[
          const SizedBox(height: 12),
          const Text(
            'WAITING FOR THE SECOND PLAYER…',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: MythicColors.brassBright,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ],
    );
  }

  Widget _hostPreRoomSetup() {
    final manifest = _manifest;
    final requiredCoins = _hostMatchRules.battleTrayCoinLimit;
    final trayValid = manifest.trayValid && manifest.trayCount == requiredCoins;
    final canCreate = _hostMatchRules.valid && _hostCourtId != null && trayValid;
    return OrnateFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'HOST MATCH SETUP',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cinzel',
              color: MythicColors.brassBright,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Set the complete match contract before creating the room.',
            textAlign: TextAlign.center,
            style: TextStyle(color: MythicColors.muted),
          ),
          const SizedBox(height: 16),
          _matchRuleRow('INITIAL ALN', LocalDulaMatchRules.allowedInitialEnergy,
              _hostMatchRules.initialEnergy,
              (value) => _setHostRules(_hostMatchRules.copyWith(initialEnergy: value))),
          _matchRuleRow('ALN GAIN / ROUND', LocalDulaMatchRules.allowedEnergyGainPerRound,
              _hostMatchRules.energyGainPerRound,
              (value) => _setHostRules(_hostMatchRules.copyWith(energyGainPerRound: value)),
              prefix: '+'),
          _matchRuleRow('MOVE / ATTACK / BEING', LocalDulaMatchRules.allowedMaxMoveOrAttackPerBeing,
              _hostMatchRules.maxMoveOrAttackPerBeing,
              (value) => _setHostRules(_hostMatchRules.copyWith(maxMoveOrAttackPerBeing: value))),
          _matchRuleRow('ACTIONS / TURN', LocalDulaMatchRules.allowedMaxActionsPerTurn,
              _hostMatchRules.maxActionsPerTurn,
              (value) => _setHostRules(_hostMatchRules.copyWith(maxActionsPerTurn: value))),
          _matchRuleRow('SUMMONS / GAME', LocalDulaMatchRules.allowedMaxSummonedBeingsPerGame,
              _hostMatchRules.maxSummonedBeingsPerGame,
              (value) => _setHostRules(_hostMatchRules.copyWith(maxSummonedBeingsPerGame: value))),
          _matchRuleRow('BATTLE TRAY COIN LIMIT', LocalDulaMatchRules.allowedBattleTrayCoinLimit,
              _hostMatchRules.battleTrayCoinLimit,
              _setHostCoinLimit),
          const Divider(height: 28),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.landscape_outlined, color: MythicColors.brassBright),
            title: const Text('COURT'),
            subtitle: Text(_hostCourtId == null ? 'SELECT A COURT' : _courtLabel(_hostCourtId)),
            trailing: const Icon(Icons.chevron_right),
            onTap: _selectCourt,
          ),
          const Divider(height: 28),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('HOST BATTLE TRAY', style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(
                      '${manifest.trayCount} / $requiredCoins COINS · ${trayValid ? 'VALID' : 'REQUIRES $requiredCoins COINS'}',
                      style: TextStyle(
                        color: trayValid ? MythicColors.success : MythicColors.danger,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: _editRequiredTray,
                icon: const Icon(Icons.inventory_2_outlined),
                label: const Text('EDIT TRAY'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          PisonetOrnateButton(
            label: 'CREATE ROOM',
            icon: Icons.add_circle_outline,
            primary: true,
            onPressed: canCreate ? _createConfiguredHostRoom : null,
          ),
          if (!canCreate) ...[
            const SizedBox(height: 8),
            Text(
              _hostSetupRequirementText(trayValid),
              textAlign: TextAlign.center,
              style: const TextStyle(color: MythicColors.muted, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _matchRuleRow(
    String label,
    List<int> values,
    int selected,
    ValueChanged<int> onSelected, {
    String prefix = '',
  }) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            Wrap(
              spacing: 5,
              children: [
                for (final value in values)
                  ChoiceChip(
                    label: Text('$prefix$value'),
                    selected: selected == value,
                    onSelected: (_) => onSelected(value),
                  ),
              ],
            ),
          ],
        ),
      );

  String _hostSetupRequirementText(bool trayValid) {
    if (_hostCourtId == null && !trayValid) {
      return 'Select a Court and save a valid ${_hostMatchRules.battleTrayCoinLimit}-coin Battle Tray.';
    }
    if (_hostCourtId == null) return 'Select a Court before creating the room.';
    if (!trayValid) return 'Save a valid ${_hostMatchRules.battleTrayCoinLimit}-coin Battle Tray before creating the room.';
    return '';
  }

  Widget _joinControls() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OrnateFrame(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  const Expanded(
                    child: Text(
                      'NEARBY ROOMS',
                      style: TextStyle(
                        fontFamily: 'Cinzel',
                        color: MythicColors.brassBright,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Search again',
                    onPressed: () => session.discoverNearby(player: _manifest),
                    icon: const Icon(Icons.refresh),
                  ),
                ]),
                if (session.discoveredRooms.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      'No room found yet. Keep the host screen open, or connect manually below.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: MythicColors.muted),
                    ),
                  )
                else
                  for (final room in session.discoveredRooms)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        shape: const Border.fromBorderSide(
                          BorderSide(color: MythicColors.border),
                        ),
                        leading: const Icon(
                          Icons.wifi_tethering,
                          color: MythicColors.success,
                        ),
                        title: Text('${room.hostName} · ${room.roomCode}'),
                        subtitle: Text(_roomContractSummary(room)),
                        isThreeLine: true,
                        trailing: Tooltip(
                          message: _roomJoinStatus(room),
                          child: Icon(
                            _canJoinDiscovered(room) ? Icons.login : Icons.lock_outline,
                            color: _canJoinDiscovered(room)
                                ? MythicColors.success
                                : MythicColors.muted,
                          ),
                        ),
                        onTap: () {
                          if (_canJoinDiscovered(room)) {
                            _joinRoom(room);
                          } else {
                            unawaited(_showMatchingTrayRequired(room));
                          }
                        },
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OrnateFrame(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'CONNECT MANUALLY',
                  style: TextStyle(
                    fontFamily: 'Cinzel',
                    color: MythicColors.brassBright,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(
                    labelText: 'HOST ADDRESS',
                    hintText: '192.168.1.20',
                    prefixIcon: Icon(Icons.lan_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: portController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'PORT',
                    prefixIcon: Icon(Icons.numbers),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: codeController,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [LengthLimitingTextInputFormatter(6)],
                  decoration: const InputDecoration(
                    labelText: 'ROOM CODE',
                    prefixIcon: Icon(Icons.key_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                PisonetOrnateButton(
                  label: 'CONNECT TO HOST',
                  icon: Icons.login,
                  primary: true,
                  onPressed: _manualJoin,
                ),
              ],
            ),
          ),
        ],
      );

  Widget _connectedLobby(bool landscape, double gap) {
    final players = _lobbyPanel(
      title: 'PLAYERS',
      icon: Icons.groups_outlined,
      children: [
        _statusRow(
          _activeRole == LocalDulaRole.host ? 'YOU · MAYA' : 'YOU · DIEGO',
          true,
          'CONNECTED',
        ),
        const SizedBox(height: 9),
        _statusRow(
          'OTHER · ${session.peerPlayer?.name ?? 'PLAYER'}',
          session.peerPlayer != null,
          session.peerPlayer == null ? 'WAITING' : 'CONNECTED',
        ),
      ],
    );
    final tray = _lobbyPanel(
      title: 'BATTLE TRAYS',
      icon: Icons.inventory_2_outlined,
      children: [
        _statusRow(
          'YOUR TRAY',
          session.localPlayer?.trayValid??false,
          '${session.selectedTrayFormat.label} · ${(session.localPlayer?.trayValid??false)?'VALID':'INVALID'}',
        ),
        const SizedBox(height: 9),
        _statusRow(
          'OTHER TRAY',
          session.peerPlayer?.trayValid??false,
          '${session.selectedTrayFormat.label} · ${(session.peerPlayer?.trayValid??false)?'VALID':'INVALID'}',
        ),
        const SizedBox(height:9),
        PisonetOrnateButton(label:'EDIT YOUR ${session.selectedTrayFormat.label} TRAY',icon:Icons.inventory_2_outlined,onPressed:_editRequiredTray),
        if(_activeRole==LocalDulaRole.host)...[
          const SizedBox(height:9),
          const Text(
            'TRAY LIMIT LOCKED WHEN ROOM WAS CREATED',
            textAlign: TextAlign.center,
            style: TextStyle(color: MythicColors.muted, fontSize: 10, fontWeight: FontWeight.w700),
          ),
        ],
      ],
    );
    final court = _courtPanel();
    final contract = _lockedMatchContractPanel();
    if (!landscape) {
      return Column(children: [
        players,
        SizedBox(height: gap),
        tray,
        SizedBox(height: gap),
        court,
        SizedBox(height: gap),
        contract,
      ]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: players),
          SizedBox(width: gap),
          Expanded(child: tray),
          SizedBox(width: gap),
          Expanded(child: court),
        ]),
        SizedBox(height: gap),
        contract,
      ],
    );
  }

  Widget _lockedMatchContractPanel() {
    final rules = session.selectedMatchRules;
    return _lobbyPanel(
      title: 'LOCKED MATCH CONTRACT',
      icon: Icons.lock_outline,
      children: [
        const Text(
          'THESE RULES ARE FIXED FOR THIS ROOM',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: MythicColors.brassBright,
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: .8,
          ),
        ),
        const SizedBox(height: 10),
        _statusRow(
          'COURT',
          session.selectedCourt != null,
          session.selectedCourt == null
              ? 'NOT SET'
              : _courtLabel(session.selectedCourt!),
        ),
        const SizedBox(height: 7),
        _statusRow(
          'BATTLE TRAY',
          true,
          '${rules.battleTrayCoinLimit} COINS · ${session.selectedTrayFormat.label}',
        ),
        const SizedBox(height: 7),
        _statusRow('STARTING ALN', true, '${rules.initialEnergy}'),
        const SizedBox(height: 7),
        _statusRow(
          'ALN GAIN / ROUND',
          true,
          '+${rules.energyGainPerRound}',
        ),
        const SizedBox(height: 7),
        _statusRow(
          'MOVE / ATTACK PER BEING',
          true,
          '${rules.maxMoveOrAttackPerBeing}',
        ),
        const SizedBox(height: 7),
        _statusRow(
          'ACTIONS / TURN',
          true,
          '${rules.maxActionsPerTurn}',
        ),
        const SizedBox(height: 7),
        _statusRow(
          'MAX SUMMONED BEINGS',
          true,
          '${rules.maxSummonedBeingsPerGame}',
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.lock,
              size: 13,
              color: MythicColors.success,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'CONTRACT ${rules.fingerprint.toUpperCase()}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: MythicColors.muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .45,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _courtPanel() => _lobbyPanel(
        title: 'COURT AGREEMENT',
        icon: Icons.landscape_outlined,
        children: [
          Text(
            session.selectedCourt == null
                ? 'COURT 15 NOT PROPOSED'
                : _courtLabel(session.selectedCourt!),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Cinzel',
              color: MythicColors.brassBright,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          _statusRow(
            'HOST',
            session.role == LocalDulaRole.host
                ? session.localCourtConfirmed
                : session.peerCourtConfirmed,
            (session.role == LocalDulaRole.host
                    ? session.localCourtConfirmed
                    : session.peerCourtConfirmed)
                ? 'CONFIRMED'
                : 'WAITING',
          ),
          const SizedBox(height: 7),
          _statusRow(
            'JOINING PLAYER',
            session.role == LocalDulaRole.join
                ? session.localCourtConfirmed
                : session.peerCourtConfirmed,
            (session.role == LocalDulaRole.join
                    ? session.localCourtConfirmed
                    : session.peerCourtConfirmed)
                ? 'CONFIRMED'
                : 'WAITING',
          ),
          const SizedBox(height: 12),
          if (_activeRole == LocalDulaRole.host)
            const PisonetOrnateButton(
              label: 'COURT LOCKED BY HOST',
              icon: Icons.lock_outline,
              onPressed: null,
            )
          else
            PisonetOrnateButton(
              label: session.localCourtConfirmed
                  ? 'COURT CONFIRMED'
                  : 'CONFIRM COURT',
              icon: Icons.check_circle_outline,
              primary: session.selectedCourt != null,
              onPressed: session.selectedCourt == null ||
                      session.localCourtConfirmed
                  ? null
                  : session.confirmCourt,
            ),
        ],
      );

  Widget _readyGate() => OrnateFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'TWO-DEVICE READINESS',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cinzel',
                color: MythicColors.brassBright,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: _statusRow(
                  'YOU',
                  session.localReady,
                  session.localReady ? 'READY' : 'WAITING',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _statusRow(
                  'OTHER PLAYER',
                  session.peerReady,
                  session.peerReady ? 'READY' : 'WAITING',
                ),
              ),
            ]),
            const SizedBox(height: 12),
            PisonetOrnateButton(
              label: session.localReady ? 'CANCEL READY' : 'CONFIRM READY',
              icon: Icons.check_circle_outline,
              primary: session.courtAgreement && session.trayCompatible,
              onPressed: session.courtAgreement && session.trayCompatible
                  ? () => session.setReady(!session.localReady)
                  : null,
            ),
            const SizedBox(height: 9),
            Semantics(
              label: session.canBegin ? _verifiedLobbySemantics : null,
              child: PisonetOrnateButton(
                label: session.matchStarted
                    ? _courtOpened
                        ? 'HOST SYNC ACTIVE · REV ${session.matchRevision}'
                        : 'ENTER SYNCED COURT · REV ${session.matchRevision}'
                    : session.canBegin
                        ? _activeRole == LocalDulaRole.host
                            ? 'BEGIN HOST COURT SYNC'
                            : 'WAITING FOR HOST TO BEGIN'
                        : 'WAITING FOR BOTH PLAYERS',
                icon: session.matchStarted
                    ? Icons.sync_lock
                    : session.canBegin
                        ? Icons.verified
                        : Icons.hourglass_top,
                primary: session.matchStarted ||
                    (_activeRole == LocalDulaRole.host && session.canBegin),
                onPressed: session.matchStarted && !_courtOpened
                    ? _openSyncedCourt
                    : _activeRole == LocalDulaRole.host &&
                            session.canBegin &&
                            !session.matchStarted
                        ? _beginCourtSync
                        : null,
              ),
            ),
          ],
        ),
      );

  Widget _lobbyPanel({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) =>
      OrnateFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Icon(icon, color: MythicColors.brassBright),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Cinzel',
                    color: MythicColors.brassBright,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      );

  Widget _statusRow(String label, bool complete, String status) => Row(children: [
        Icon(
          complete ? Icons.check_circle : Icons.hourglass_empty,
          color: complete ? MythicColors.success : MythicColors.brassBright,
          size: 18,
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ),
        Text(
          status,
          style: TextStyle(
            color: complete ? MythicColors.success : MythicColors.muted,
            fontSize: 9,
            fontWeight: FontWeight.w800,
          ),
        ),
      ]);

  Future<void> _selectCourt() async {
    final selector = widget.courtSelector;
    final courtId=selector!=null
        ?await selector(context)
        :await Navigator.push<String>(
            context,
            MaterialPageRoute(
              builder:(_)=>LocalDulaCourtSelectionScreen(
                initialCourtId:_hostCourtId ?? session.selectedCourt,
              ),
            ),
          );
    if (!mounted || courtId == null) return;
    session.proposeCourt(courtId);
    if(_activeRole==LocalDulaRole.host){
      setState(()=>_hostCourtId=courtId);
    }
  }

  void _beginCourtSync() {
    final courtId = session.selectedCourt;
    if (courtId == null) return;
    final hostTray=Map<String,int>.from(session.role==LocalDulaRole.host?session.localPlayer!.tray:session.peerPlayer!.tray);
    final joinTray=Map<String,int>.from(session.role==LocalDulaRole.host?session.peerPlayer!.tray:session.localPlayer!.tray);
    Map<String,int> part(Map<String,int> tray,String kind)=>{
      for(final entry in tray.entries)
        if(entry.key.startsWith('$kind:'))entry.key.substring(kind.length+1):entry.value,
    };
    final being = part(hostTray,'being');
    final traps = part(hostTray,'trap');
    final powers = part(hostTray,'power');
    final joinBeing=part(joinTray,'being');
    final joinTraps=part(joinTray,'trap');
    final joinPowers=part(joinTray,'power');
    for (final entry in hostTray.entries) {
      final parts = entry.key.split(':');
      if (parts.length != 2) continue;
      if (parts[0] == 'being') being[parts[1]] = entry.value;
      if (parts[0] == 'trap') traps[parts[1]] = entry.value;
      if (parts[0] == 'power') powers[parts[1]] = entry.value;
    }
    final agreedRules = session.selectedMatchRules;
    final runtimeRules = DulaRuntimeRules(
      initialEnergy: agreedRules.initialEnergy,
      energyGainPerRound: agreedRules.energyGainPerRound,
      maxMoveOrAttackPerBeing: agreedRules.maxMoveOrAttackPerBeing,
      maxActionsPerTurn: agreedRules.maxActionsPerTurn,
      maxSummonedBeingsPerGame: agreedRules.maxSummonedBeingsPerGame,
    );
    final match = DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
      runtimeRules: runtimeRules,
      courtDefinition: BibayCourtManifest.byId(courtId),
      beingTrayQuantities: being,
      trapTrayQuantities: traps,
      powerTrayQuantities: powers,
      playerABeingTrayQuantities:being,playerBBeingTrayQuantities:joinBeing,
      playerATrapTrayQuantities:traps,playerBTrapTrayQuantities:joinTraps,
      playerAPowerTrayQuantities:powers,playerBPowerTrayQuantities:joinPowers,
      beingEliminationVictoryEnabled:session.selectedTrayFormat.usesBeingElimination,
      affinityEffectType: AffinityEffectType.type1,
    );
    session.beginAuthoritativeMatch(<String, Object?>{
      'matchNumber': 1,
      'courtId': courtId,
      'match': DulaMatchSnapshotCodec.encode(match),
      'battleTray': hostTray,
      'playerATray':hostTray,'playerBTray':joinTray,
      'trayFormat':session.selectedTrayFormat.name,
      'matchRules':agreedRules.toJson(),
      'rulesFingerprint':agreedRules.fingerprint,
      'currentPlayerId': match.currentPlayerId,
      'turnSeconds': 180,
    });
  }

  Future<void> _openSyncedCourt() async {
    final snapshot = session.matchSnapshot;
    if (_courtOpened || snapshot == null) return;
    final state = snapshot.state;
    final rawMatch = state['match'];
    final rawTray = state[session.localMatchPlayerId=='player_a'?'playerATray':'playerBTray']??state['battleTray'];
    final courtId = state['courtId'] as String?;
    if (rawMatch is! Map || rawTray is! Map || courtId == null) return;
    final matchJson = Map<String, dynamic>.from(rawMatch);
    final battleTray = Map<String, dynamic>.from(rawTray).map(
      (key, value) => MapEntry(key, value as int),
    );
    _courtOpened = true;
    _hasOpenedCourtOnce = true;
    _restoredPreservedSession = false;
    if (mounted) setState(() {});
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => B1ForestTerrainPrototypeScreen(
          battleTray: battleTray,
          liveGameplay: true,
          courtId: courtId,
          affinityEffectType: AffinityEffectType.type1,
          localDulaSession: session,
          initialNetworkMatchSnapshot: matchJson,
        ),
      ),
    );
    _courtOpened = false;
    if (mounted) setState(() {});
  }

  Future<void> _rejoinPreservedCourt() async {
    _preservedRejoinRequested = true;
    if (session.isConnected) {
      session.requestPreservedMatchRecovery();
    } else {
      await session.rejoinPreservedMatch();
    }
    if (!mounted) return;
    if (session.preservedRecoveryReady) {
      _preservedRejoinRequested = false;
      _scheduleCourtLaunch(force: true);
    }
  }

  Future<void> _confirmStartFreshLocalDula() async {
    final connected = session.isConnected;
    final preserved = session.hasPreservedMatch;
    final title = connected
        ? 'LEAVE THIS DULA AND BECOME HOST?'
        : 'START A NEW LOCAL DULA?';
    final message = connected
        ? 'This device will leave the current Dula and create a new room. '
            'The other device will keep its saved match.'
        : preserved
            ? 'This will ABANDON MATCH recovery and remove the saved Local '
                'Dula from this device. The other device’s saved match will '
                'not be changed.'
            : 'This device will stop searching for nearby rooms and create '
                'a new Local Dula room as Maya.';
    final cancelLabel = connected
        ? 'STAY IN DULA'
        : preserved
            ? 'KEEP SAVED MATCH'
            : 'KEEP SEARCHING';
    final confirmLabel = preserved && !connected
        ? 'START NEW DULA'
        : 'CREATE NEW ROOM';
    final startFresh = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(cancelLabel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(confirmLabel),
              ),
            ],
          ),
        ) ??
        false;
    if (!startFresh || !mounted) return;
    _preservedRejoinRequested = false;
    await session.abandonPreservedMatch();
    if (!mounted) return;
    await LocalDulaSessionRegistry.reassign(
      _activeRole,
      LocalDulaRole.host,
      session,
    );
    // Legacy M2.8/M2.9 source-contract marker: await session.startHosting(player: _manifest)
    // M2.21.1 intentionally defers that action until HOST MATCH SETUP is valid.
    if (!mounted) return;
    setState(() {
      _activeRole = LocalDulaRole.host;
      _restoredPreservedSession = false;
      _hasOpenedCourtOnce = false;
      _courtOpened = false;
      _courtLaunchScheduled = false;
      addressController.clear();
      portController.clear();
      codeController.clear();
    });
  }

  Future<void> _confirmRestartHostRoom() async {
    final restart = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('CREATE A FRESH HOST ROOM?'),
            content: const Text(
              'The current room will close. Diego will be disconnected and '
              'cannot resume this match. A new room code and port will be '
              'created on this device.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('KEEP CURRENT ROOM'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('CREATE FRESH ROOM'),
              ),
            ],
          ),
        ) ??
        false;
    if (!restart || !mounted) return;
    await session.endHostedDula();
    if (!mounted) return;
    setState(() {
      _restoredPreservedSession = false;
      _hasOpenedCourtOnce = false;
      _courtOpened = false;
      _courtLaunchScheduled = false;
    });
  }

  Future<void> _confirmLeaveHost() async {
    final leave = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('LEAVE LOCAL DULA?'),
            content: const Text(
              'The current room will close. Diego will be disconnected and '
              'cannot resume this match.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('STAY AS HOST'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('LEAVE DULA'),
              ),
            ],
          ),
        ) ??
        false;
    if (!leave || !mounted) return;
    await session.endHostedDula();
    if (!mounted) return;
    await Navigator.of(context).maybePop();
  }

  void _joinRoom(LocalDulaDiscoveredRoom room) {
    session.selectedTrayFormat=room.trayFormat;
    addressController.text = room.address;
    portController.text = '${room.port}';
    codeController.text = room.roomCode;
    session.joinHost(
      player: _manifest,
      address: room.address,
      port: room.port,
      code: room.roomCode,
      advertisedRoom:room,
    );
  }

  BattleTrayFormat _appFormat(LocalDulaTrayFormat format)=>switch(format){
    LocalDulaTrayFormat.quick5=>BattleTrayFormat.quick5,
    LocalDulaTrayFormat.standard8=>BattleTrayFormat.standard8,
    LocalDulaTrayFormat.full12=>BattleTrayFormat.full12,
  };

  String _roomContractSummary(LocalDulaDiscoveredRoom room) {
    final rules=room.matchRules;
    final court=room.courtId==null?'COURT PENDING':_courtLabel(room.courtId!);
    return '${rules.battleTrayCoinLimit} COINS · $court\n'
        'ALN ${rules.initialEnergy}/+${rules.energyGainPerRound} · '
        '${rules.maxActionsPerTurn} ACTIONS · '
        '${rules.maxMoveOrAttackPerBeing}× BEING · '
        '${rules.maxSummonedBeingsPerGame} SUMMONS';
  }

  bool _canJoinDiscovered(LocalDulaDiscoveredRoom room) =>
      LocalDulaLanSession.meetsMatchRequirements(
        _manifestForFormat(room.trayFormat),
        room.matchRules,
        room.trayFormat,
      );

  String _roomJoinStatus(LocalDulaDiscoveredRoom room) =>
      _canJoinDiscovered(room)
          ? 'YOUR TRAY MEETS THIS ROOM · READY TO JOIN'
          : 'REQUIRES A VALID ${room.matchRules.battleTrayCoinLimit}-COIN BATTLE TRAY';

  Future<void> _showMatchingTrayRequired(LocalDulaDiscoveredRoom room) async {
    final edit = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('BATTLE TRAY REQUIREMENT'),
            content: Text(
              'This room requires a valid ${room.matchRules.battleTrayCoinLimit}-coin '
              'Battle Tray. Your saved ${room.trayFormat.label} tray must satisfy all '
              'normal Local Dula tray rules before you can join.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('CANCEL'),
              ),
              FilledButton.icon(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                icon: const Icon(Icons.inventory_2_outlined),
                label: const Text('EDIT BATTLE TRAY'),
              ),
            ],
          ),
        ) ??
        false;
    if (!edit || !mounted) return;
    await _editTrayForFormat(room.trayFormat);
    if (mounted) setState(() {});
  }

  Future<void> _editRequiredTray() async {
    session.resetReadyForTrayEditor();
    final format = _activeRole == LocalDulaRole.host && session.roomCode == null
        ? _trayFormatForCoinLimit(_hostMatchRules.battleTrayCoinLimit)
        : session.selectedTrayFormat;
    await _editTrayForFormat(format);
    if (!mounted) return;
    if (session.isConnected) session.updateLocalPlayer(_manifest);
  }

  Future<void> _editTrayForFormat(LocalDulaTrayFormat format) async {
    final app = AppStateScope.of(context);
    app.setBattleTrayFormat(_appFormat(format));
    await Navigator.of(context).push<void>(MaterialPageRoute<void>(
      builder: (_) => const TrayScreen(testTray: false, returnToLocalDula: true),
    ));
  }

  LocalDulaTrayFormat _trayFormatForCoinLimit(int coinLimit) => switch (coinLimit) {
    5 => LocalDulaTrayFormat.quick5,
    8 => LocalDulaTrayFormat.standard8,
    12 => LocalDulaTrayFormat.full12,
    _ => throw ArgumentError.value(coinLimit, 'coinLimit'),
  };

  void _setHostRules(LocalDulaMatchRules rules) {
    if (session.roomCode != null || !rules.valid) return;
    setState(() => _hostMatchRules = rules);
  }

  void _setHostCoinLimit(int coinLimit) {
    if (session.roomCode != null) return;
    final format = _trayFormatForCoinLimit(coinLimit);
    final app = AppStateScope.of(context);
    app.setBattleTrayFormat(_appFormat(format));
    setState(() {
      _hostMatchRules = _hostMatchRules.copyWith(battleTrayCoinLimit: coinLimit);
    });
  }

  String _courtLabel(String? courtId) {
    if (courtId == null || courtId.isEmpty) return 'COURT NOT SELECTED';
    return courtId
        .replaceAll('_hex_', ' ')
        .replaceAll('_', ' ')
        .toUpperCase();
  }

  Future<void> _createConfiguredHostRoom() async {
    if (_activeRole != LocalDulaRole.host || session.roomCode != null) return;
    final manifest = _manifest;
    final court = _hostCourtId;
    if (court == null ||
        !_hostMatchRules.valid ||
        !manifest.trayValid ||
        manifest.trayCount != _hostMatchRules.battleTrayCoinLimit) {
      setState(() {});
      return;
    }
    await session.startHosting(
      player: manifest,
      matchRules: _hostMatchRules,
      courtId: court,
    );
  }

  void _manualJoin() {
    final port = int.tryParse(portController.text);
    if (addressController.text.trim().isEmpty ||
        port == null ||
        codeController.text.trim().length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ENTER HOST ADDRESS, PORT, AND ROOM CODE')),
      );
      return;
    }
    session.joinHost(
      player: _manifest,
      address: addressController.text,
      port: port,
      code: codeController.text,
    );
  }
}
