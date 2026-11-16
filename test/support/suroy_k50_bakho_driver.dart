import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';

/// Clear actually visible reinforcements through real legal attacks before
/// the existing boss-defeat cinematic checks. Never rewrites runtime state.
Future<int> clearK50BakhoSummons(WidgetTester tester, String attackerId) async {
  for(var frame=0;frame<45;frame++) {await tester.pump(const Duration(milliseconds:50));}
  var defeated=0;
  for(var step=0;step<3;step++) {
    final court=tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
    final targets=court.beings.where((b)=>b.hp>0 &&
      b.instanceId.startsWith('gaba_book1.tiyanak.bakho.')).toList();
    if(targets.isEmpty)break;
    final attacker=court.beings.singleWhere((b)=>b.instanceId==attackerId);
    targets.sort((a,b)=>SuroyHexRules.distance(attacker.hex,a.hex)
        .compareTo(SuroyHexRules.distance(attacker.hex,b.hex)));
    final target=targets.first;
    expect(SuroyHexRules.distance(attacker.hex,target.hex),lessThanOrEqualTo(2));
    expect(await court.controls.onAttackRequested!(attackerId,
      'tikbalang_branch_throw',target.instanceId,target.hex),isTrue);
    await tester.pump(const Duration(milliseconds:100));
    final after=tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
    expect(after.defeatedGabaInstanceIds,contains(target.instanceId));
    defeated++;
  }
  return defeated;
}
