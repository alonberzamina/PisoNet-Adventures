import '../../court/domain/suroy_hex_rules.dart';
import 'suroy_sirena_boss_combat.dart';
import 'suroy_sirena_boss_pattern.dart';

/// Stored inside the existing Book 1 boss skill owner, never a second save key.
class SuroySirenaBossEncounterState {
  SuroySirenaBossEncounterState({required this.pattern,
    required this.completedPlayerTurns,
    this.balanceRevision = SuroySirenaBossProfile.revision}) {
    if (balanceRevision != SuroySirenaBossProfile.revision ||
        completedPlayerTurns < 0 ||
        (pattern.warningPlayerTurns != null &&
          pattern.warningPlayerTurns! > completedPlayerTurns)) {
      throw const FormatException('Invalid Sirena encounter revision or turn counter');
    }
    if (pattern.stage == SuroySirenaBossStage.surge) {
      final areas = pattern.areas;
      final normal = areas.length == 1 && areas.single.length == 3;
      final enraged = areas.length == 2 && areas.every((a) => a.length == 1);
      if (!normal && !enraged) {
        throw const FormatException('Sirena warning does not match balance revision');
      }
      if (normal) {
        final reached = <int>{areas.single.first};
        for (var i = 0; i < areas.single.length; i++) {
          for (final hex in areas.single) {
            if (SuroyHexRules.adjacentHexes(hex).any(reached.contains)) reached.add(hex);
          }
        }
        if (reached.length != areas.single.length) {
          throw const FormatException('Disconnected Sirena warning');
        }
      }
    }
  }
  final SuroySirenaBossPattern pattern;
  final int completedPlayerTurns;
  final int balanceRevision;

  Map<String, Object?> toJson() => {
    'version': 1, 'balanceRevision': balanceRevision,
    'completedPlayerTurns': completedPlayerTurns, 'pattern': pattern.toJson(),
  };

  factory SuroySirenaBossEncounterState.fromJson(Object? value) {
    if (value is! Map || value.length != 4 ||
        value['version'] is! int || value['version'] != 1 ||
        value['balanceRevision'] is! int ||
        value['completedPlayerTurns'] is! int || value['pattern'] is! Map) {
      throw const FormatException('Malformed Sirena encounter');
    }
    final raw = value['pattern'] as Map;
    if (raw.keys.any((key) => key is! String)) {
      throw const FormatException('Malformed Sirena pattern keys');
    }
    return SuroySirenaBossEncounterState(
      balanceRevision: value['balanceRevision'] as int,
      completedPlayerTurns: value['completedPlayerTurns'] as int,
      pattern: SuroySirenaBossPattern.fromJson(Map<String, Object?>.from(raw)));
  }
}
