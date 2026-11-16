import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();

  test('B2.102 routes Court feedback and decisions through Nanai',(){
    expect(source,contains('final showNanai=widget.tutorialMode || visiblePendingTrap ||'));
    expect(source,contains('visiblePendingVeil || runtimeMessage!=null || _tenSecondWarningActive'));
    expect(source,contains('final visiblePendingVeil=pendingVeil && networkOwnsPendingDecision'));
    expect(source,contains('final visiblePendingTrap=pendingTrap && networkOwnsPendingDecision'));
    expect(source,isNot(contains(
      'final showNanai=widget.tutorialMode || pendingTrap || pendingVeil ||',
    )));
    expect(source,contains('GUARDIAN VEIL AVAILABLE · 2 ALN'));
    expect(source,contains('TRAP DECISION'));
    expect(source,contains('onActivate:aiOwnsPendingDecision'));
    expect(source,contains('final aiOwnsPendingDecision=_hasAiPendingDecision'));
    expect(source,contains("FilledButton(onPressed:onActivate,child:Text('ACTIVATE (\${decisionSeconds??10})'))"));
    expect(source,isNot(contains('class _TrapActivationPrompt')));
  });

  test('B2.102 includes approved invalid-action and remaining-action feedback',(){
    expect(source,contains('SUMMONING PHASE — Unable to MOVE until deployment ends.'));
    expect(source,contains('NOT ENOUGH ALN CHARGES.'));
    expect(source,contains('ONLY 1 TURN LEFT — You have one action remaining. Choose carefully.'));
  });

  test('B2.102 ten-second reminder fires once and embeds in active decisions',(){
    expect(source,contains('if(next==10)'));
    expect(source,contains('10 SECONDS LEFT — Finish your action or PASS now.'));
    expect(source,contains("child:const Text('10s'"));
    expect(source,contains('_tenSecondWarningActive=false'));
  });

  test('B2.102 keeps spatial damage and healing feedback on the battlefield',(){
    expect(source,contains('_floatingDamageByInstance'));
    expect(source,contains('_floatingHealByInstance'));
  });
}
