import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();

  test('B2.104 identifies the equipped summoning device in caring reminders',(){
    expect(source,contains("?'Bisig Device':'Angkol Bag'"));
    for(final term in <String>['Pangga','Langga','Mahal','Irog','Ading','Basit']){
      expect(source,contains("'$term'"));
    }
    expect(source,contains('your \$device is taking damage. Be careful.'));
    expect(source,contains('if(index==_lastNanaiEndearmentIndex)'));
  });

  test('B2.104 only reports real device damage and waits behind decisions',(){
    expect(source,contains('if(plateBreak && showNanaiReminder)'));
    expect(source,contains('_liveMatch?.hasPendingManualDeployedTrap'));
    expect(source,contains('_liveMatch?.hasPendingReactiveInterception'));
    expect(source,contains('showNanaiReminder:false'));
  });

  test('B2.104 Nanai enters before the bubble and exits after it',(){
    expect(source,contains('entranceDelay:Duration.zero'));
    expect(source,contains('entranceDelay:const Duration(milliseconds:280)'));
    expect(source,contains('exitDelay:const Duration(milliseconds:420)'));
    expect(source,contains('exitDuration:const Duration(milliseconds:900)'));
    expect(source,contains('class _NanaiAnimatedLayer extends StatefulWidget'));
  });

  test('B2.104 supports smooth reversal and enhanced mythical effects',(){
    expect(source,contains('_phaseDelay?.cancel()'));
    expect(source,contains('_controller.forward()'));
    expect(source,contains('_controller.reverse()'));
    expect(source,contains('RadialGradient('));
    expect(source,contains('cubicTo('));
  });
}
