import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  final court=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();
  final legacy=File(
    'test/b2_102_unified_nanai_feedback_test.dart',
  ).readAsStringSync();

  test('M2.13.1 keeps Local Dula decisions private and feedback shared',(){
    expect(court,contains(
      'final visiblePendingVeil=pendingVeil && networkOwnsPendingDecision',
    ));
    expect(court,contains(
      'final visiblePendingTrap=pendingTrap && networkOwnsPendingDecision',
    ));
    expect(court,contains(
      'final showNanai=widget.tutorialMode || visiblePendingTrap ||',
    ));
    expect(court,contains(
      'visiblePendingVeil || runtimeMessage!=null || _tenSecondWarningActive',
    ));
    expect(court,contains('_localDulaPublicMessage('));
  });

  test('M2.13.1 retires the unrestricted pending-decision contract',(){
    const retired=
        'final showNanai=widget.tutorialMode || pendingTrap || pendingVeil ||';
    const retiredExpectation=
        "expect(source,contains('final showNanai=widget.tutorialMode || pendingTrap || pendingVeil || runtimeMessage!=null || _tenSecondWarningActive'))";
    expect(court,isNot(contains(retired)));
    expect(legacy,contains('visiblePendingTrap'));
    expect(legacy,isNot(contains(retiredExpectation)));
  });
}
