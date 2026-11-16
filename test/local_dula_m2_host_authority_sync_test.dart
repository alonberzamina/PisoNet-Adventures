import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_lan_session.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_match_sync.dart';

const _hostPlayer = LocalDulaPlayerManifest(
  name: 'MAYA',
  trayCount: 12,
  trayFingerprint: 'maya-tray',
  summoningDevice: 'Lakan Parol',
);

const _joiningPlayer = LocalDulaPlayerManifest(
  name: 'DIEGO',
  trayCount: 12,
  trayFingerprint: 'diego-tray',
  summoningDevice: 'Bantay Shell',
);

Future<void> _waitFor(bool Function() condition, [String phase='M2 state']) async {
  final deadline = DateTime.now().add(const Duration(seconds: 8));
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('Timed out waiting for Local Dula $phase.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

Map<String, Object?> _state(String player, int actions) => <String, Object?>{
      'courtId': 'siquijor_hex_15',
      'currentPlayerId': player,
      'round': 2,
      'actionsRemaining': actions,
    };

void main() {
  test('M2 host authority accepts one ordered action exactly once', () {
    final authority = LocalDulaMatchAuthority(_state('player_a', 3));
    const action = LocalDulaSyncAction(
      actionId: 'player_a-0-1',
      playerId: 'player_a',
      expectedRevision: 0,
      kind: LocalDulaSyncActionKind.pass,
    );

    final accepted = authority.apply(
      action,
      (_, _) => _state('player_b', 3),
    );
    expect(accepted.accepted, isTrue);
    expect(authority.snapshot.revision, 1);
    expect(authority.snapshot.state['currentPlayerId'], 'player_b');

    final duplicate = authority.apply(action, (_, _) => _state('player_a', 3));
    expect(duplicate.type, LocalDulaSyncDecisionType.duplicate);
    expect(authority.snapshot.revision, 1);
  });

  test('M2 host authority rejects stale and out-of-turn actions', () {
    final authority = LocalDulaMatchAuthority(_state('player_a', 3));
    final wrongPlayer = authority.apply(
      const LocalDulaSyncAction(
        actionId: 'player_b-0-1',
        playerId: 'player_b',
        expectedRevision: 0,
        kind: LocalDulaSyncActionKind.move,
      ),
      (_, _) => _state('player_b', 2),
    );
    expect(wrongPlayer.type, LocalDulaSyncDecisionType.wrongPlayer);

    final stale = authority.apply(
      const LocalDulaSyncAction(
        actionId: 'player_a-old',
        playerId: 'player_a',
        expectedRevision: 7,
        kind: LocalDulaSyncActionKind.summon,
      ),
      (_, _) => _state('player_a', 2),
    );
    expect(stale.type, LocalDulaSyncDecisionType.staleRevision);
  });

  test('M2 snapshot fingerprint is stable and rejects corruption', () {
    final first = LocalDulaAuthoritativeSnapshot(
      revision: 0,
      state: <String, Object?>{'round': 1, 'currentPlayerId': 'player_a'},
    );
    final second = LocalDulaAuthoritativeSnapshot(
      revision: 0,
      state: <String, Object?>{'currentPlayerId': 'player_a', 'round': 1},
    );
    expect(first.fingerprint, second.fingerprint);

    final corrupted = Map<String, dynamic>.from(first.toJson())
      ..['fingerprint'] = 'bad-state';
    expect(
      () => LocalDulaAuthoritativeSnapshot.fromJson(corrupted),
      throwsFormatException,
    );
  });

  test('M2 transports host snapshot, joining intent, commit, and recovery', () async {
    final host = LocalDulaLanSession();
    final joining = LocalDulaLanSession();
    addTearDown(() async {
      await joining.close();
      await host.close();
    });

    await host.startHosting(
      player: _hostPlayer,
      fixedRoomCode: 'SYNC20',
      enableDiscovery: false,
    );
    await joining.joinHost(
      player: _joiningPlayer,
      address: InternetAddress.loopbackIPv4.address,
      port: host.hostPort!,
      code: 'SYNC20',
    );
    await _waitFor(() => host.isConnected && joining.isConnected,'M2 connection');
    host.proposeCourt('siquijor_hex_15');
    await _waitFor(() => joining.selectedCourt == 'siquijor_hex_15','M2 Court proposal');
    joining.confirmCourt();
    await _waitFor(() => host.peerCourtConfirmed,'M2 Court confirmation');
    host.setReady(true);
    joining.setReady(true);
    await _waitFor(() => host.canBegin && joining.canBegin,'M2 Ready agreement');

    host.beginAuthoritativeMatch(_state('player_a', 3));
    await _waitFor(() => joining.matchRevision == 0,'initial authoritative snapshot');
    expect(joining.matchSnapshot?.fingerprint, host.matchSnapshot?.fingerprint);

    host.publishAuthoritativeSnapshot(_state('player_b', 3));
    await _waitFor(() => joining.matchRevision == 1,'revision 1 snapshot');
    final action = joining.submitMatchAction(
      LocalDulaSyncActionKind.move,
      payload: const <String, Object?>{'beingId': 'aswang-1', 'hex': 12},
    );
    expect(action, isNotNull);
    await _waitFor(() => host.pendingRemoteActions.isNotEmpty,'joining action intent');
    final received = host.takePendingRemoteAction();
    expect(received?.actionId, action?.actionId);
    expect(received?.expectedRevision, 1);

    host.publishAuthoritativeSnapshot(
      _state('player_b', 2),
      committedActionId: received?.actionId,
    );
    await _waitFor(() => joining.matchRevision == 2,'committed revision 2 snapshot');
    expect(joining.matchSnapshot?.committedActionId, action?.actionId);

    joining.matchSnapshot = LocalDulaAuthoritativeSnapshot(
      revision: 2,
      state: _state('player_a', 0),
    );
    joining.requestMatchRecovery();
    await _waitFor(
      () => joining.matchSnapshot?.fingerprint == host.matchSnapshot?.fingerprint,
      'authoritative recovery snapshot',
    );
    expect(joining.matchSnapshot?.fingerprint, host.matchSnapshot?.fingerprint);
  });

  test('M2 lobby exposes host-only Court sync start control', () {
    final source = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();
    expect(source, contains('BEGIN HOST COURT SYNC'));
    expect(source, contains('WAITING FOR HOST TO BEGIN'));
    expect(source, contains('HOST SYNC ACTIVE · REV'));
    expect(source, contains('beginAuthoritativeMatch'));
  });
}
