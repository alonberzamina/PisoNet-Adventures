import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();

  test('B2.103 uses one reusable ten-second Nanai decision timer',(){
    expect(source,contains('void _syncNanaiDecisionTimer(String? decisionKey)'));
    expect(source,contains('_nanaiDecisionSeconds=10'));
    expect(source,contains("FilledButton(onPressed:onActivate,child:Text('ACTIVATE (\${decisionSeconds??10})'))"));
    expect(source,contains("child:Text('\${decisionSeconds}s'"));
  });

  test('B2.103 current Trap and Power decisions inherit default decline',(){
    expect(source,contains("decisionKey.startsWith('guardian_veil:')"));
    expect(source,contains("decisionKey.startsWith('trap:')"));
    expect(source,contains('_resolveGuardianVeil(false,timedOut:true)'));
    expect(source,contains('_resolvePendingDeployedTrap(false,timedOut:true)'));
  });

  test('B2.103 timeout resolves once, spends no activation cost, and reports expiry',(){
    expect(source,contains('if(_nanaiDecisionResolving)return;'));
    expect(source,contains('_nanaiDecisionResolving=true'));
    expect(source,contains('Decision time expired.'));
    expect(source,contains('match.declinePendingDeployedTrap()'));
    expect(source,contains('match.declineReactiveTrapWindow()'));
  });
}
