import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final account = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();

  test('Account identity is dynamic and never baked into scaffold artwork', () {
    expect(account, contains('final ImageProvider? avatar'));
    expect(account, contains('PlayerMedallion(avatar: avatar'));
    expect(account, contains("this.playerName = 'LOCAL PLAYER'"));
    expect(account, contains("this.playerId = '0000-0000'"));
    expect(account, isNot(contains('account_landscape_scaffold.png')));
    expect(account, isNot(contains('_AccountLandscapeExact')));
  });

  test('Account uses the shared responsive specification for every orientation', () {
    expect(account, contains('PisonetResponsiveSpec.fromConstraints'));
    expect(account, contains('final landscape = spec.isLandscape'));
    expect(account, contains('PisonetLayoutClass.tabletPortrait'));
    expect(account, contains('crossAxisCount: landscape ? 4 : 2'));
  });

  test('approved Account destinations and records remain available', () {
    for (final label in ['PLAYER PROFILE', 'DULA RECORD', 'ACHIEVEMENTS', 'MANAGE ACCOUNT']) {
      expect(account, contains("label: '$label'"));
    }
    for (final mode in ['RANKED', 'UNRANKED', 'DIRECT', 'LOCAL / WI-FI', 'VS AI']) {
      expect(account, contains("'$mode'"));
    }
  });
}
