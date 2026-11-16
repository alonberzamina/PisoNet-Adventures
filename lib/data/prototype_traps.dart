
import '../core/models/trap_coin.dart';

const prototypeTraps = <TrapCoinDefinition>[
  TrapCoinDefinition(
    id: 'snare_wire',
    name: 'Snare Wire',
    useMode: TrapUseMode.deployedOnly,
    triggerMode: TrapTriggerMode.automatic,
    eventType: TrapEventType.entry,
    deploymentCost: TrapActivationCost(type: TrapCostType.none),
    reactiveCost: TrapActivationCost(type: TrapCostType.none),
    persistentAfterTrigger: false,
    description:
        'DEPLOY ONLY · Exact-hex hidden Trap · 0 ALN. Automatically triggers on allied or enemy Beings entering its hex and disables MOVE for 1 round. No damage.',
  ),
  TrapCoinDefinition(
    id: 'guardian_veil',
    name: 'Guardian Veil',
    useMode: TrapUseMode.reactiveOnly,
    triggerMode: TrapTriggerMode.manualConfirm,
    eventType: TrapEventType.attack,
    deploymentCost: TrapActivationCost(type: TrapCostType.none),
    reactiveCost: TrapActivationCost(
      type: TrapCostType.allanEnergy,
      amount: 2,
    ),
    persistentAfterDecline: true,
    description:
        'BATTLE TRAY ACTIVATION ONLY · 2 ALN. Optional reaction that blocks the next eligible direct attack against the Player.',
  ),
  // Legacy compatibility definition for saved pre-Power-Coin sessions and
  // their regression fixtures. New trays expose only power:ipo_ipo.
  TrapCoinDefinition(
    id: 'ipo_ipo',
    name: 'Ipo-ipo',
    useMode: TrapUseMode.deployedOnly,
    triggerMode: TrapTriggerMode.manualConfirm,
    eventType: TrapEventType.entry,
    deploymentCost: TrapActivationCost(type: TrapCostType.allanEnergy, amount: 2),
    reactiveCost: TrapActivationCost(type: TrapCostType.none),
    persistentAfterDecline: true,
    persistentAfterTrigger: false,
    description:'LEGACY SESSION COMPATIBILITY ONLY. New Battle Trays use the 4-ALN Ipo-ipo Power Coin.',
  ),
];
