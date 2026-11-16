import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';
import 'package:pisonet_adventures/features/dula/presentation/court15_trap_presentation.dart';

void main() {
  test('M2.15.2 hides Ipo-ipo-disabled traps from their owner', () {
    final match = DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
      beingTrayQuantities: const <String, int>{'aswang': 1},
      trapTrayQuantities: const <String, int>{'snare_wire': 1},
      powerTrayQuantities: const <String, int>{'ipo_ipo': 1},
    );
    final snare = match.trapById('snare_wire')!;
    expect(
      match.deployTrap(
        playerId: 'player_a',
        trap: snare,
        zoneIndex: 1,
        globalHex: 7,
      ).ok,
      isTrue,
    );
    expect(
      Court15TrapPresentation.visibleOwnedTraps(match, 'player_a'),
      hasLength(1),
    );
    match.disabledTrapInstanceIds.add(match.deployedTraps.single.instanceId);
    expect(
      Court15TrapPresentation.visibleOwnedTraps(match, 'player_a'),
      isEmpty,
    );
  });

  test('M2.15.2 preserves hidden ownership while filtering disabled traps', () {
    final match = DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
      beingTrayQuantities: const <String, int>{'aswang': 1},
      trapTrayQuantities: const <String, int>{'snare_wire': 1},
      powerTrayQuantities: const <String, int>{},
    );
    expect(
      match.deployTrap(
        playerId: 'player_a',
        trap: match.trapById('snare_wire')!,
        zoneIndex: 1,
        globalHex: 7,
      ).ok,
      isTrue,
    );
    expect(
      Court15TrapPresentation.visibleOwnedTraps(match, 'player_b'),
      isEmpty,
    );
  });
}
