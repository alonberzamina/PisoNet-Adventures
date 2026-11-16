import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

BattleBeingInstance unit(String id, String owner, int zone, String instance) {
  final being = prototypeBeings.firstWhere((b) => b.id == id);
  final profile = combatProfileFor(id);
  return BattleBeingInstance(instanceId: instance, ownerId: owner, being: being, zoneIndex: zone, hp: profile.maxHp, maxHp: profile.maxHp);
}

void main() {
  test('B2.60 Tiyanak profile and clean assets exist', () {
    final tiyanak = prototypeBeings.firstWhere((b) => b.id == 'tiyanak');
    final profile = combatProfileFor('tiyanak');
    expect(tiyanak.primaryBiome.index, 0); // Village
    expect(profile.move, 1);
    expect(profile.maxHp, 39);
    expect(profile.attacks.firstWhere((a) => a.id == 'tiyanak_kagat').damage, 10);
    expect(profile.attacks.map((a) => a.id), containsAll(['tiyanak_kagat','tiyanak_tae_throw','tiyanak_cry']));
    expect(File('assets/coins/tiyanak.png').existsSync(), isTrue);
    expect(File('assets/beings/tiyanak.png').existsSync(), isTrue);
  });

  test('Tiyanak can jump to a zone occupied by an ally', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment);
    final tiyanak = unit('tiyanak','player_a',0,'t');
    final ally = unit('aswang','player_a',2,'a');
    match.activeBeings.addAll([tiyanak, ally]);
    match.round = 2;
    match.selectBattleBeing(tiyanak);
    expect(match.canSelectedBeingUseSpecialZoneMove(2), isTrue);
    expect(match.moveSelectedToZone(2).ok, isTrue);
    expect(match.activeBeings.firstWhere((b)=>b.instanceId=='t').zoneIndex, 2);
  });

  test('Cry opens Tiyanak zone to allied movement for current turn', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment);
    match.round = 2;
    final tiyanak = unit('tiyanak','player_a',2,'t');
    final ally = unit('duwende','player_a',0,'a');
    match.activeBeings.addAll([tiyanak, ally]);
    match.selectBattleBeing(tiyanak);
    match.selectAttack(combatProfileFor('tiyanak').attacks.firstWhere((a)=>a.id=='tiyanak_cry'));
    expect(match.activateTiyanakCry().ok, isTrue);
    match.selectBattleBeing(ally);
    expect(match.canSelectedBeingUseSpecialZoneMove(2), isTrue);
  });

  test('B2.60 source keeps approved 12/12 tray and enabled Ipo-ipo enemy entry', () {
    final state = File('lib/app/app_state.dart').readAsStringSync();
    final controller = File('lib/features/dula/domain/dula_match_controller.dart').readAsStringSync();
    expect(state, contains("'being:aswang': 2"));
    expect(state, contains("'being:duwende': 1"));
    expect(state, contains("'being:tiyanak': 1"));
    expect(controller, contains("item.trap.id == 'ipo_ipo'"));
    expect(controller, contains('item.ownerId != enteringBeing.ownerId'));
  });
}
