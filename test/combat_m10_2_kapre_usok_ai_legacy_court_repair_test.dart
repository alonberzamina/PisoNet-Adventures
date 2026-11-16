import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_legal_action_enumerator.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

BattleBeingInstance _kapre(String id, int zone) {
  final being = prototypeBeings.firstWhere((item) => item.id == 'kapre');
  final profile = combatProfileFor('kapre');
  return BattleBeingInstance(
    instanceId: id,
    ownerId: 'player_a',
    being: being,
    zoneIndex: zone,
    hp: profile.maxHp,
    maxHp: profile.maxHp,
  );
}

void main() {
  test('legacy zone Court AI never enumerates hex-only Usok', () {
    final match = DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.siquijorCourt01,
      beingTrayQuantities: const <String, int>{'kapre': 1},
    )..round = 2;
    match.activeBeings.add(_kapre('maya-kapre', 2));

    final actions = const DulaLegalActionEnumerator().enumerate(
      match: match,
      playerId: 'player_a',
    );
    expect(
      actions.any((action) => action.attackId == 'kapre_smoke_burst'),
      isFalse,
    );
  });

  test('exact-hex Court AI retains complete seven-hex Usok actions', () {
    final match = DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
      beingTrayQuantities: const <String, int>{'kapre': 1},
    )..round = 2;
    final origin = HexEngagementRules.globalHexAt(1, 2);
    final kapre = _kapre('maya-kapre', origin ~/ 6);
    match.activeBeings.add(kapre);
    match.setBeingExactHex(kapre.instanceId, origin);

    final actions = const DulaLegalActionEnumerator().enumerate(
      match: match,
      playerId: 'player_a',
      courtHexes: List<int>.generate(HexEngagementRules.hexCount, (i) => i),
      beingHexByInstance: <String, int>{kapre.instanceId: origin},
    );
    expect(
      actions.any((action) => action.attackId == 'kapre_smoke_burst'),
      isTrue,
    );
  });
}
