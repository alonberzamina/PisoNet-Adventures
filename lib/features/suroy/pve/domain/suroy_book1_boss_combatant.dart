import '../../objectives/domain/suroy_book1_endgame_siege_contract.dart';

enum SuroyBook1BossBodyPart { whole, upper, lower }

enum SuroyBook1BossCombatantStatus {
  active,
  defeated,
}

/// Story-owned Book 1 boss state carried by the existing Suroy PvE runtime.
///
/// Bosses are intentionally not ordinary GABA wave kinds. This keeps authored
/// boss identity separate while still sharing the existing Suroy PvE state and
/// presentation lifecycle.
class SuroyBook1BossCombatant {
  const SuroyBook1BossCombatant({
    required this.runtimeId,
    required this.boss,
    required this.hex,
    required this.maxHp,
    required this.hp,
    this.status = SuroyBook1BossCombatantStatus.active,
    this.bodyPart = SuroyBook1BossBodyPart.whole,
    this.respawnRound,
  });

  final String runtimeId;
  final SuroyBook1EndgameBoss boss;
  final int hex;
  final int maxHp;
  final int hp;
  final SuroyBook1BossBodyPart bodyPart;
  final int? respawnRound;
  bool get isLowerBody => boss == SuroyBook1EndgameBoss.manananggal && bodyPart == SuroyBook1BossBodyPart.lower;
  bool get isUpperBody => boss == SuroyBook1EndgameBoss.manananggal && bodyPart == SuroyBook1BossBodyPart.upper;
  final SuroyBook1BossCombatantStatus status;

  bool get isActive =>
      status == SuroyBook1BossCombatantStatus.active && hp > 0;

  bool get isDefeated =>
      status == SuroyBook1BossCombatantStatus.defeated || hp <= 0;

  SuroyBook1BossCombatant copyWith({
    int? hex,
    int? hp,
    SuroyBook1BossCombatantStatus? status,
    int? respawnRound,
    bool clearRespawn = false,
  }) =>
      SuroyBook1BossCombatant(
        runtimeId: runtimeId,
        boss: boss,
        hex: hex ?? this.hex,
        maxHp: maxHp,
        bodyPart: bodyPart,
        respawnRound: clearRespawn ? null : respawnRound ?? this.respawnRound,
        hp: hp ?? this.hp,
        status: status ?? this.status,
      );
}