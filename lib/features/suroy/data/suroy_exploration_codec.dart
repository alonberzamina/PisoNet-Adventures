import 'dart:convert';

import '../domain/suroy_exploration_state.dart';

class SuroyExplorationFormatException implements Exception {
  const SuroyExplorationFormatException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'SuroyExplorationFormatException($code): $message';
}

class SuroyExplorationCodec {
  const SuroyExplorationCodec();

  String encode(SuroyBook1ExplorationState state) {
    final mapEntries = state.maps.values.toList(growable: false)
      ..sort((a, b) => a.mapId.compareTo(b.mapId));

    return jsonEncode(<String, Object?>{
      'schemaVersion': SuroyBook1ExplorationState.schemaVersion,
      'maps': mapEntries
          .map(
            (map) => <String, Object?>{
              'mapId': map.mapId,
              'discoveredHexes': map.discoveredHexes.toList()..sort(),
              'currentHex': map.currentHex,
            },
          )
          .toList(growable: false),
    });
  }

  SuroyBook1ExplorationState decode(String encoded) {
    Object? decoded;
    try {
      decoded = jsonDecode(encoded);
    } on Object catch (_) {
      throw const SuroyExplorationFormatException(
        'exploration_invalid_json',
        'Stored Suroy exploration JSON is invalid.',
      );
    }

    if (decoded is! Map) {
      throw const SuroyExplorationFormatException(
        'exploration_invalid_root',
        'Stored Suroy exploration state must be an object.',
      );
    }

    final version = decoded['schemaVersion'];
    if (version != SuroyBook1ExplorationState.schemaVersion) {
      throw SuroyExplorationFormatException(
        'exploration_unsupported_version',
        'Stored exploration schema $version is not supported.',
      );
    }

    final rawMaps = decoded['maps'];
    if (rawMaps is! List) {
      throw const SuroyExplorationFormatException(
        'exploration_maps_invalid',
        'Stored exploration maps must be a list.',
      );
    }

    final maps = <String, SuroyMapExplorationState>{};
    for (final raw in rawMaps) {
      if (raw is! Map) {
        throw const SuroyExplorationFormatException(
          'exploration_map_invalid',
          'Stored map exploration entry must be an object.',
        );
      }

      final mapId = raw['mapId'];
      if (mapId is! String || mapId.isEmpty) {
        throw const SuroyExplorationFormatException(
          'exploration_map_id_invalid',
          'Stored map exploration entry is missing mapId.',
        );
      }

      final rawHexes = raw['discoveredHexes'];
      if (rawHexes is! List || rawHexes.any((value) => value is! int)) {
        throw const SuroyExplorationFormatException(
          'exploration_hexes_invalid',
          'Stored discovered hexes must be integers.',
        );
      }

      final currentHex = raw['currentHex'];
      if (currentHex != null && currentHex is! int) {
        throw const SuroyExplorationFormatException(
          'exploration_current_hex_invalid',
          'Stored current hex must be an integer or null.',
        );
      }

      maps[mapId] = SuroyMapExplorationState(
        mapId: mapId,
        discoveredHexes: rawHexes.cast<int>().where((hex) => hex >= 0).toSet(),
        currentHex: currentHex as int?,
      );
    }

    return SuroyBook1ExplorationState(maps: maps);
  }
}
