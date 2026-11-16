import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'local_dula_match_rules.dart';
import 'local_dula_match_sync.dart';

enum LocalDulaRole { host, join }

enum LocalDulaTrayFormat {
  quick5(5, 'QUICK 5'),
  standard8(8, 'STANDARD 8'),
  full12(12, 'FULL 12');

  const LocalDulaTrayFormat(this.capacity,this.label);
  final int capacity;
  final String label;
  bool get usesBeingElimination => true;
}

enum LocalDulaPhase {
  idle,
  hosting,
  discovering,
  connecting,
  connected,
  incompatible,
  disconnected,
  error,
}

enum LocalDulaSyncIntegrityState {
  synced,
  checking,
  recovering,
  restored,
}

@immutable
class LocalDulaPlayerManifest {
  const LocalDulaPlayerManifest({
    required this.name,
    required this.trayCount,
    required this.trayFingerprint,
    required this.summoningDevice,
    this.trayFormat = LocalDulaTrayFormat.full12,
    this.tray = const <String,int>{},
    this.trayValid = true,
  });

  final String name;
  final int trayCount;
  final String trayFingerprint;
  final String summoningDevice;
  final LocalDulaTrayFormat trayFormat;
  final Map<String,int> tray;
  final bool trayValid;

  Map<String, Object> toJson() => {
        'name': name,
        'trayCount': trayCount,
        'trayFingerprint': trayFingerprint,
        'summoningDevice': summoningDevice,
        'trayFormat':trayFormat.name,
        'tray':tray,
        'trayValid':trayValid,
      };

  factory LocalDulaPlayerManifest.fromJson(Map<String, dynamic> json) =>
      LocalDulaPlayerManifest(
        name: (json['name'] as String? ?? 'PLAYER').trim(),
        trayCount: json['trayCount'] as int? ?? 0,
        trayFingerprint: json['trayFingerprint'] as String? ?? '',
        summoningDevice: json['summoningDevice'] as String? ?? 'NONE',
        trayFormat:LocalDulaTrayFormat.values.firstWhere(
          (value)=>value.name==(json['trayFormat'] as String? ?? 'full12'),
          orElse:()=>LocalDulaTrayFormat.full12,
        ),
        tray:json['tray'] is Map
            ? Map<String,dynamic>.from(json['tray'] as Map).map((key,value)=>MapEntry(key,value as int))
            : const <String,int>{},
        trayValid:json['trayValid'] as bool? ?? (json['trayCount'] as int? ?? 0)==12,
      );
}

@immutable
class LocalDulaDiscoveredRoom {
  const LocalDulaDiscoveredRoom({
    required this.address,
    required this.port,
    required this.roomCode,
    required this.hostName,
    this.courtId,
    this.trayFormat=LocalDulaTrayFormat.quick5,
    this.matchRules=LocalDulaMatchRules.defaults,
    this.advertisedRulesFingerprint,
  });

  final String address;
  final int port;
  final String roomCode;
  final String hostName;
  final String? courtId;
  final LocalDulaTrayFormat trayFormat;
  final LocalDulaMatchRules matchRules;

  final String? advertisedRulesFingerprint;

  bool get hasVerifiedMatchContract => advertisedRulesFingerprint != null;

  String get identity => '$address:$port:$roomCode';

  String get contractFingerprint =>
      advertisedRulesFingerprint ?? matchRules.fingerprint;
}

class LocalDulaLanSession extends ChangeNotifier {
  LocalDulaLanSession({this.discoveryPort = 42451});

  static const int protocolVersion = 1;
  static const int matchSyncVersion = 1;
  static const String protocolName = 'pisonet-local-dula';
  static const Set<String> knownCoinIds=<String>{
    'being:aswang','being:duwende','being:tiyanak','being:kapre',
    'being:manananggal','being:sirena','being:tikbalang',
    'power:ipo_ipo','trap:snare_wire','trap:guardian_veil',
  };
  static const Duration _heartbeatInterval = Duration(seconds: 2);
  static const Duration _heartbeatTimeout = Duration(seconds: 8);
  static const Duration battleIntroDuration = Duration(milliseconds: 4500);
  static const List<Duration> _reconnectDelays = <Duration>[
    Duration(milliseconds: 400),
    Duration(milliseconds: 900),
    Duration(milliseconds: 1600),
    Duration(seconds: 3),
    Duration(seconds: 5),
  ];
  final int discoveryPort;

  LocalDulaRole? role;
  LocalDulaPhase phase = LocalDulaPhase.idle;
  LocalDulaPlayerManifest? localPlayer;
  LocalDulaPlayerManifest? peerPlayer;
  String? roomCode;
  String? selectedCourt;
  LocalDulaTrayFormat selectedTrayFormat=LocalDulaTrayFormat.quick5;
  LocalDulaMatchRules selectedMatchRules=LocalDulaMatchRules.defaults;
  bool broadcastRoom=true;
  String? _advertisedCourt;
  LocalDulaTrayFormat _advertisedTrayFormat=LocalDulaTrayFormat.quick5;
  LocalDulaPlayerManifest? _advertisedLocalPlayer;
  LocalDulaMatchRules _advertisedMatchRules=LocalDulaMatchRules.defaults;
  String? _requestedAdvertisedCourt;
  LocalDulaTrayFormat? _requestedAdvertisedTrayFormat;
  String? _requestedAdvertisedRulesFingerprint;
  String? hostAddress;
  int? hostPort;
  bool localCourtConfirmed = false;
  bool peerCourtConfirmed = false;
  bool localReady = false;
  bool peerReady = false;
  bool localCourtRuntimeReady = false;
  bool peerCourtRuntimeReady = false;
  bool battleStartAuthorized = false;
  int authoritativeTurnSeconds = 180;
  int authoritativeTurnSequence = 0;
  String? errorMessage;
  LocalDulaAuthoritativeSnapshot? matchSnapshot;
  final List<LocalDulaSyncAction> pendingRemoteActions =
      <LocalDulaSyncAction>[];
  final Set<String> _receivedActionIds = <String>{};
  final Set<String> _committedActionIds = <String>{};
  int _nextLocalActionSequence = 1;
  LocalDulaSyncDecision? lastSyncDecision;
  bool localRematchRequested = false;
  bool peerRematchRequested = false;
  bool rematchDeclined = false;
  bool _authoritativeRematchStarting = false;

  final List<LocalDulaDiscoveredRoom> discoveredRooms = [];

  ServerSocket? _server;
  Socket? _socket;
  StreamSubscription<Socket>? _serverSubscription;
  StreamSubscription<String>? _messageSubscription;
  RawDatagramSocket? _discoverySocket;
  StreamSubscription<RawSocketEvent>? _discoverySubscription;
  Timer? _heartbeatTimer;
  Timer? _battleStartDelayTimer;
  Timer? _handshakeTimer;
  Timer? _reconnectTimer;
  Timer? _syncRestoredTimer;
  Timer? _advertisementTimer;
  DateTime _lastInboundAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _closing = false;
  bool _reconnecting = false;
  bool _reconnectSuppressed = false;
  int _reconnectAttempt = 0;
  int _socketGeneration = 0;
  String? _resumeToken;
  String? _expectedPeerResumeToken;
  bool _awaitingPreservedRecovery = false;
  LocalDulaSyncIntegrityState _syncIntegrityState =
      LocalDulaSyncIntegrityState.synced;
  String? _lastVerifiedFingerprint;

  bool get isConnected => phase == LocalDulaPhase.connected;
  bool get isReconnecting => _reconnecting && !isConnected;
  LocalDulaSyncIntegrityState get syncIntegrityState => _syncIntegrityState;
  bool get syncIntegrityUncertain =>
      _syncIntegrityState == LocalDulaSyncIntegrityState.checking ||
      _syncIntegrityState == LocalDulaSyncIntegrityState.recovering;
  bool get matchEnded {
    final rawMatch = matchSnapshot?.state['match'];
    return rawMatch is Map && rawMatch['matchOver'] == true;
  }
  int get matchNumber => matchSnapshot?.state['matchNumber'] as int? ?? 1;
  bool get canRequestRematch =>
      isConnected && !syncIntegrityUncertain && matchEnded;
  bool get canHostBeginRematch => role == LocalDulaRole.host &&
      canRequestRematch &&
      localRematchRequested &&
      peerRematchRequested &&
      !_authoritativeRematchStarting;
  bool get canSubmitMatchActions =>
      isConnected && !syncIntegrityUncertain && !matchEnded;
  String? get verifiedStateFingerprint => _lastVerifiedFingerprint;
  bool get trayCompatible {
    final local=localPlayer;
    final peer=peerPlayer;
    if(local==null || peer==null)return false;
    final legacyFull12=local.tray.isEmpty && peer.tray.isEmpty &&
        local.trayCount==12 && peer.trayCount==12;
    if(legacyFull12)return true;
    return local.trayFormat==selectedTrayFormat &&
        peer.trayFormat==selectedTrayFormat &&
        validateTrayManifest(local) && validateTrayManifest(peer) &&
        local.trayCount==selectedTrayFormat.capacity &&
        peer.trayCount==selectedTrayFormat.capacity;
  }
  bool get courtAgreement => selectedCourt != null &&
      localCourtConfirmed &&
      peerCourtConfirmed;
  bool get canBegin =>
      isConnected && trayCompatible && courtAgreement && localReady && peerReady;
  bool get matchStarted => matchSnapshot != null;
  int get matchRevision => matchSnapshot?.revision ?? -1;
  bool get hasPreservedMatch =>
      role == LocalDulaRole.join &&
      matchStarted &&
      _resumeToken != null &&
      localPlayer != null &&
      hostAddress != null &&
      hostPort != null &&
      roomCode != null;
  bool get canRejoinPreservedMatch => hasPreservedMatch && !isConnected;
  bool get preservedRecoveryReady =>
      hasPreservedMatch && isConnected && !_awaitingPreservedRecovery;
  String get localMatchPlayerId =>
      role == LocalDulaRole.host ? 'player_a' : 'player_b';

