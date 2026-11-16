
enum TrapUseMode {
  reactiveOnly,
  deployedOnly,
  reactiveOrDeployed,
}

enum TrapEventType { entry, attack }

enum TrapTriggerMode {
  manualConfirm,
  automatic,
}

enum TrapCostType {
  none,
  allanEnergy,
  beingSacrifice,
  heartSacrifice,
}

class TrapActivationCost {
  const TrapActivationCost({
    required this.type,
    this.amount = 0,
  });

  final TrapCostType type;
  final int amount;
}

class TrapCoinDefinition {
  const TrapCoinDefinition({
    required this.id,
    required this.name,
    required this.useMode,
    required this.triggerMode,
    required this.eventType,
    required this.deploymentCost,
    required this.reactiveCost,
    this.persistentAfterDecline = true,
    this.persistentAfterTrigger = false,
    this.description = '',
  });

  final String id;
  final String name;
  final TrapUseMode useMode;
  final TrapTriggerMode triggerMode;
  final TrapEventType eventType;
  final TrapActivationCost deploymentCost;
  final TrapActivationCost reactiveCost;
  final bool persistentAfterDecline;
  final bool persistentAfterTrigger;
  final String description;

  bool get canDeploy =>
      useMode == TrapUseMode.deployedOnly ||
      useMode == TrapUseMode.reactiveOrDeployed;

  bool get canUseReactively =>
      useMode == TrapUseMode.reactiveOnly ||
      useMode == TrapUseMode.reactiveOrDeployed;
}

class DeployedTrapInstance {
  const DeployedTrapInstance({
    required this.instanceId,
    required this.ownerId,
    required this.trap,
    required this.zoneIndex,
    this.globalHex,
  });

  final String instanceId;
  final String ownerId;
  final TrapCoinDefinition trap;
  final int zoneIndex;

  /// B2.43: exact New Court placement. Legacy zone-only callers may leave
  /// this null; exact-hex trigger logic never treats null as a wildcard.
  final int? globalHex;

  bool get isExactHexTrap => globalHex != null;
}

