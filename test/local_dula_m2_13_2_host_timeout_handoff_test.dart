import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  final session=File(
    'lib/features/dula/local/local_dula_lan_session.dart',
  ).readAsStringSync();
  final court=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('M2.13.2 host stamps timeout PASS with the active player',(){
    final method=session.split(
      'LocalDulaSyncAction? submitAuthoritativeTurnTimeout()',
    ).last.split('LocalDulaSyncAction? takePendingRemoteAction()').first;
    expect(method,contains(
      "final activePlayerId = current.state['currentPlayerId'] as String?",
    ));
    expect(method,contains('playerId: activePlayerId'));
    expect(method,contains('kind: LocalDulaSyncActionKind.pass'));
    expect(method,contains("'timedOut': true"));
    expect(method,contains('expectedRevision: current.revision'));
    expect(method,contains('pendingRemoteActions.add(action)'));
  });

  test('M2.13.2 timeout uses authority path instead of host identity',(){
    final timer=court.split('void _startLiveTurnTimer').last
        .split('@override\n  void didChangeAppLifecycleState').first;
    expect(timer,contains(
      'networkSession?.submitAuthoritativeTurnTimeout();',
    ));
    expect(timer,isNot(contains(
      '_submitLocalDulaBasicAction(LocalDulaSyncActionKind.pass);',
    )));
    expect(court,contains("?'\$actor RUNS OUT OF TIME'"));
  });

  test('M2.13.2 timeout action IDs are revision and turn guarded',(){
    expect(session,contains(
      "'timeout-\$activePlayerId-\${current.revision}-\$authoritativeTurnSequence'",
    ));
    expect(session,contains('_committedActionIds.contains(action.actionId)'));
    expect(session,contains('action.expectedRevision != current.revision'));
    expect(session,contains('authoritativeTurnSequence++'));
  });
}