  String get courtConnectionLabel {
    if (isConnected) {
      return switch (_syncIntegrityState) {
        LocalDulaSyncIntegrityState.synced => 'SYNC ACTIVE',
        LocalDulaSyncIntegrityState.checking => 'SYNC CHECK',
        LocalDulaSyncIntegrityState.recovering => 'RECOVERING STATE',
        LocalDulaSyncIntegrityState.restored => 'SYNC RESTORED',
      };
    }
    if (role == LocalDulaRole.join && isReconnecting) return 'RECONNECTING';
    if (matchStarted) return 'MATCH PRESERVED · WAITING FOR PEER';
    return phaseLabel;
  }

  String get phaseLabel => switch (phase) {
        LocalDulaPhase.idle => 'NOT CONNECTED',
        LocalDulaPhase.hosting => 'ROOM OPEN',
        LocalDulaPhase.discovering => 'SEARCHING NEARBY',
        LocalDulaPhase.connecting => 'CONNECTING',
        LocalDulaPhase.connected => 'CONNECTED',
        LocalDulaPhase.incompatible => 'INCOMPATIBLE VERSION',
        LocalDulaPhase.disconnected => 'DISCONNECTED',
        LocalDulaPhase.error => 'CONNECTION ERROR',
      };

  static String fingerprintTray(Map<String, int> tray) {
    final entries = tray.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return entries.map((entry) => '${entry.key}:${entry.value}').join('|');
  }

  static bool meetsMatchRequirements(
    LocalDulaPlayerManifest manifest,
    LocalDulaMatchRules rules,
    LocalDulaTrayFormat format,
  ) {
    return rules.valid &&
        rules.battleTrayCoinLimit == format.capacity &&
        manifest.trayFormat == format &&
        manifest.trayCount == rules.battleTrayCoinLimit &&
        validateTrayManifest(manifest);
  }

  static bool validateTrayManifest(LocalDulaPlayerManifest manifest){
    // Protocol-v1 peers did not include the private snapshot. Keep their
    // established Full 12 handshake compatible while all M2.20 formats use
    // the exact host-validated manifest below.
    if(manifest.tray.isEmpty){
      return manifest.trayFormat==LocalDulaTrayFormat.full12 &&
          manifest.trayCount==12 && manifest.trayValid;
    }
    final count=manifest.tray.values.fold(0,(sum,value)=>sum+value);
    return manifest.trayValid && count==manifest.trayCount &&
        count==manifest.trayFormat.capacity &&
        manifest.tray.entries.any((entry)=>entry.key.startsWith('being:') && entry.value>0) &&
        manifest.tray.entries.every((entry)=>knownCoinIds.contains(entry.key) && entry.value>0 && entry.value<=2) &&
        fingerprintTray(manifest.tray)==manifest.trayFingerprint;
  }

