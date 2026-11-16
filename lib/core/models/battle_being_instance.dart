import 'being.dart';

class BattleBeingInstance {
  const BattleBeingInstance({
    required this.instanceId,
    required this.ownerId,
    required this.being,
    required this.zoneIndex,
    required this.hp,
    required this.maxHp,
  });

  final String instanceId;
  final String ownerId;
  final Being being;
  final int zoneIndex;
  final int hp;
  final int maxHp;

  bool get isDefeated => hp <= 0;

  BattleBeingInstance copyWith({
    int? zoneIndex,
    int? hp,
  }) {
    return BattleBeingInstance(
      instanceId: instanceId,
      ownerId: ownerId,
      being: being,
      zoneIndex: zoneIndex ?? this.zoneIndex,
      hp: hp ?? this.hp,
      maxHp: maxHp,
    );
  }
}
