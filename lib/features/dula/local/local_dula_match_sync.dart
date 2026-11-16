import 'dart:convert';

enum LocalDulaSyncActionKind {
  summon,
  move,
  attackBeing,
  attackPlayer,
  deployTrap,
  activateTrap,
  activatePower,
  pass,
  surrender,
}

/// Active-turn actions belong to [currentPlayerId]. Guardian Veil is the one
/// Local Dula reaction owned by the defending player while the attacker's
/// turn remains current. Surrender follows the app-wide active-turn rule.
bool isLocalDulaActionAuthorized(
  Map<String, Object?> state,
  LocalDulaSyncAction action,
) {
  if (state['currentPlayerId'] == action.playerId) return true;
  if (action.kind != LocalDulaSyncActionKind.activateTrap ||
      action.payload['trapId'] != 'guardian_veil') {
    return false;
  }
  final rawMatch = state['match'];
  if (rawMatch is! Map) return false;
  return rawMatch['pendingDirectAttackTargetPlayerId'] == action.playerId &&
      rawMatch['pendingDirectAttackAttackerInstanceId'] != null &&
      rawMatch['pendingDirectAttackAttackId'] != null;
}

class LocalDulaSyncAction {
  const LocalDulaSyncAction({
    required this.actionId,
    required this.playerId,
    required this.expectedRevision,
    required this.kind,
    this.payload = const <String, Object?>{},
  });

  final String actionId;
  final String playerId;
  final int expectedRevision;
  final LocalDulaSyncActionKind kind;
  final Map<String, Object?> payload;

  Map<String, Object?> toJson() => <String, Object?>{
        'actionId': actionId,
        'playerId': playerId,
        'expectedRevision': expectedRevision,
        'kind': kind.name,
        'payload': payload,
      };

  factory LocalDulaSyncAction.fromJson(Map<String, dynamic> json) =>
      LocalDulaSyncAction(
        actionId: json['actionId'] as String,
        playerId: json['playerId'] as String,
        expectedRevision: json['expectedRevision'] as int,
        kind: LocalDulaSyncActionKind.values.byName(json['kind'] as String),
        payload: Map<String, Object?>.from(json['payload'] as Map? ?? const {}),
      );
}

class LocalDulaAuthoritativeSnapshot {
  LocalDulaAuthoritativeSnapshot({
    required this.revision,
    required Map<String, Object?> state,
    this.committedActionId,
  })  : state = Map<String, Object?>.unmodifiable(state),
        fingerprint = _fingerprint(state);

  final int revision;
  final Map<String, Object?> state;
  final String? committedActionId;
  final String fingerprint;

  Map<String, Object?> toJson() => <String, Object?>{
        'revision': revision,
        'state': state,
        'fingerprint': fingerprint,
        if (committedActionId != null)
          'committedActionId': committedActionId,
      };

  factory LocalDulaAuthoritativeSnapshot.fromJson(
    Map<String, dynamic> json,
  ) {
    final snapshot = LocalDulaAuthoritativeSnapshot(
      revision: json['revision'] as int,
      state: Map<String, Object?>.from(json['state'] as Map),
      committedActionId: json['committedActionId'] as String?,
    );
    if (json['fingerprint'] != snapshot.fingerprint) {
      throw const FormatException('Local Dula snapshot fingerprint mismatch.');
    }
    return snapshot;
  }

  static String _fingerprint(Map<String, Object?> state) {
    final canonical = jsonEncode(_canonicalize(state));
    var hash = 0;
    for (final unit in utf8.encode(canonical)) {
      hash = ((hash * 31) + unit) & 0x7fffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  static Object? _canonicalize(Object? value) {
    if (value is Map) {
      final keys = value.keys.map((key) => '$key').toList()..sort();
      return <String, Object?>{
        for (final key in keys) key: _canonicalize(value[key]),
      };
    }
    if (value is List) return value.map(_canonicalize).toList();
    return value;
  }
}

enum LocalDulaSyncDecisionType {
  accepted,
  duplicate,
  staleRevision,
  wrongPlayer,
  illegal,
}

class LocalDulaSyncDecision {
  const LocalDulaSyncDecision(this.type, this.message, {this.snapshot});

  final LocalDulaSyncDecisionType type;
  final String message;
  final LocalDulaAuthoritativeSnapshot? snapshot;

  bool get accepted => type == LocalDulaSyncDecisionType.accepted;
}

typedef LocalDulaAuthoritativeReducer = Map<String, Object?>? Function(
  Map<String, Object?> currentState,
  LocalDulaSyncAction action,
);

class LocalDulaMatchAuthority {
  LocalDulaMatchAuthority(Map<String, Object?> initialState)
      : snapshot = LocalDulaAuthoritativeSnapshot(
          revision: 0,
          state: initialState,
        );

  LocalDulaAuthoritativeSnapshot snapshot;
  final Set<String> _processedActionIds = <String>{};

  LocalDulaSyncDecision apply(
    LocalDulaSyncAction action,
    LocalDulaAuthoritativeReducer reducer,
  ) {
    if (_processedActionIds.contains(action.actionId)) {
      return const LocalDulaSyncDecision(
        LocalDulaSyncDecisionType.duplicate,
        'Duplicate action ignored.',
      );
    }
    if (action.expectedRevision != snapshot.revision) {
      return const LocalDulaSyncDecision(
        LocalDulaSyncDecisionType.staleRevision,
        'Action was based on an old Court state.',
      );
    }
    if (!isLocalDulaActionAuthorized(snapshot.state, action)) {
      return const LocalDulaSyncDecision(
        LocalDulaSyncDecisionType.wrongPlayer,
        'Only the active player may act.',
      );
    }
    final next = reducer(snapshot.state, action);
    if (next == null) {
      return const LocalDulaSyncDecision(
        LocalDulaSyncDecisionType.illegal,
        'The host rejected an illegal action.',
      );
    }
    _processedActionIds.add(action.actionId);
    snapshot = LocalDulaAuthoritativeSnapshot(
      revision: snapshot.revision + 1,
      state: next,
      committedActionId: action.actionId,
    );
    return LocalDulaSyncDecision(
      LocalDulaSyncDecisionType.accepted,
      'Action committed by host.',
      snapshot: snapshot,
    );
  }
}

class LocalDulaMatchMirror {
  LocalDulaAuthoritativeSnapshot? snapshot;
  int _nextActionSequence = 1;

  bool apply(LocalDulaAuthoritativeSnapshot incoming) {
    final current = snapshot;
    if (current != null && incoming.revision <= current.revision) return false;
    snapshot = incoming;
    return true;
  }

  LocalDulaSyncAction createAction({
    required String playerId,
    required LocalDulaSyncActionKind kind,
    Map<String, Object?> payload = const <String, Object?>{},
  }) {
    final current = snapshot;
    if (current == null) {
      throw StateError('Local Dula has no authoritative snapshot yet.');
    }
    return LocalDulaSyncAction(
      actionId: '$playerId-${current.revision}-${_nextActionSequence++}',
      playerId: playerId,
      expectedRevision: current.revision,
      kind: kind,
      payload: payload,
    );
  }
}