  static String fingerprintState(Map<String, Object?> state) {
    final canonical = _canonicalJsonValue(state);
    var hash = 0x811C9DC5;
    for (final unit in canonical.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  static String _canonicalJsonValue(Object? value) {
    if (value is Map) {
      final keys = value.keys.map((key) => '$key').toList()..sort();
      return '{${keys.map((key) =>
          '${jsonEncode(key)}:${_canonicalJsonValue(value[key])}').join(',')}}';
    }
    if (value is List) {
      return '[${value.map(_canonicalJsonValue).join(',')}]';
    }
    return jsonEncode(value);
  }

  Future<void> startHosting({
    required LocalDulaPlayerManifest player,
    LocalDulaMatchRules? matchRules,
    String? courtId,
    String? fixedRoomCode,
    bool enableDiscovery = true,
  }) async {
    // UI M2.21.1 always supplies the completed rules + Court. Keep the
    // lower-level session API backward-compatible for focused LAN tests and
    // protocol recovery helpers that construct a host directly.
    final resolvedRules = matchRules ?? LocalDulaMatchRules.defaults.copyWith(
      battleTrayCoinLimit: player.trayFormat.capacity,
    );
    await close();
    _closing = false;
    _reconnectSuppressed = false;
    _expectedPeerResumeToken = null;
    role = LocalDulaRole.host;
    broadcastRoom=enableDiscovery;
    final resolvedTrayFormat = LocalDulaTrayFormat.values.firstWhere(
      (value) => value.capacity == resolvedRules.battleTrayCoinLimit,
    );
    final resolvedPlayer = player.trayFormat == resolvedTrayFormat
        ? player
        : LocalDulaPlayerManifest(
            name: player.name,
            trayCount: player.trayCount,
            trayFingerprint: player.trayFingerprint,
            summoningDevice: player.summoningDevice,
            trayFormat: resolvedTrayFormat,
            tray: player.tray,
            trayValid: player.trayValid,
          );
    localPlayer = resolvedPlayer;
    selectedMatchRules = resolvedRules;
    selectedTrayFormat = resolvedTrayFormat;
    selectedCourt =
        courtId?.trim().isEmpty == false ? courtId!.trim() : null;
    // M2.21.2 freezes one immutable room contract at creation time. Discovery
    // advertises this exact Court + rules object until the room is closed.
    localCourtConfirmed=selectedCourt!=null;
    _advertisedCourt=selectedCourt;
    _advertisedTrayFormat=selectedTrayFormat;
    _advertisedLocalPlayer = resolvedPlayer;
    _advertisedMatchRules=selectedMatchRules;
    roomCode = _normalizeRoomCode(fixedRoomCode ?? _generateRoomCode());
    phase = LocalDulaPhase.hosting;
    errorMessage = null;
    notifyListeners();
    try {
      _server = await ServerSocket.bind(InternetAddress.anyIPv4, 0);
      hostPort = _server!.port;
      hostAddress = await _preferredLocalAddress();
      _serverSubscription = _server!.listen(_acceptPeer);
      if (enableDiscovery) {
        await _startDiscoveryResponder();
      }
      notifyListeners();
    } catch (error) {
      _fail('Unable to open a Local Dula room: $error');
    }
  }

  Future<void> discoverNearby({
    required LocalDulaPlayerManifest player,
  }) async {
    await close();
    _closing = false;
    _reconnectSuppressed = false;
    role = LocalDulaRole.join;
    localPlayer = player;
    phase = LocalDulaPhase.discovering;
    errorMessage = null;
    discoveredRooms.clear();
    notifyListeners();
    try {
      _discoverySocket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        0,
        reuseAddress: true,
      );
      _discoverySocket!.broadcastEnabled = true;
      _discoverySubscription = _discoverySocket!.listen((event) {
        if (event != RawSocketEvent.read) return;
        final datagram = _discoverySocket!.receive();
        if (datagram == null) return;
        _readAnnouncement(datagram);
      });
      final request = utf8.encode(jsonEncode({
        'protocol': protocolName,
        'version': protocolVersion,
        'type': 'discover',
      }));
      _discoverySocket!.send(
        request,
        InternetAddress('255.255.255.255'),
        discoveryPort,
      );
    } catch (error) {
      _fail('Unable to search the local network: $error');
    }
  }

  Future<void> joinHost({
    required LocalDulaPlayerManifest player,
    required String address,
    required int port,
    required String code,
    LocalDulaDiscoveredRoom? advertisedRoom,
  }) async {
    if (advertisedRoom?.hasVerifiedMatchContract == true &&
        !meetsMatchRequirements(
          player,
          advertisedRoom!.matchRules,
          advertisedRoom.trayFormat,
        )) {
      role = LocalDulaRole.join;
      localPlayer = player;
      phase = LocalDulaPhase.error;
      errorMessage =
          'Your Battle Tray does not satisfy this Local Dula room requirement.';
      notifyListeners();
      return;
    }
    await _closeTransport(keepIdentity: false);
    _closing = false;
    _reconnectSuppressed = false;
    _reconnecting = false;
    _reconnectAttempt = 0;
    _resumeToken = null;
    _awaitingPreservedRecovery = false;

    // A deliberate joinHost call starts a NEW Local Dula connection.
    // Clear any interrupted previous match so stale recovery cannot
    // compete with this fresh room connection.
    matchSnapshot = null;
    pendingRemoteActions.clear();
    _receivedActionIds.clear();
    _committedActionIds.clear();
    _nextLocalActionSequence = 1;
    lastSyncDecision = null;
    localRematchRequested = false;
    peerRematchRequested = false;
    rematchDeclined = false;
    _authoritativeRematchStarting = false;
    localCourtRuntimeReady = false;
    peerCourtRuntimeReady = false;
    battleStartAuthorized = false;
    authoritativeTurnSeconds = 180;
    authoritativeTurnSequence = 0;
    _syncRestoredTimer?.cancel();
    _syncRestoredTimer = null;
    _syncIntegrityState = LocalDulaSyncIntegrityState.synced;
    _lastVerifiedFingerprint = null;
    role = LocalDulaRole.join;
    _requestedAdvertisedCourt=advertisedRoom?.courtId;
    _requestedAdvertisedTrayFormat=advertisedRoom?.trayFormat;
    _requestedAdvertisedRulesFingerprint=advertisedRoom?.hasVerifiedMatchContract == true
        ? advertisedRoom!.contractFingerprint
        : null;
    localPlayer = player;
    roomCode = _normalizeRoomCode(code);
    hostAddress = address.trim();
    hostPort = port;
    phase = LocalDulaPhase.connecting;
    errorMessage = null;
    notifyListeners();
    try {
      _socket = await Socket.connect(
        hostAddress,
        hostPort!,
        timeout: const Duration(seconds: 6),
      );
      _listenToSocket(_socket!);
      _sendHello();
      _armHandshakeTimeout(_socket!);
    } catch (error) {
      errorMessage = 'Could not connect yet. Retrying on local Wi-Fi.';
      _scheduleReconnect();
    }
  }

  /// Re-enters an interrupted match with the identity issued by its host.
  ///
  /// Unlike [joinHost], this deliberately keeps the resume token, last
  /// authoritative snapshot, room identity, and known revision.
  Future<void> rejoinPreservedMatch() async {
    if (!canRejoinPreservedMatch) return;
    await _closeTransport(keepIdentity: true);
    _closing = false;
    _reconnectSuppressed = false;
    _reconnecting = true;
    _reconnectAttempt = 0;
    _awaitingPreservedRecovery = true;
    phase = LocalDulaPhase.connecting;
    errorMessage = null;
    notifyListeners();
    await _attemptReconnect();
  }

  /// Explicitly releases an interrupted match so a fresh room may be joined.
  Future<void> abandonPreservedMatch() async {
    await close();
    notifyListeners();
  }

  /// Intentionally closes a Maya-hosted room and tells Diego not to reconnect.
  Future<void> endHostedDula() async {
    if (role != LocalDulaRole.host) return;
    _closing = true;
    _reconnectSuppressed = true;
    final socket = _socket;
    if (socket != null) {
      try {
        socket.write('${jsonEncode(<String, Object?>{
          'type': 'hostEndedDula',
        })}\n');
        await socket.flush();
      } catch (_) {
        // The room is still closed locally if Diego already lost transport.
      }
    }
    await close();
    notifyListeners();
  }

  void proposeCourt(String courtId) {
    if (role != LocalDulaRole.host || matchStarted ||
        (peerPlayer==null && isReconnecting)){
      return;
    }
    selectedCourt = courtId;
    localCourtConfirmed = true;
    peerCourtConfirmed = false;
    // The proposal itself resets both sides. Avoid a separate ready=false
    // envelope racing the replacement Court agreement on slower devices.
    _clearReadiness(send: false);
    if(isConnected)_send({'type': 'courtProposal', 'court': courtId});
    _scheduleAdvertisementUpdate();
    notifyListeners();
  }

  void proposeTrayFormat(LocalDulaTrayFormat format){
    if(role!=LocalDulaRole.host || matchStarted)return;
    selectedTrayFormat=format;
    _clearReadiness(send:false);
    _send({'type':'trayFormatProposal','trayFormat':format.name});
    _scheduleAdvertisementUpdate();
    notifyListeners();
  }

  void updateLocalPlayer(LocalDulaPlayerManifest player){
    if(matchStarted)return;
    localPlayer=player;
    _clearReadiness(send:false);
    _send({'type':'playerManifest','player':player.toJson()});
    if(role==LocalDulaRole.host)_scheduleAdvertisementUpdate();
    notifyListeners();
  }

  void _scheduleAdvertisementUpdate(){
    if(role!=LocalDulaRole.host || peerPlayer!=null)return;
    _advertisementTimer?.cancel();
    _advertisementTimer=Timer(const Duration(seconds:10),(){
      _advertisedCourt=selectedCourt;
      _advertisedTrayFormat=selectedTrayFormat;
      _advertisedLocalPlayer=localPlayer;
    });
  }

  void resetReadyForTrayEditor(){
    if(matchStarted)return;
    _clearReadiness(send:true);
    if(isConnected)_send({'type':'readyReset'});
    notifyListeners();
  }

  Future<void> setBroadcastRoom(bool value)async{
    if(role!=LocalDulaRole.host || broadcastRoom==value)return;
    broadcastRoom=value;
    await _discoverySubscription?.cancel();
    _discoverySubscription=null;
    _discoverySocket?.close();
    _discoverySocket=null;
    if(value && _server!=null)await _startDiscoveryResponder();
    notifyListeners();
  }

  void confirmCourt() {
    if (role != LocalDulaRole.join || !isConnected || selectedCourt == null) {
      return;
    }
    localCourtConfirmed = true;
    _send({'type': 'courtConfirm', 'court': selectedCourt});
    notifyListeners();
  }

  void setReady(bool value) {
    if (!isConnected || !courtAgreement || !trayCompatible) return;
    localReady = value;
    _send({'type': 'ready', 'value': value});
    notifyListeners();
  }

  LocalDulaMatchRules? _rulesFromAuthoritativeState(Map<String, Object?> state) {
    final rawRules = state['matchRules'];
    if (rawRules is! Map) return null;
    final rules = LocalDulaMatchRules.tryFromJson(rawRules);
    if (rules == null || state['rulesFingerprint'] != rules.fingerprint) return null;
    return rules;
  }

  void _restoreSelectedMatchRulesFromState(Map<String, Object?> state) {
    final rules = _rulesFromAuthoritativeState(state);
    if (rules == null) return;
    selectedMatchRules = rules;
    final rawFormat = state['trayFormat'] as String?;
    if (rawFormat != null) {
      final format = LocalDulaTrayFormat.values.firstWhere(
        (value) => value.name == rawFormat,
        orElse: () => selectedTrayFormat,
      );
      if (format.capacity == rules.battleTrayCoinLimit) {
        selectedTrayFormat = format;
      }
    }
  }

  void beginAuthoritativeMatch(Map<String, Object?> initialState) {
    if (role != LocalDulaRole.host || !canBegin || matchStarted) return;
    _battleStartDelayTimer?.cancel();
    _advertisementTimer?.cancel();
    _advertisementTimer=null;
    _battleStartDelayTimer = null;
    final frozenState = <String, Object?>{
      ...initialState,
      'matchRules': selectedMatchRules.toJson(),
      'rulesFingerprint': selectedMatchRules.fingerprint,
    };
    matchSnapshot = LocalDulaAuthoritativeSnapshot(
      revision: 0,
      state: frozenState,
    );
    localCourtRuntimeReady = false;
    peerCourtRuntimeReady = false;
    battleStartAuthorized = false;
    authoritativeTurnSeconds = frozenState['turnSeconds'] as int? ?? 180;
    authoritativeTurnSequence = 0;
    _lastVerifiedFingerprint = fingerprintState(frozenState);
    _syncIntegrityState = LocalDulaSyncIntegrityState.synced;
    _sendMatchSnapshot();
    notifyListeners();
  }

  bool requestRematch() {
    if (!canRequestRematch || localRematchRequested) return false;
    localRematchRequested = true;
    rematchDeclined = false;
    _send(<String, Object?>{
      'type': 'rematchRequest',
      'matchNumber': matchNumber,
      'completedRevision': matchRevision,
      'completedFingerprint': fingerprintState(matchSnapshot!.state),
    });
    notifyListeners();
    return true;
  }

  bool respondToRematch(bool accept) {
    if (!canRequestRematch || !peerRematchRequested) return false;
    _send(<String, Object?>{
      'type': 'rematchResponse',
      'matchNumber': matchNumber,
      'completedRevision': matchRevision,
      'accept': accept,
    });
    if (accept) {
      localRematchRequested = true;
      rematchDeclined = false;
    } else {
      localRematchRequested = false;
      peerRematchRequested = false;
      rematchDeclined = true;
    }
    notifyListeners();
    return true;
  }

  bool beginAuthoritativeRematch(Map<String, Object?> initialState) {
    if (!canHostBeginRematch) return false;
    _authoritativeRematchStarting = true;
    final current = matchSnapshot!;
    final preservedRules = _rulesFromAuthoritativeState(current.state) ?? selectedMatchRules;
    selectedMatchRules = preservedRules;
    final nextState = <String, Object?>{
      ...initialState,
      'matchRules': preservedRules.toJson(),
      'rulesFingerprint': preservedRules.fingerprint,
      'matchNumber': matchNumber + 1,
    };
    matchSnapshot = LocalDulaAuthoritativeSnapshot(
      revision: current.revision + 1,
      state: nextState,
      committedActionId: 'rematch-${matchNumber + 1}',
    );
    localCourtRuntimeReady = false;
    peerCourtRuntimeReady = false;
    battleStartAuthorized = false;
    authoritativeTurnSeconds = nextState['turnSeconds'] as int? ?? 180;
    authoritativeTurnSequence = 0;
    pendingRemoteActions.clear();
    _receivedActionIds.clear();
    _committedActionIds.clear();
    localRematchRequested = false;
    peerRematchRequested = false;
    rematchDeclined = false;
    _lastVerifiedFingerprint = fingerprintState(nextState);
    _syncIntegrityState = LocalDulaSyncIntegrityState.synced;
    _sendMatchSnapshot();
    _authoritativeRematchStarting = false;
    notifyListeners();
    return true;
  }

  void markCourtRuntimeReady() {
    if (!isConnected || !matchStarted || localCourtRuntimeReady) return;
    localCourtRuntimeReady = true;
    _send(<String, Object?>{
      'type': 'courtRuntimeReady',
      'matchNumber': matchNumber,
    });
    _authorizeBattleStartIfReady();
    notifyListeners();
  }

  void _authorizeBattleStartIfReady() {
    if (role != LocalDulaRole.host || battleStartAuthorized ||
        !localCourtRuntimeReady || !peerCourtRuntimeReady) {
      return;
    }
    if (_battleStartDelayTimer != null) return;
    _battleStartDelayTimer = Timer(battleIntroDuration, () {
      _battleStartDelayTimer = null;
      if (role != LocalDulaRole.host || !isConnected ||
          battleStartAuthorized || !localCourtRuntimeReady ||
          !peerCourtRuntimeReady) {
        return;
      }
      battleStartAuthorized = true;
      authoritativeTurnSeconds =
          matchSnapshot?.state['turnSeconds'] as int? ?? 180;
      _send(<String, Object?>{
        'type': 'courtBattleStart',
        'matchNumber': matchNumber,
        'seconds': authoritativeTurnSeconds,
        'turnSequence': authoritativeTurnSequence,
      });
      notifyListeners();
    });
  }

  void publishClockSync({required int seconds, required int turnSequence}) {
    if (role != LocalDulaRole.host || !isConnected ||
        !battleStartAuthorized) {
      return;
    }
    authoritativeTurnSeconds = seconds;
    authoritativeTurnSequence = turnSequence;
    _send(<String, Object?>{
      'type': 'courtClockSync',
      'matchNumber': matchNumber,
      'seconds': seconds,
      'turnSequence': turnSequence,
    });
  }

  LocalDulaSyncAction? submitMatchAction(
    LocalDulaSyncActionKind kind, {
    Map<String, Object?> payload = const <String, Object?>{},
  }) {
    final current = matchSnapshot;
    if (!canSubmitMatchActions || current == null) {
      return null;
    }
    final action = LocalDulaSyncAction(
      actionId:
          '$localMatchPlayerId-${current.revision}-${_nextLocalActionSequence++}',
      playerId: localMatchPlayerId,
      expectedRevision: current.revision,
      kind: kind,
      payload: payload,
    );
    if (!isLocalDulaActionAuthorized(current.state, action)) return null;
    if (role == LocalDulaRole.host) {
      pendingRemoteActions.add(action);
      notifyListeners();
    } else {
      _send(<String, Object?>{
        'type': 'matchActionIntent',
        'syncVersion': matchSyncVersion,
        'expectedFingerprint': fingerprintState(current.state),
        'action': action.toJson(),
      });
      _syncRestoredTimer?.cancel();
      _syncIntegrityState = LocalDulaSyncIntegrityState.checking;
      notifyListeners();
    }
    return action;
  }

  LocalDulaSyncAction? submitAuthoritativeTurnTimeout() {
    final current = matchSnapshot;
    if (role != LocalDulaRole.host || !canSubmitMatchActions ||
        current == null) {
      return null;
    }
    final activePlayerId = current.state['currentPlayerId'] as String?;
    if (activePlayerId == null) return null;
    final action = LocalDulaSyncAction(
      actionId:
          'timeout-$activePlayerId-${current.revision}-$authoritativeTurnSequence',
      playerId: activePlayerId,
      expectedRevision: current.revision,
      kind: LocalDulaSyncActionKind.pass,
      payload: const <String, Object?>{'timedOut': true},
    );
    if (!isLocalDulaActionAuthorized(current.state, action)) return null;
    pendingRemoteActions.add(action);
    notifyListeners();
    return action;
  }

  LocalDulaSyncAction? takePendingRemoteAction() {
    if (role != LocalDulaRole.host || pendingRemoteActions.isEmpty) return null;
    return pendingRemoteActions.removeAt(0);
  }

  LocalDulaSyncDecision? commitNextPendingAction(
    LocalDulaAuthoritativeReducer reducer,
  ) {
    if (role != LocalDulaRole.host || !isConnected || !matchStarted) {
      return null;
    }
    final action = takePendingRemoteAction();
    if (action == null) return null;
    final current = matchSnapshot!;
    LocalDulaSyncDecision reject(
      LocalDulaSyncDecisionType type,
      String message,
    ) {
      final decision = LocalDulaSyncDecision(type, message);
      lastSyncDecision = decision;
      _sendMatchSnapshot(recovery: true);
      notifyListeners();
      return decision;
    }

    if (_committedActionIds.contains(action.actionId)) {
      return reject(
        LocalDulaSyncDecisionType.duplicate,
        'Duplicate action ignored.',
      );
    }
    if (action.expectedRevision != current.revision) {
      return reject(
        LocalDulaSyncDecisionType.staleRevision,
        'Action was based on an old Court state.',
      );
    }
    if (!isLocalDulaActionAuthorized(current.state, action)) {
      return reject(
        LocalDulaSyncDecisionType.wrongPlayer,
        'Only the active player may act.',
      );
    }
    final reducerState = Map<String, Object?>.from(current.state)
      ..['turnSeconds'] = authoritativeTurnSeconds;
    final previousPlayerId = current.state['currentPlayerId'] as String?;
    final next = reducer(reducerState, action);
    if (next == null) {
      return reject(
        LocalDulaSyncDecisionType.illegal,
        'The host rejected an illegal action.',
      );
    }
    _committedActionIds.add(action.actionId);
    final nextSeconds = next['turnSeconds'];
    if (nextSeconds is int) authoritativeTurnSeconds = nextSeconds;
    if (next['currentPlayerId'] != previousPlayerId) {
      authoritativeTurnSequence++;
    }
    matchSnapshot = LocalDulaAuthoritativeSnapshot(
      revision: current.revision + 1,
      state: next,
      committedActionId: action.actionId,
    );
    _lastVerifiedFingerprint = fingerprintState(next);
    final decision = LocalDulaSyncDecision(
      LocalDulaSyncDecisionType.accepted,
      'Action committed by host.',
      snapshot: matchSnapshot,
    );
    lastSyncDecision = decision;
    _sendMatchSnapshot();
    notifyListeners();
    return decision;
  }

  void publishAuthoritativeSnapshot(
    Map<String, Object?> state, {
    String? committedActionId,
  }) {
    if (role != LocalDulaRole.host || !isConnected || !matchStarted) return;
    matchSnapshot = LocalDulaAuthoritativeSnapshot(
      revision: matchSnapshot!.revision + 1,
      state: state,
      committedActionId: committedActionId,
    );
    _lastVerifiedFingerprint = fingerprintState(state);
    _sendMatchSnapshot();
    notifyListeners();
  }

  void requestMatchRecovery() {
    if (role == LocalDulaRole.join && isConnected) {
      _syncRestoredTimer?.cancel();
      _syncIntegrityState = LocalDulaSyncIntegrityState.recovering;
      _send(<String, Object?>{
        'type': 'matchSnapshotRequest',
        'syncVersion': matchSyncVersion,
        'knownRevision': matchRevision,
        if (matchSnapshot != null)
          'knownFingerprint': fingerprintState(matchSnapshot!.state),
      });
      notifyListeners();
    }
  }

  void requestPreservedMatchRecovery() {
    if (!hasPreservedMatch || !isConnected) return;
    _awaitingPreservedRecovery = true;
    requestMatchRecovery();
  }

  Future<void> close() async {
    _closing = true;
    _reconnectSuppressed = true;
    _battleStartDelayTimer?.cancel();
    _battleStartDelayTimer = null;
    await _closeTransport(keepIdentity: false);
    role = null;
    phase = LocalDulaPhase.idle;
    localPlayer = null;
    peerPlayer = null;
    roomCode = null;
    selectedCourt = null;
    selectedTrayFormat=LocalDulaTrayFormat.quick5;
    selectedMatchRules=LocalDulaMatchRules.defaults;
    _advertisedCourt=null;
    _advertisedTrayFormat=LocalDulaTrayFormat.quick5;
    _advertisedLocalPlayer=null;
    _advertisedMatchRules=LocalDulaMatchRules.defaults;
    _requestedAdvertisedCourt=null;
    _requestedAdvertisedTrayFormat=null;
    _requestedAdvertisedRulesFingerprint=null;
    broadcastRoom=true;
    hostAddress = null;
    hostPort = null;
    localCourtConfirmed = false;
    peerCourtConfirmed = false;
    localReady = false;
    peerReady = false;
    localRematchRequested = false;
    peerRematchRequested = false;
    rematchDeclined = false;
    _authoritativeRematchStarting = false;
    localCourtRuntimeReady = false;
    peerCourtRuntimeReady = false;
    battleStartAuthorized = false;
    authoritativeTurnSeconds = 180;
    authoritativeTurnSequence = 0;
    errorMessage = null;
    discoveredRooms.clear();
    matchSnapshot = null;
    pendingRemoteActions.clear();
    _receivedActionIds.clear();
    _committedActionIds.clear();
    _nextLocalActionSequence = 1;
    lastSyncDecision = null;
    _resumeToken = null;
    _expectedPeerResumeToken = null;
    _awaitingPreservedRecovery = false;
    _syncRestoredTimer?.cancel();
    _syncRestoredTimer = null;
    _syncIntegrityState = LocalDulaSyncIntegrityState.synced;
    _lastVerifiedFingerprint = null;
    _reconnecting = false;
    _reconnectAttempt = 0;
  }

  Future<void> _startDiscoveryResponder() async {
    _discoverySocket = await RawDatagramSocket.bind(
      InternetAddress.anyIPv4,
      discoveryPort,
      reuseAddress: true,
    );
    _discoverySocket!.broadcastEnabled = true;
    _discoverySubscription = _discoverySocket!.listen((event) {
      if (event != RawSocketEvent.read) return;
      final datagram = _discoverySocket!.receive();
      if (datagram == null) return;
      try {
        final message = Map<String, dynamic>.from(
          jsonDecode(utf8.decode(datagram.data)) as Map,
        );
        if (message['protocol'] != protocolName ||
            message['type'] != 'discover') {
          return;
        }
final response = utf8.encode(jsonEncode({
          'protocol': protocolName,
          'version': protocolVersion,
          'type': 'announce',
          'roomCode': roomCode,
          'port': hostPort,
          'hostName': localPlayer?.name ?? 'HOST',
          'court':_advertisedCourt,
          'trayFormat': LocalDulaTrayFormat.values.firstWhere(
            (value) =>
                value.capacity == _advertisedMatchRules.battleTrayCoinLimit,
          ).name,
        }));
        _discoverySocket!.send(
          response,
          datagram.address,
          datagram.port,
        );
      } catch (_) {}
    });
  }

    LocalDulaTrayFormat? _parseAdvertisedTrayFormat(Object? rawValue) {
    if (rawValue == null) {
      // Protocol-v1 legacy rooms may omit trayFormat. Preserve the original
      // Quick 5 fallback only for an actually missing field.
      return LocalDulaTrayFormat.quick5;
    }

    final normalized = rawValue
        .toString()
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[\s_-]+'), '');

    switch (normalized) {
      case 'quick5':
      case '5':
        return LocalDulaTrayFormat.quick5;
      case 'standard8':
      case '8':
        return LocalDulaTrayFormat.standard8;
      case 'full12':
      case '12':
        return LocalDulaTrayFormat.full12;
      default:
        return null;
    }
  }
