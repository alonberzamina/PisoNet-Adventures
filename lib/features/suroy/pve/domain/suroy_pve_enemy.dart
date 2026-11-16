import '../../objectives/domain/suroy_objective_pressure.dart';

enum SuroyPveUnitStatus {
  active,
  defeated,
}

class SuroyPveEnemy {
  const SuroyPveEnemy({
    required this.runtimeId,
    required this.waveId,
    required this.being,
    required this.modifiers,
    required this.hex,
    required this.maxHp,
    required this.hp,
    this.status = SuroyPveUnitStatus.active,
  });

  final String runtimeId;
  final String waveId;
  final SuroyGabaBeingKind being;
  final Set<SuroyGabaModifier> modifiers;
  final int hex;
  final int maxHp;
  final int hp;
  final SuroyPveUnitStatus status;

  bool get isActive => status == SuroyPveUnitStatus.active;
  bool get isDefeated => status == SuroyPveUnitStatus.defeated;

  SuroyPveEnemy copyWith({
    int? hex,
    int? hp,
    SuroyPveUnitStatus? status,
  }) =>
      SuroyPveEnemy(
        runtimeId: runtimeId,
        waveId: waveId,
        being: being,
        modifiers: modifiers,
        hex: hex ?? this.hex,
        maxHp: maxHp,
        hp: hp ?? this.hp,
        status: status ?? this.status,
      );
}

class SuroyPveWaveState {
  const SuroyPveWaveState({
    required this.waveId,
    required this.sequence,
    required this.enemyIds,
  });

  final String waveId;
  final int sequence;
  final Set<String> enemyIds;
}
