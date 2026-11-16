import 'dula_player.dart';
import 'location.dart';

class BattleState {
  const BattleState({
    required this.location,
    required this.playerA,
    required this.playerB,
    this.round = 0,
    this.isStarted = false,
  });

  final DulaLocation location;
  final DulaPlayer playerA;
  final DulaPlayer playerB;
  final int round;
  final bool isStarted;
}
