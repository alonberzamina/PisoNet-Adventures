import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_match_rules.dart';

void main() {
  test('approved Host Match Settings include the Battle Tray coin limit', () {
    const rules = LocalDulaMatchRules.defaults;
    expect(rules.battleTrayCoinLimit, 5);
    expect(LocalDulaMatchRules.allowedBattleTrayCoinLimit, <int>[5, 8, 12]);
    expect(rules.copyWith(battleTrayCoinLimit: 8).battleTrayCoinLimit, 8);
    expect(rules.copyWith(battleTrayCoinLimit: 12).valid, isTrue);
  });

  test('Host lobby requires setup before room creation', () {
    final source = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    expect(source, contains("'HOST MATCH SETUP'"));
    expect(source, contains("label: 'CREATE ROOM'"));
    expect(source, contains('onPressed: canCreate ? _createConfiguredHostRoom : null'));
    expect(source, contains('_hostMatchRules.battleTrayCoinLimit'));
    expect(source, contains('_hostCourtId != null'));
    expect(source, contains('manifest.trayCount == requiredCoins'));
    expect(source, contains("_matchRuleRow('BATTLE TRAY COIN LIMIT'"));
    expect(source, contains("'TRAY LIMIT LOCKED WHEN ROOM WAS CREATED'"));
    expect(source, contains("label: 'COURT LOCKED BY HOST'"));
  });

  test('Host screen no longer auto-opens a room on initial entry', () {
    final source = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        'if (_activeRole == LocalDulaRole.join) {\n'
        '        session.discoverNearby(player: _manifest);\n'
        '      }',
      ),
    );
    expect(source, isNot(contains("label:'CREATE QUICK 5 ROOM'")));
  });

  test('configured room hands explicit rules and Court to LAN session', () {
    final lobby = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();
    final session = File(
      'lib/features/dula/local/local_dula_lan_session.dart',
    ).readAsStringSync();

    expect(lobby, contains('matchRules: _hostMatchRules'));
    expect(lobby, contains('courtId: court'));
    expect(session, contains('LocalDulaMatchRules selectedMatchRules=LocalDulaMatchRules.defaults'));
    expect(session, contains('LocalDulaMatchRules? matchRules'));
    expect(session, contains('selectedMatchRules = resolvedRules'));
  });
}
