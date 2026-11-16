class SuroyBook1EndgameEncounterSnapshot {
  factory SuroyBook1EndgameEncounterSnapshot({
    required String canonicalPhaseId,
    required String mapId,
    required String traySignature,
    Map<String, Object?>? objective,
    Map<String, Object?>? pressure,
    Map<String, Object?>? pveRuntime,
    Map<String, Object?>? combatTurn,
    Map<String, Object?>? pveStatus,
    Map<String, Object?>? book1BossSkill,
    Map<String, Object?>? aswangSkill,
    Map<String, Object?>? tikbalangSkill,
    Map<String, Object?>? kapreSkill,
    Map<String, Object?>? playerManananggalSkill,
    Map<String, Object?>? sirenaSkill,
    Map<String, Object?>? duwendeSkill,
    int? endgameActionsRemaining,
    Set<String> consumedOneShotIds = const <String>{},
  }) {
    if (canonicalPhaseId.isEmpty || mapId.isEmpty || traySignature.isEmpty) {
      throw ArgumentError('Snapshot identity values must not be empty.');
    }
    if (endgameActionsRemaining != null && endgameActionsRemaining < 0) {
      throw ArgumentError.value(
        endgameActionsRemaining,
        'endgameActionsRemaining',
      );
    }
    if (!consumedOneShotIds.every(knownOneShotIds.contains)) {
      throw ArgumentError.value(consumedOneShotIds, 'consumedOneShotIds');
    }

    return SuroyBook1EndgameEncounterSnapshot._(
      canonicalPhaseId: canonicalPhaseId,
      mapId: mapId,
      traySignature: traySignature,
      objective: _copyPayload(objective),
      pressure: _copyPayload(pressure),
      pveRuntime: _copyPayload(pveRuntime),
      combatTurn: _copyPayload(combatTurn),
      pveStatus: _copyPayload(pveStatus),
      book1BossSkill: _copyPayload(book1BossSkill),
      aswangSkill: _copyPayload(aswangSkill),
      tikbalangSkill: _copyPayload(tikbalangSkill),
      kapreSkill: _copyPayload(kapreSkill),
      playerManananggalSkill: _copyPayload(playerManananggalSkill),
      sirenaSkill: _copyPayload(sirenaSkill),
      duwendeSkill: _copyPayload(duwendeSkill),
      endgameActionsRemaining: endgameActionsRemaining,
      consumedOneShotIds: Set<String>.unmodifiable(consumedOneShotIds),
    );
  }

  const SuroyBook1EndgameEncounterSnapshot._({
    required this.canonicalPhaseId,
    required this.mapId,
    required this.traySignature,
    required this.objective,
    required this.pressure,
    required this.pveRuntime,
    required this.combatTurn,
    required this.pveStatus,
    required this.book1BossSkill,
    required this.aswangSkill,
    required this.tikbalangSkill,
    required this.kapreSkill,
    required this.playerManananggalSkill,
    required this.sirenaSkill,
    required this.duwendeSkill,
    required this.endgameActionsRemaining,
    required this.consumedOneShotIds,
  });

  static const int currentSchemaVersion = 1;

  static const Set<String> knownOneShotIds = <String>{
    'ch16.teleport.siquijor_to_davao',
    'ch16.teleport.davao_to_biringan',
    'ch16.teleport.biringan_to_siquijor',
    'ch17.cinematic.kapre_defeat',
    'ch18.cinematic.coin_shine_fog_clear',
    'ch18.cinematic.nanai_alitaptap_battlefield_reveal',
    'ch18.cinematic.balete_coin_discovery',
    'ch18.cinematic.revealed_court_refusal',
    'ch19.cinematic.kaptan_tribute',
  };

  final String canonicalPhaseId;
  final String mapId;
  final String traySignature;

  // These payloads belong to the existing live runtime owners. This snapshot
  // deliberately does not implement encounter behavior.
  final Map<String, Object?>? objective;
  final Map<String, Object?>? pressure;
  final Map<String, Object?>? pveRuntime;
  final Map<String, Object?>? combatTurn;
  final Map<String, Object?>? pveStatus;
  final Map<String, Object?>? book1BossSkill;
  final Map<String, Object?>? aswangSkill;
  final Map<String, Object?>? tikbalangSkill;
  final Map<String, Object?>? kapreSkill;
  final Map<String, Object?>? playerManananggalSkill;
  final Map<String, Object?>? sirenaSkill;
  final Map<String, Object?>? duwendeSkill;
  final int? endgameActionsRemaining;
  final Set<String> consumedOneShotIds;

  Map<String, Object?> toJson() {
    final sortedOneShotIds = consumedOneShotIds.toList()..sort();
    return <String, Object?>{
      'version': currentSchemaVersion,
      'canonicalPhaseId': canonicalPhaseId,
      'mapId': mapId,
      'traySignature': traySignature,
      if (objective != null) 'objective': _copyPayload(objective),
      if (pressure != null) 'pressure': _copyPayload(pressure),
      if (pveRuntime != null) 'pveRuntime': _copyPayload(pveRuntime),
      if (combatTurn != null) 'combatTurn': _copyPayload(combatTurn),
      if (pveStatus != null) 'pveStatus': _copyPayload(pveStatus),
      if (book1BossSkill != null)
        'book1BossSkill': _copyPayload(book1BossSkill),
      if (aswangSkill != null) 'aswangSkill': _copyPayload(aswangSkill),
      if (tikbalangSkill != null)
        'tikbalangSkill': _copyPayload(tikbalangSkill),
      if (kapreSkill != null) 'kapreSkill': _copyPayload(kapreSkill),
      if (playerManananggalSkill != null)
        'playerManananggalSkill': _copyPayload(playerManananggalSkill),
      if (sirenaSkill != null) 'sirenaSkill': _copyPayload(sirenaSkill),
      if (duwendeSkill != null) 'duwendeSkill': _copyPayload(duwendeSkill),
      if (endgameActionsRemaining != null)
        'endgameActionsRemaining': endgameActionsRemaining,
      'consumedOneShotIds': sortedOneShotIds,
    };
  }

  static SuroyBook1EndgameEncounterSnapshot? fromJson(Object? json) {
    if (json is! Map) return null;

    final version = json['version'];
    final canonicalPhaseId = json['canonicalPhaseId'];
    final mapId = json['mapId'];
    final traySignature = json['traySignature'];
    final actions = json['endgameActionsRemaining'];
    final rawOneShotIds = json['consumedOneShotIds'];

    if (version is! num ||
        version.toInt() != currentSchemaVersion ||
        version != version.toInt() ||
        canonicalPhaseId is! String ||
        mapId is! String ||
        traySignature is! String ||
        (actions != null && actions is! num) ||
        rawOneShotIds is! List ||
        rawOneShotIds.any((value) => value is! String)) {
      return null;
    }

    final actionCount = actions is num ? actions.toInt() : null;
    if (actions is num && actions != actionCount) return null;

    final oneShotIds = rawOneShotIds.cast<String>().toSet();
    if (!oneShotIds.every(knownOneShotIds.contains)) return null;

    try {
      return SuroyBook1EndgameEncounterSnapshot(
        canonicalPhaseId: canonicalPhaseId,
        mapId: mapId,
        traySignature: traySignature,
        objective: _payloadFromJson(json['objective']),
        pressure: _payloadFromJson(json['pressure']),
        pveRuntime: _payloadFromJson(json['pveRuntime']),
        combatTurn: _payloadFromJson(json['combatTurn']),
        pveStatus: _payloadFromJson(json['pveStatus']),
        book1BossSkill: _payloadFromJson(json['book1BossSkill']),
        aswangSkill: _payloadFromJson(json['aswangSkill']),
        tikbalangSkill: _payloadFromJson(json['tikbalangSkill']),
        kapreSkill: _payloadFromJson(json['kapreSkill']),
        playerManananggalSkill:
            _payloadFromJson(json['playerManananggalSkill']),
        sirenaSkill: _payloadFromJson(json['sirenaSkill']),
        duwendeSkill: _payloadFromJson(json['duwendeSkill']),
        endgameActionsRemaining: actionCount,
        consumedOneShotIds: oneShotIds,
      );
    } on ArgumentError {
      return null;
    } on FormatException {
      return null;
    }
  }

  static Map<String, Object?>? _payloadFromJson(Object? value) {
    if (value == null) return null;
    if (value is! Map) {
      throw const FormatException('Encounter payload must be a map.');
    }
    final result = <String, Object?>{};
    for (final entry in value.entries) {
      final key = entry.key;
      if (key is! String) {
        throw const FormatException('Encounter payload keys must be strings.');
      }
      result[key] = _copyJsonValue(entry.value);
    }
    return Map<String, Object?>.unmodifiable(result);
  }

  static Map<String, Object?>? _copyPayload(Map<String, Object?>? value) {
    if (value == null) return null;
    final result = <String, Object?>{};
    for (final entry in value.entries) {
      result[entry.key] = _copyJsonValue(entry.value);
    }
    return Map<String, Object?>.unmodifiable(result);
  }

  static Object? _copyJsonValue(Object? value) {
    if (value == null || value is String || value is bool) return value;
    if (value is num) {
      if (!value.isFinite) {
        throw const FormatException('Encounter payload numbers must be finite.');
      }
      return value;
    }
    if (value is List) {
      return List<Object?>.unmodifiable(value.map(_copyJsonValue));
    }
    if (value is Map) {
      final result = <String, Object?>{};
      for (final entry in value.entries) {
        final key = entry.key;
        if (key is! String) {
          throw const FormatException(
            'Encounter payload map keys must be strings.',
          );
        }
        result[key] = _copyJsonValue(entry.value);
      }
      return Map<String, Object?>.unmodifiable(result);
    }
    throw FormatException(
      'Encounter payload contains unsupported value ${value.runtimeType}.',
    );
  }
}
