import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M2.21.7.10 discovered legacy room mirrors parsed tray capacity into fallback rules', () {
    final source = File(
      'lib/features/dula/local/local_dula_lan_session.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    final parserStart = compact.indexOf('void_readAnnouncement');
    final parserEnd = compact.indexOf('void_acceptPeer', parserStart);
    expect(parserStart, greaterThanOrEqualTo(0));
    expect(parserEnd, greaterThan(parserStart));

    final parser = compact.substring(parserStart, parserEnd);

    expect(
      parser,
      contains(
        'finalfallbackRules=LocalDulaMatchRules.defaults.copyWith('
        'battleTrayCoinLimit:parsedTrayFormat.capacity,);',
      ),
    );
    expect(parser, contains('trayFormat:parsedTrayFormat,'));
    expect(parser, contains('matchRules:fallbackRules,'));
  });

  test('M2.21.7.10 does not restore contract discovery packet', () {
    final source = File(
      'lib/features/dula/local/local_dula_lan_session.dart',
    ).readAsStringSync().replaceAll(RegExp(r'\s+'), '');

    expect(source, contains("'type':'announce'"));
    expect(source, isNot(contains("'type':'announceContract'")));
  });
}
