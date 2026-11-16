import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

BattleBeingInstance unit(String beingId,int zone){
  final being=prototypeBeings.firstWhere((candidate)=>candidate.id==beingId);
  return BattleBeingInstance(
    instanceId:'test-$beingId',ownerId:'player_a',being:being,
    zoneIndex:zone,hp:70,maxHp:100,
  );
}

void main(){
  test('Duwende has approved Village and Forest dual affinity',(){
    final d=prototypeBeings.firstWhere((being)=>being.id=='duwende');
    expect(d.effectiveAffinityBiomes.map((biome)=>biome.name).toSet(),{'village','forest'});

    final biringan=DulaMatchController(courtDefinition:CourtRegistry.biringanCourt03);
    expect(biringan.beingHasZoneAffinity(unit('duwende',0)),isTrue); // Ancient Balete Forest
    expect(biringan.beingHasZoneAffinity(unit('duwende',1)),isTrue); // Vanishing Road
    expect(biringan.beingHasZoneAffinity(unit('duwende',2)),isFalse); // Hidden City/Clearing
    expect(biringan.beingHasZoneAffinity(unit('duwende',4)),isFalse); // Vanishing Cemetery/Enchanted
  });

  test('Davao affinity follows environment data rather than zone index',(){
    final match=DulaMatchController(courtDefinition:CourtRegistry.davaoCourt02);
    expect(match.beingHasZoneAffinity(unit('tikbalang',0)),isTrue); // Tropical Rainforest
    expect(match.beingHasZoneAffinity(unit('tikbalang',1)),isFalse); // Settlement
    expect(match.beingHasZoneAffinity(unit('aswang',1)),isTrue); // Settlement
    expect(match.beingHasZoneAffinity(unit('sirena',2)),isTrue); // Mountain Lake
    expect(match.beingHasZoneAffinity(unit('sirena',3)),isFalse); // Volcanic Clearing
  });

  test('Sirena accepts Coast and Water but not arbitrary zone positions',(){
    final siquijor=DulaMatchController(courtDefinition:CourtRegistry.siquijorCourt01);
    expect(siquijor.beingHasZoneAffinity(unit('sirena',3)),isTrue); // Coast
    expect(siquijor.beingHasZoneAffinity(unit('sirena',4)),isTrue); // Water

    final biringan=DulaMatchController(courtDefinition:CourtRegistry.biringanCourt03);
    expect(biringan.beingHasZoneAffinity(unit('sirena',3)),isTrue); // Mirror River
    expect(biringan.beingHasZoneAffinity(unit('sirena',4)),isFalse); // Vanishing Cemetery
  });
}