void _readAnnouncement(Datagram datagram) {
    try {
      final message = Map<String, dynamic>.from(
        jsonDecode(utf8.decode(datagram.data)) as Map,
      );
      if (message['protocol'] != protocolName ||
          message['version'] != protocolVersion ||
          message['type'] != 'announce') {
        return;
      }
final rawTrayFormat = message['trayFormat'];
      final parsedTrayFormat = _parseAdvertisedTrayFormat(rawTrayFormat);
      if (parsedTrayFormat == null) return;

      final fallbackRules = LocalDulaMatchRules.defaults.copyWith(
        battleTrayCoinLimit: parsedTrayFormat.capacity,
      );

      final room = LocalDulaDiscoveredRoom(
        address: datagram.address.address,
        port: message['port'] as int,
        roomCode: message['roomCode'] as String,
        hostName: message['hostName'] as String? ?? 'HOST',
        courtId:message['court'] as String?,
        trayFormat: parsedTrayFormat,
        matchRules: fallbackRules,
      );
discoveredRooms.removeWhere((entry) => entry.identity == room.identity);
      discoveredRooms.add(room);
      notifyListeners();
    } catch (_) {}
  }

  void _acceptPeer(Socket socket) {
    if (_socket != null) {
      socket.write('${jsonEncode({'type': 'error', 'code': 'roomFull'})}\n');
      socket.destroy();
      return;
    }
    _socket = socket;
    _listenToSocket(socket);
  }

  void _listenToSocket(Socket socket) {
    final generation = ++_socketGeneration;
    _lastInboundAt = DateTime.now();
    _messageSubscription = socket
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(
      (line) {
        if (generation != _socketGeneration || !identical(socket, _socket)) {
          return;
        }
        _lastInboundAt = DateTime.now();
        _handleLine(line);
      },
      onDone: () => _handleTransportLoss(socket, generation),
      onError: (Object error) =>
          _handleTransportLoss(socket, generation, error: error),
      cancelOnError: true,
    );
  }

  void _handleLine(String line) {
    try {
      final message = Map<String, dynamic>.from(jsonDecode(line) as Map);
      switch (message['type']) {
        case 'ping':
          _handleIntegrityProbe(message);
          _send(<String, Object?>{
            'type': 'pong',
            'revision': matchRevision,
            if (matchSnapshot != null)
              'stateFingerprint': fingerprintState(matchSnapshot!.state),
          });
          break;
        case 'pong':
          _handleIntegrityProbe(message);
          break;
        case 'hello':
          _handleHello(message);
          break;
        case 'helloAck':
          _handleHelloAck(message);
          break;
        case 'courtProposal':
          _handleCourtProposal(message);
          break;
        case 'trayFormatProposal':
          if(role==LocalDulaRole.join){
            selectedTrayFormat=LocalDulaTrayFormat.values.firstWhere(
              (value)=>value.name==message['trayFormat'],
              orElse:()=>LocalDulaTrayFormat.quick5,
            );
            _clearReadiness(send:false);
            notifyListeners();
          }
          break;
        case 'playerManifest':
          peerPlayer=LocalDulaPlayerManifest.fromJson(
            Map<String,dynamic>.from(message['player'] as Map),
          );
          _clearReadiness(send:false);
          notifyListeners();
          break;
        case 'courtConfirm':
          _handleCourtConfirm(message);
          break;
        case 'courtConfirmed':
          _handleCourtConfirmed(message);
          break;
        case 'ready':
          peerReady = message['value'] as bool? ?? false;
          notifyListeners();
          break;
        case 'readyReset':
          localReady=false;
          peerReady=false;
          notifyListeners();
          break;
        case 'courtRuntimeReady':
          if (message['matchNumber'] != matchNumber) break;
          peerCourtRuntimeReady = true;
          _authorizeBattleStartIfReady();
          notifyListeners();
          break;
        case 'courtBattleStart':
          if (role == LocalDulaRole.join &&
              message['matchNumber'] == matchNumber) {
            battleStartAuthorized = true;
            authoritativeTurnSeconds = message['seconds'] as int? ?? 180;
            authoritativeTurnSequence =
                message['turnSequence'] as int? ?? 0;
            notifyListeners();
          }
          break;
        case 'courtClockSync':
          if (role == LocalDulaRole.join &&
              message['matchNumber'] == matchNumber) {
            final sequence = message['turnSequence'] as int?;
            final seconds = message['seconds'] as int?;
            if (sequence != null && seconds != null &&
                sequence >= authoritativeTurnSequence) {
              authoritativeTurnSequence = sequence;
              authoritativeTurnSeconds = seconds.clamp(0, 180).toInt();
              notifyListeners();
            }
          }
          break;
        case 'matchSnapshot':
          _handleMatchSnapshot(message);
          break;
        case 'matchSnapshotAck':
          _handleMatchSnapshotAck(message);
          break;
        case 'matchActionIntent':
          _handleMatchActionIntent(message);
          break;
        case 'rematchRequest':
          _handleRematchRequest(message);
          break;
        case 'rematchResponse':
          _handleRematchResponse(message);
          break;
        case 'matchSnapshotRequest':
          if (message['syncVersion'] != matchSyncVersion) {
            throw const FormatException(
              'Incompatible Local Dula sync version.',
            );
          }
          if (role == LocalDulaRole.host && matchStarted) {
            _sendMatchSnapshot(recovery: true);
          }
          break;
        case 'hostEndedDula':
          unawaited(_handleHostEndedDula());
          break;
        case 'error':
          _handleRemoteError(message['code'] as String? ?? 'unknown');
          break;
      }
    } catch (error) {
      _fail('Invalid Local Dula message: $error');
    }
  }

  void _handleHello(Map<String, dynamic> message) {
    if (role != LocalDulaRole.host) return;
    if (message['protocol'] != protocolName ||
        message['version'] != protocolVersion) {
      _rejectPeer('incompatible');
      return;
    }
    if (_normalizeRoomCode(message['roomCode'] as String? ?? '') != roomCode) {
      _rejectPeer('wrongCode');
      return;
    }
    final requestedFormat = message['advertisedTrayFormat'] as String?;
    final requestedCourt = message['advertisedCourt'] as String?;
    final requestedRulesFingerprint =
        message['advertisedRulesFingerprint'] as String?;
    final requestedAdvertisedContract = requestedRulesFingerprint != null;
    if (!matchStarted && requestedAdvertisedContract) {
      final contractMatches = requestedFormat == _advertisedTrayFormat.name &&
          requestedCourt == _advertisedCourt &&
          requestedRulesFingerprint == _advertisedMatchRules.fingerprint;
      if (!contractMatches) {
        _rejectPeer('roomContractChanged');
        return;
      }
      selectedTrayFormat = _advertisedTrayFormat;
      selectedCourt = _advertisedCourt;
      selectedMatchRules = _advertisedMatchRules;
      if (_advertisedLocalPlayer != null) localPlayer = _advertisedLocalPlayer;
    }
    final incomingResumeToken = message['resumeToken'] as String?;
    if (matchStarted &&
        _expectedPeerResumeToken != null &&
        incomingResumeToken != _expectedPeerResumeToken) {
      _rejectPeer('resumeDenied');
      return;
    }
    _expectedPeerResumeToken ??= _generateResumeToken();
    final incomingPlayer = LocalDulaPlayerManifest.fromJson(
      Map<String, dynamic>.from(message['player'] as Map),
    );
    if (!matchStarted &&
        !meetsMatchRequirements(
          incomingPlayer,
          _advertisedMatchRules,
          _advertisedTrayFormat,
        )) {
      _rejectPeer('trayRequirementsNotMet');
      return;
    }
    peerPlayer = incomingPlayer;
    phase = LocalDulaPhase.connected;
    _handshakeTimer?.cancel();
    _handshakeTimer = null;
    errorMessage = null;
    _reconnecting = false;
    _reconnectAttempt = 0;
    _syncIntegrityState = matchStarted
        ? LocalDulaSyncIntegrityState.checking
        : LocalDulaSyncIntegrityState.synced;
    _startHeartbeat();
    _send({
      'type': 'helloAck',
      'protocol': protocolName,
      'version': protocolVersion,
      'roomCode': roomCode,
      'player': localPlayer!.toJson(),
      'resumeToken': _expectedPeerResumeToken,
      'resuming': matchStarted,
      if (selectedCourt != null) 'court': selectedCourt,
      'trayFormat':selectedTrayFormat.name,
      'matchRules':selectedMatchRules.toJson(),
      'rulesFingerprint':selectedMatchRules.fingerprint,
    });
    if (matchStarted) {
      _sendMatchSnapshot(recovery: true);
      _authorizeBattleStartIfReady();
    }
    notifyListeners();
  }

  void _handleHelloAck(Map<String, dynamic> message) {
    if (role != LocalDulaRole.join) return;
    if (message['protocol'] != protocolName ||
        message['version'] != protocolVersion) {
      phase = LocalDulaPhase.incompatible;
      _reconnectSuppressed = true;
      notifyListeners();
      return;
    }
    final resumingMatch = matchSnapshot != null;
    peerPlayer = LocalDulaPlayerManifest.fromJson(
      Map<String, dynamic>.from(message['player'] as Map),
    );
    _resumeToken = message['resumeToken'] as String? ?? _resumeToken;
    if (!resumingMatch) {
      selectedCourt = message['court'] as String?;
      final rawTrayFormat = message['trayFormat'] as String?;
      selectedTrayFormat = rawTrayFormat == null
          ? (localPlayer?.trayFormat ?? selectedTrayFormat)
          : LocalDulaTrayFormat.values.firstWhere(
              (value) => value.name == rawTrayFormat,
              orElse: () => localPlayer?.trayFormat ?? selectedTrayFormat,
            );

      final rawRules = message['matchRules'];
      final incomingRules = rawRules is Map
          ? LocalDulaMatchRules.tryFromJson(rawRules)
          : null;
      final incomingFingerprint = message['rulesFingerprint'] as String?;
      final requiresAdvertisedContract =
          _requestedAdvertisedRulesFingerprint != null;

      // A room selected through discovery is immutable: the handshake must
      // repeat exactly the contract Diego selected. Manual/legacy low-level
      // connections have no advertised fingerprint, so they remain compatible
      // with older protocol fixtures that pre-date M2.21.2. Production hosts
      // still send the full contract and it is validated whenever present.
      if (requiresAdvertisedContract) {
        final advertisedContractMatches = incomingRules != null &&
            incomingFingerprint == incomingRules.fingerprint &&
            incomingFingerprint == _requestedAdvertisedRulesFingerprint &&
            (_requestedAdvertisedTrayFormat == null ||
                selectedTrayFormat == _requestedAdvertisedTrayFormat) &&
            (_requestedAdvertisedCourt == null ||
                selectedCourt == _requestedAdvertisedCourt) &&
            selectedTrayFormat.capacity ==
                incomingRules.battleTrayCoinLimit;
        if (!advertisedContractMatches) {
          phase = LocalDulaPhase.incompatible;
          _reconnectSuppressed = true;
          errorMessage =
              'The Local Dula room contract changed before connection.';
          notifyListeners();
          return;
        }
        selectedMatchRules = incomingRules;
      } else if (rawRules != null || incomingFingerprint != null) {
        final suppliedContractValid = incomingRules != null &&
            incomingFingerprint == incomingRules.fingerprint &&
            selectedTrayFormat.capacity ==
                incomingRules.battleTrayCoinLimit;
        if (!suppliedContractValid) {
          phase = LocalDulaPhase.incompatible;
          _reconnectSuppressed = true;
          errorMessage =
              'The host supplied an invalid Local Dula match contract.';
          notifyListeners();
          return;
        }
        selectedMatchRules = incomingRules;
      } else {
        selectedMatchRules = LocalDulaMatchRules.defaults.copyWith(
          battleTrayCoinLimit: selectedTrayFormat.capacity,
        );
      }
      localCourtConfirmed = false;
      peerCourtConfirmed = selectedCourt != null;
    }
    phase = LocalDulaPhase.connected;
    _handshakeTimer?.cancel();
    _handshakeTimer = null;
    errorMessage = null;
    _reconnecting = false;
    _reconnectAttempt = 0;
    _syncIntegrityState = resumingMatch
        ? LocalDulaSyncIntegrityState.checking
        : LocalDulaSyncIntegrityState.synced;
    _startHeartbeat();
    if (resumingMatch || (message['resuming'] as bool? ?? false)) {
      requestMatchRecovery();
      if (localCourtRuntimeReady && !battleStartAuthorized) {
        _send(<String, Object?>{
          'type': 'courtRuntimeReady',
          'matchNumber': matchNumber,
        });
      }
    }
    notifyListeners();
  }

  void _handleCourtProposal(Map<String, dynamic> message) {
    if (role != LocalDulaRole.join) return;
    selectedCourt = message['court'] as String;
    localCourtConfirmed = false;
    peerCourtConfirmed = true;
    _clearReadiness(send: false);
    notifyListeners();
  }

  void _handleCourtConfirm(Map<String, dynamic> message) {
    if (role != LocalDulaRole.host || message['court'] != selectedCourt) return;
    peerCourtConfirmed = true;
    _send({'type': 'courtConfirmed', 'court': selectedCourt});
    notifyListeners();
  }

  void _handleCourtConfirmed(Map<String, dynamic> message) {
    if (role != LocalDulaRole.join || message['court'] != selectedCourt) return;
    peerCourtConfirmed = true;
    notifyListeners();
  }

  void _handleRemoteError(String code) {
    if (code == 'roomFull' && isReconnecting) {
      final socket = _socket;
      if (socket != null) {
        unawaited(_handleTransportLoss(socket, _socketGeneration));
      }
      return;
    }
    errorMessage = switch (code) {
      'wrongCode' => 'The room code does not match this host.',
      'roomFull' => 'That Local Dula room already has two players.',
      'incompatible' => 'The two devices use incompatible Local Dula versions.',
      'resumeDenied' => 'This device cannot resume the preserved Local Dula match.',
      'trayRequirementsNotMet' =>
        'Your Battle Tray does not satisfy this Local Dula room requirement.',
      'roomContractChanged' =>
        'The Local Dula room contract changed before connection.',
      _ => 'The host rejected the Local Dula connection.',
    };
    phase = code == 'incompatible'
        ? LocalDulaPhase.incompatible
        : LocalDulaPhase.error;
    _reconnectSuppressed = true;
    _reconnecting = false;
    _heartbeatTimer?.cancel();
    _handshakeTimer?.cancel();
    _reconnectTimer?.cancel();
    notifyListeners();
  }

  Future<void> _handleHostEndedDula() async {
    if (role != LocalDulaRole.join) return;
    await close();
    _closing = false;
    _reconnectSuppressed = true;
    role = LocalDulaRole.join;
    phase = LocalDulaPhase.disconnected;
    errorMessage = 'HOST ENDED THIS DULA. The previous match cannot be '
        'resumed. Join another room or create a new one.';
    notifyListeners();
  }

  void _handleMatchSnapshot(Map<String, dynamic> message) {
    if (role != LocalDulaRole.join) return;
    if (message['syncVersion'] != matchSyncVersion) {
      throw const FormatException('Incompatible Local Dula sync version.');
    }
    final incoming = LocalDulaAuthoritativeSnapshot.fromJson(
      Map<String, dynamic>.from(message['snapshot'] as Map),
    );
    final recovery = message['recovery'] as bool? ?? false;
    final claimedFingerprint = message['stateFingerprint'] as String?;
    final incomingFingerprint = fingerprintState(incoming.state);
    if (claimedFingerprint != null &&
        claimedFingerprint != incomingFingerprint) {
      requestMatchRecovery();
      return;
    }
    final current = matchSnapshot;
    final currentMatchNumber = matchNumber;
    if (!recovery && current != null) {
      final currentFingerprint = fingerprintState(current.state);
      if (incoming.revision < current.revision) {
        _sendMatchSnapshotAck(current.revision, currentFingerprint);
        return;
      }
      if (incoming.revision == current.revision) {
        if (incomingFingerprint != currentFingerprint) {
          requestMatchRecovery();
        } else {
          _sendMatchSnapshotAck(current.revision, currentFingerprint);
        }
        return;
      }
      if (incoming.revision > current.revision + 1) {
        requestMatchRecovery();
        return;
      }
    }
    matchSnapshot = incoming;
    _restoreSelectedMatchRulesFromState(incoming.state);
    final incomingMatchNumber =
        incoming.state['matchNumber'] as int? ?? currentMatchNumber;
    if (incomingMatchNumber > currentMatchNumber) {
      localCourtRuntimeReady = false;
      peerCourtRuntimeReady = false;
      battleStartAuthorized = false;
      authoritativeTurnSequence = 0;
      localRematchRequested = false;
      peerRematchRequested = false;
      rematchDeclined = false;
      _authoritativeRematchStarting = false;
    }
    final snapshotSeconds = incoming.state['turnSeconds'];
    if (snapshotSeconds is int) authoritativeTurnSeconds = snapshotSeconds;
    _lastVerifiedFingerprint = incomingFingerprint;
    if (recovery) _awaitingPreservedRecovery = false;
    _sendMatchSnapshotAck(incoming.revision, incomingFingerprint);
    _markSyncRestored();
  }

  void _handleMatchSnapshotAck(Map<String, dynamic> message) {
    if (role != LocalDulaRole.host || !matchStarted) return;
    if (message['syncVersion'] != matchSyncVersion) {
      throw const FormatException('Incompatible Local Dula sync version.');
    }
    final revision = message['revision'] as int?;
    final fingerprint = message['stateFingerprint'] as String?;
    final currentFingerprint = fingerprintState(matchSnapshot!.state);
    if (revision == matchRevision && fingerprint == currentFingerprint) {
      _lastVerifiedFingerprint = currentFingerprint;
      _markSyncRestored();
      return;
    }
    _syncIntegrityState = LocalDulaSyncIntegrityState.recovering;
    _sendMatchSnapshot(recovery: true);
    notifyListeners();
  }

  void _handleMatchActionIntent(Map<String, dynamic> message) {
    if (role != LocalDulaRole.host || !matchStarted) return;
    if (message['syncVersion'] != matchSyncVersion) {
      throw const FormatException('Incompatible Local Dula sync version.');
    }
    final action = LocalDulaSyncAction.fromJson(
      Map<String, dynamic>.from(message['action'] as Map),
    );
    final expectedFingerprint = message['expectedFingerprint'] as String?;
    final currentFingerprint = fingerprintState(matchSnapshot!.state);
    if (action.expectedRevision != matchRevision ||
        (expectedFingerprint != null &&
            expectedFingerprint != currentFingerprint) ||
        action.playerId != 'player_b' ||
        !isLocalDulaActionAuthorized(matchSnapshot!.state, action) ||
        _receivedActionIds.contains(action.actionId) ||
        _committedActionIds.contains(action.actionId)) {
      _sendMatchSnapshot(recovery: true);
      return;
    }
    _receivedActionIds.add(action.actionId);
    pendingRemoteActions.add(action);
    notifyListeners();
  }

  bool _validRematchEnvelope(Map<String, dynamic> message) {
    final current = matchSnapshot;
    if (!isConnected || current == null || !matchEnded) return false;
    return message['matchNumber'] == matchNumber &&
        message['completedRevision'] == current.revision;
  }

  void _handleRematchRequest(Map<String, dynamic> message) {
    if (!_validRematchEnvelope(message) ||
        message['completedFingerprint'] !=
            fingerprintState(matchSnapshot!.state)) {
      if (role == LocalDulaRole.host) _sendMatchSnapshot(recovery: true);
      return;
    }
    peerRematchRequested = true;
    rematchDeclined = false;
    notifyListeners();
  }

  void _handleRematchResponse(Map<String, dynamic> message) {
    if (!_validRematchEnvelope(message) || !localRematchRequested) return;
    final accepted = message['accept'] as bool? ?? false;
    if (accepted) {
      peerRematchRequested = true;
      rematchDeclined = false;
    } else {
      localRematchRequested = false;
      peerRematchRequested = false;
      rematchDeclined = true;
    }
    notifyListeners();
  }

  void _sendMatchSnapshot({bool recovery = false}) {
    final current = matchSnapshot;
    if (current == null) return;
    _send(<String, Object?>{
      'type': 'matchSnapshot',
      'syncVersion': matchSyncVersion,
      'stateFingerprint': fingerprintState(current.state),
      'snapshot': current.toJson(),
      if (recovery) 'recovery': true,
    });
    if (role == LocalDulaRole.host && _socket != null) {
      _syncRestoredTimer?.cancel();
      _syncIntegrityState = recovery
          ? LocalDulaSyncIntegrityState.recovering
          : LocalDulaSyncIntegrityState.checking;
      notifyListeners();
    }
  }

  void _sendMatchSnapshotAck(int revision, String fingerprint) {
    if (role != LocalDulaRole.join || !isConnected) return;
    _send(<String, Object?>{
      'type': 'matchSnapshotAck',
      'syncVersion': matchSyncVersion,
      'revision': revision,
      'stateFingerprint': fingerprint,
    });
  }

  void _handleIntegrityProbe(Map<String, dynamic> message) {
    final current = matchSnapshot;
    final remoteRevision = message['revision'] as int?;
    if (current == null || remoteRevision == null) return;
    final remoteFingerprint = message['stateFingerprint'] as String?;
    final currentFingerprint = fingerprintState(current.state);
    final revisionMatches = remoteRevision == current.revision;
    final fingerprintMatches = remoteFingerprint == null ||
        remoteFingerprint == currentFingerprint;
    if (revisionMatches && fingerprintMatches) return;
    if (role == LocalDulaRole.join) {
      requestMatchRecovery();
      return;
    }
    if (role == LocalDulaRole.host) {
      _syncIntegrityState = LocalDulaSyncIntegrityState.recovering;
      _sendMatchSnapshot(recovery: true);
      notifyListeners();
    }
  }

  void _markSyncRestored() {
    _syncRestoredTimer?.cancel();
    _syncIntegrityState = LocalDulaSyncIntegrityState.restored;
    notifyListeners();
    _syncRestoredTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!isConnected ||
          _syncIntegrityState != LocalDulaSyncIntegrityState.restored) {
        return;
      }
      _syncIntegrityState = LocalDulaSyncIntegrityState.synced;
      notifyListeners();
    });
  }

  void _clearReadiness({required bool send}) {
    localReady = false;
    peerReady = false;
    if (send && isConnected) {
      _send({'type': 'ready', 'value': false});
    }
  }

  void _send(Map<String, Object?> message) {
    final socket = _socket;
    if (socket == null) return;
    try {
      socket.write('${jsonEncode(message)}\n');
    } catch (error) {
      unawaited(_handleTransportLoss(
        socket,
        _socketGeneration,
        error: error,
      ));
    }
  }

  void _sendHello() {
    final player = localPlayer;
    if (player == null) return;
    _send(<String, Object?>{
      'type': 'hello',
      'protocol': protocolName,
      'version': protocolVersion,
      'roomCode': roomCode,
      'player': player.toJson(),
      if (_resumeToken != null) 'resumeToken': _resumeToken,
      if(_requestedAdvertisedCourt!=null)'advertisedCourt':_requestedAdvertisedCourt,
      if(_requestedAdvertisedTrayFormat!=null)'advertisedTrayFormat':_requestedAdvertisedTrayFormat!.name,
      if(_requestedAdvertisedRulesFingerprint!=null)'advertisedRulesFingerprint':_requestedAdvertisedRulesFingerprint,
      if (matchStarted) 'knownRevision': matchRevision,
      if (matchSnapshot != null)
        'knownFingerprint': fingerprintState(matchSnapshot!.state),
    });
  }

  void _rejectPeer(String code) {
    final socket = _socket;
    if (socket == null) return;
    socket.write('${jsonEncode({'type': 'error', 'code': code})}\n');
    unawaited(socket.flush().whenComplete(socket.destroy));
  }

  Future<void> _handleTransportLoss(
    Socket socket,
    int generation, {
    Object? error,
  }) async {
    if (generation != _socketGeneration || !identical(socket, _socket)) return;
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _battleStartDelayTimer?.cancel();
    _battleStartDelayTimer = null;
    _handshakeTimer?.cancel();
    _handshakeTimer = null;
    _messageSubscription = null;
    _socket = null;
    socket.destroy();
    localReady = false;
    peerReady = false;
    localRematchRequested = false;
    peerRematchRequested = false;
    rematchDeclined = false;
    _authoritativeRematchStarting = false;
    if (!matchStarted) peerCourtConfirmed = false;
    if (_closing || _reconnectSuppressed) return;
    if (role == LocalDulaRole.host) {
      if (matchStarted) {
        _syncIntegrityState = LocalDulaSyncIntegrityState.recovering;
      }
      phase = LocalDulaPhase.hosting;
      errorMessage = matchStarted
          ? 'Connection lost. Match preserved while waiting for Diego.'
          : 'Player disconnected. Room remains open.';
      notifyListeners();
      return;
    }
    if (role == LocalDulaRole.join) {
      if (matchStarted) {
        _syncIntegrityState = LocalDulaSyncIntegrityState.recovering;
      }
      errorMessage = error == null
          ? 'Connection lost. Reconnecting to the host.'
          : 'Local Wi-Fi interrupted. Reconnecting to the host.';
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_closing ||
        _reconnectSuppressed ||
        role != LocalDulaRole.join ||
        localPlayer == null ||
        hostAddress == null ||
        hostPort == null) {
      return;
    }
    _reconnecting = true;
    phase = LocalDulaPhase.connecting;
    _reconnectTimer?.cancel();
    final index = min(_reconnectAttempt, _reconnectDelays.length - 1);
    _reconnectTimer = Timer(
      _reconnectDelays[index],
      () => unawaited(_attemptReconnect()),
    );
    notifyListeners();
  }

  Future<void> _attemptReconnect() async {
    if (_closing || _reconnectSuppressed || !_reconnecting || isConnected) {
      return;
    }
    _reconnectAttempt++;
    try {
      final socket = await Socket.connect(
        hostAddress!,
        hostPort!,
        timeout: const Duration(seconds: 5),
      );
      if (_closing || _reconnectSuppressed || !_reconnecting) {
        socket.destroy();
        return;
      }
      _socket = socket;
      _listenToSocket(socket);
      _sendHello();
      _armHandshakeTimeout(socket);
    } catch (_) {
      errorMessage = 'Reconnecting to the preserved match '
          '(attempt $_reconnectAttempt).';
      _scheduleReconnect();
    }
  }

  void _armHandshakeTimeout(Socket socket) {
    _handshakeTimer?.cancel();
    final generation = _socketGeneration;
    _handshakeTimer = Timer(const Duration(seconds: 6), () {
      if (phase == LocalDulaPhase.connecting && identical(socket, _socket)) {
        unawaited(_handleTransportLoss(
          socket,
          generation,
          error: const SocketException('Local Dula handshake timed out.'),
        ));
      }
    });
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _lastInboundAt = DateTime.now();
    _heartbeatTimer = Timer.periodic(_heartbeatInterval, (_) {
      final socket = _socket;
      if (!isConnected || socket == null) return;
      if (DateTime.now().difference(_lastInboundAt) > _heartbeatTimeout) {
        unawaited(_handleTransportLoss(
          socket,
          _socketGeneration,
          error: const SocketException('Local Dula heartbeat timed out.'),
        ));
        return;
      }
      _send(<String, Object?>{
        'type': 'ping',
        'revision': matchRevision,
        if (matchSnapshot != null)
          'stateFingerprint': fingerprintState(matchSnapshot!.state),
      });
    });
  }

  void _fail(String message) {
    final socket = _socket;
    if (socket != null) {
      unawaited(_handleTransportLoss(
        socket,
        _socketGeneration,
        error: FormatException(message),
      ));
      return;
    }
    errorMessage = message;
    phase = LocalDulaPhase.error;
    notifyListeners();
  }

  Future<void> _closeTransport({required bool keepIdentity}) async {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _battleStartDelayTimer?.cancel();
    _battleStartDelayTimer = null;
    _handshakeTimer?.cancel();
    _handshakeTimer = null;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _syncRestoredTimer?.cancel();
    _syncRestoredTimer = null;
    _reconnecting = false;
    await _messageSubscription?.cancel();
    _messageSubscription = null;
    await _serverSubscription?.cancel();
    _serverSubscription = null;
    await _discoverySubscription?.cancel();
    _discoverySubscription = null;
    _socket?.destroy();
    _socket = null;
    await _server?.close();
    _server = null;
    _discoverySocket?.close();
    _discoverySocket = null;
    peerPlayer = null;
    if (!keepIdentity) {
      selectedCourt = null;
      localCourtConfirmed = false;
      peerCourtConfirmed = false;
      localReady = false;
      peerReady = false;
    }
  }

  static String _normalizeRoomCode(String value) =>
      value.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '').substring(
            0,
            min(6, value.replaceAll(RegExp('[^A-Za-z0-9]'), '').length),
          );

  static String _generateRoomCode() {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    return List.generate(6, (_) => alphabet[random.nextInt(alphabet.length)])
        .join();
  }

  static String _generateResumeToken() {
    final random = Random.secure();
    return List<int>.generate(16, (_) => random.nextInt(256))
        .map((value) => value.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  static Future<String> _preferredLocalAddress() async {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
    );
    final addresses = [
      for (final interface in interfaces)
        for (final address in interface.addresses)
          if (address.type == InternetAddressType.IPv4) address.address,
    ];
    for (final address in addresses) {
      if (_isPrivateIpv4(address)) return address;
    }
    if (addresses.isNotEmpty) return addresses.first;
    return '127.0.0.1';
  }

  static bool _isPrivateIpv4(String address) {
    final parts = address.split('.').map(int.tryParse).toList();
    if (parts.length != 4 || parts.any((part) => part == null)) return false;
    final first = parts[0]!;
    final second = parts[1]!;
    return first == 10 ||
        (first == 172 && second >= 16 && second <= 31) ||
        (first == 192 && second == 168);
  }

  @override
  void dispose() {
    unawaited(close());
    super.dispose();
  }
}
