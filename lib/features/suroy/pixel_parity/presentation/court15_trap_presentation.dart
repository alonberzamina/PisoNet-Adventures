import '../../../../core/models/trap_coin.dart';
import '../domain/dula_match_controller.dart';

class Court15TrapPresentation {
  const Court15TrapPresentation._();

  static List<DeployedTrapInstance> visibleOwnedTraps(
    DulaMatchController match,
    String playerId,
  ) => match
      .deployedTrapsFor(playerId)
      .where((trap) => !match.isTrapDisabled(trap.instanceId))
      .toList(growable: false);
}
