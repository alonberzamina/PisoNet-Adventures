import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main(){
  test('one Manananggal coin creates adjacent linked upper and lower figures',(){
    final match=DulaMatchController(
      ruleset:DulaRuleset.allanDeployment,
      courtDefinition:BibayCourtManifest.byId(HexEngagementRules.courtId),
      beingTrayQuantities:const <String,int>{'manananggal':1},
    )..playerAAllanEnergy=5;
    final being=prototypeBeings.firstWhere((b)=>b.id=='manananggal');
    final lowerHex=HexEngagementRules.globalHexAt(1,1);
    match.selectCoin(being);
    expect(match.summonSelectedCoin(destinationHex:lowerHex).ok,isTrue);
    expect(match.activeBeings,hasLength(2));
    final state=match.manananggalSplitBodies.values.single;
    expect(state.sharedHp,100);
    expect(match.exactHexByBeingInstance[state.lowerInstanceId],lowerHex);
    final upperHex=match.exactHexByBeingInstance[state.upperInstanceId]!;
    expect(HexEngagementRules.distance(lowerHex,upperHex),1);
    expect(match.isManananggalLowerBody(state.lowerInstanceId),isTrue);
  });
}
