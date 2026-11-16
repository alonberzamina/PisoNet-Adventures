import 'suroy_encounter_difficulty.dart';

/// Boss-only authoring contract. No production balance is implied by this type.
class SuroySirenaBossBalance {
  SuroySirenaBossBalance({required this.surgeDamage,
    required this.normalAreaSize, required this.enragedAreaSize,
    required this.recoveryRounds, required this.majorSkillCooldownRounds}) {
    if (surgeDamage <= 0 || normalAreaSize <= 1 ||
        enragedAreaSize <= 0 || enragedAreaSize >= normalAreaSize ||
        recoveryRounds < 1 || majorSkillCooldownRounds < 1) {
      throw ArgumentError('Invalid Sirena boss balance');
    }
  }
  final int surgeDamage;
  final int normalAreaSize;
  final int enragedAreaSize;
  final int recoveryRounds;
  final int majorSkillCooldownRounds;
}

/// Future difficulty overrides belong here, outside combat resolution.
/// All current settings deliberately select the same explicitly authored balance.
class SuroySirenaBossDifficultyProfiles {
  const SuroySirenaBossDifficultyProfiles(this.initial);
  final SuroySirenaBossBalance initial;
  SuroySirenaBossBalance forDifficulty(SuroyEncounterDifficulty difficulty) =>
      switch (difficulty) {
        SuroyEncounterDifficulty.easy || SuroyEncounterDifficulty.normal ||
        SuroyEncounterDifficulty.hard => initial,
      };
}

enum SuroySirenaBossStage { song, surge, hunt, recovery }

/// Immutable pattern progress only; never deals damage or spends actions.
/// Live integration must call transitions only after existing authorities accept
/// the action and must supply a committed full-player-turn counter (not a frame,
/// hostile action count, or time elapsed). No Court caller is installed in K55.
class SuroySirenaBossPattern {
  SuroySirenaBossPattern._({required this.difficulty, required this.stage,
    required this.areas, required this.warningPlayerTurns,
    required this.readyRound});
  factory SuroySirenaBossPattern.start(SuroyEncounterDifficulty difficulty) =>
      SuroySirenaBossPattern._(difficulty: difficulty,
        stage: SuroySirenaBossStage.song, areas: const [],
        warningPlayerTurns: null, readyRound: null);
  final SuroyEncounterDifficulty difficulty;
  final SuroySirenaBossStage stage;
  final List<List<int>> areas;
  final int? warningPlayerTurns;
  final int? readyRound;

  SuroySirenaBossPattern warn({required List<List<int>> markedAreas,
      required Set<int> legalHexes, required int hp, required int maxHp,
      required int completedPlayerTurns, required int round,
      required SuroySirenaBossBalance balance}) {
    if (stage != SuroySirenaBossStage.song || completedPlayerTurns < 0 ||
        round < 0 || hp <= 0 || maxHp <= 0 || hp > maxHp) {
      throw StateError('Sirena cannot begin this warning');
    }
    final enraged = hp * 2 < maxHp;
    final size = enraged ? balance.enragedAreaSize : balance.normalAreaSize;
    final flat = markedAreas.expand((area) => area).toList();
    if (markedAreas.length != (enraged ? 2 : 1) ||
        markedAreas.any((area) => area.length != size) ||
        flat.toSet().length != flat.length ||
        flat.any((hex) => hex < 0 || hex >= 30 || !legalHexes.contains(hex))) {
      throw ArgumentError('Warnings require distinct legal authored areas');
    }
    return SuroySirenaBossPattern._(difficulty: difficulty,
      stage: SuroySirenaBossStage.surge,
      areas: List.unmodifiable(markedAreas.map((a) => List<int>.unmodifiable(a))),
      warningPlayerTurns: completedPlayerTurns,
      readyRound: round + balance.majorSkillCooldownRounds);
  }

  bool canSurge(int completedPlayerTurns) =>
      stage == SuroySirenaBossStage.surge &&
      completedPlayerTurns > warningPlayerTurns!;

  SuroySirenaBossPattern afterSuccessfulSurge(int completedPlayerTurns) {
    if (!canSurge(completedPlayerTurns)) {
      throw StateError('A full player turn must finish before Surge');
    }
    return SuroySirenaBossPattern._(difficulty: difficulty,
      stage: SuroySirenaBossStage.hunt, areas: const [],
      warningPlayerTurns: null, readyRound: readyRound);
  }

  SuroySirenaBossPattern afterHunt({required int round,
      required SuroySirenaBossBalance balance}) {
    if (stage != SuroySirenaBossStage.hunt || round < 0) {
      throw StateError('Not a completed Sirena hunt');
    }
    final recoveryEnd = round + balance.recoveryRounds;
    return SuroySirenaBossPattern._(difficulty: difficulty,
      stage: SuroySirenaBossStage.recovery, areas: const [],
      warningPlayerTurns: null,
      readyRound: recoveryEnd > readyRound! ? recoveryEnd : readyRound);
  }

  SuroySirenaBossPattern afterRound(int round) {
    if (round < 0) throw ArgumentError.value(round);
    if (stage != SuroySirenaBossStage.recovery || round < readyRound!) {
      return this;
    }
    return SuroySirenaBossPattern.start(difficulty);
  }

  Map<String, Object?> toJson() => {
    'version': 1, 'difficulty': difficulty.name, 'stage': stage.name,
    'areas': areas.map((a) => a.toList()).toList(),
    'warningPlayerTurns': warningPlayerTurns, 'readyRound': readyRound,
  };

  factory SuroySirenaBossPattern.fromJson(Map<String, Object?> json) {
    const keys = {'version', 'difficulty', 'stage', 'areas',
      'warningPlayerTurns', 'readyRound'};
    if (json.length != keys.length || !keys.containsAll(json.keys) ||
        json['version'] is! int || json['version'] != 1) {
      throw const FormatException('Invalid Sirena pattern schema');
    }
    final difficulties = SuroyEncounterDifficulty.values
        .where((d) => d.name == json['difficulty']).toList();
    final stages = SuroySirenaBossStage.values
        .where((s) => s.name == json['stage']).toList();
    final raw = json['areas'];
    final warning = json['warningPlayerTurns'];
    final ready = json['readyRound'];
    if (difficulties.length != 1 || stages.length != 1 || raw is! List ||
        (warning != null && (warning is! int || warning < 0)) ||
        (ready != null && (ready is! int || ready < 0))) {
      throw const FormatException('Invalid Sirena pattern fields');
    }
    final areas = <List<int>>[];
    final seen = <int>{};
    for (final area in raw) {
      if (area is! List || area.isEmpty) {
        throw const FormatException('Invalid Sirena area');
      }
      final hexes = <int>[];
      for (final hex in area) {
        if (hex is! int || hex < 0 || hex >= 30 || !seen.add(hex)) {
          throw const FormatException('Invalid Sirena marked hex');
        }
        hexes.add(hex);
      }
      areas.add(List.unmodifiable(hexes));
    }
    final stage = stages.single;
    if (stage == SuroySirenaBossStage.surge
        ? (areas.isEmpty || areas.length > 2 || warning == null || ready == null)
        : (areas.isNotEmpty || warning != null ||
            (stage == SuroySirenaBossStage.song ? ready != null : ready == null))) {
      throw const FormatException('Inconsistent Sirena pattern stage');
    }
    return SuroySirenaBossPattern._(difficulty: difficulties.single,
      stage: stage, areas: List.unmodifiable(areas),
      warningPlayerTurns: warning as int?, readyRound: ready as int?);
  }
}
