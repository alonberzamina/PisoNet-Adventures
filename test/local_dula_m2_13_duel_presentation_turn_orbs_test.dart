import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  test('M2.13 holds both Courts for the synchronized duel introduction',(){
    final session=File(
      'lib/features/dula/local/local_dula_lan_session.dart',
    ).readAsStringSync();
    final court=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(session,contains(
      'battleIntroDuration = Duration(milliseconds: 4500)',
    ));
    expect(session,contains(
      '_battleStartDelayTimer = Timer(battleIntroDuration',
    ));
    expect(court,contains('_LocalDulaIntroOverlayState'));
    expect(court,contains("const Text('HANDA NA'"));
    expect(court,contains("const Text('DULA!'"));
  });

  test('M2.13 gives fresh turn orbs only to the active physical player',(){
    final court=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    final displayActions=court.split('int get _displayActions').last
        .split('bool get _displayMayaTurn').first;
    expect(displayActions,contains('if(!_resourceHudOwnTurn)return 0'));
    expect(displayActions,contains('return match.currentActionsRemaining'));
    expect(displayActions,isNot(contains('match.playerAActions')));
    expect(displayActions,isNot(contains('match.playerBActions')));
    expect(court,contains(
      'showTurnOrbs:!_isNetworkCourt || _resourceHudOwnTurn',
    ));
    expect(court,contains('if(showTurnOrbs) Tooltip('));
  });

  test('M2.13 announces only host-confirmed actions and turn changes',(){
    final court=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(court,isNot(contains('SENT TO HOST ·')));
    expect(court,contains('_localDulaPublicMessage('));
    expect(court,contains("'pass'=>action['timedOut']==true"));
    expect(court,contains("?'\$actor RUNS OUT OF TIME'"));
    expect(court,contains(":'\$actor ENDS THE TURN'"));
    expect(court,contains('_runTurnTransition(beforePlayerId,beforeRound)'));
    expect(court,contains('visiblePendingVeil=pendingVeil &&'));
    expect(court,contains('visiblePendingTrap=pendingTrap &&'));
  });

  test('M2.13 Guardian Veil uses only the defending-device outline glow',(){
    final court=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(court,contains('ImageFiltered('));
    expect(court,contains('ui.ImageFilter.blur('));
    expect(court,contains('deviceArt(tint:const Color(0xFF78F0C2))'));
    expect(court,isNot(contains("text:'GUARDIAN VEIL · BLOCKED'")));
    expect(court,isNot(contains('final diamond=Path()')));
  });
}
