import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

String between(String source, String start, String end) {
  final startIndex = source.indexOf(start);
  expect(startIndex, isNonNegative, reason: 'Missing start marker: $start');
  final endIndex = source.indexOf(end, startIndex + start.length);
  expect(endIndex, isNonNegative, reason: 'Missing end marker: $end');
  return source.substring(startIndex, endIndex);
}

void main() {
  final source = File(
    'lib/features/dula/local/local_dula_lan_session.dart',
  ).readAsStringSync();

  test('M2.21.7.9 advertised tray-format helper is tolerant and strict', () {
    final helper = compact(
      between(
        source,
        'LocalDulaTrayFormat? _parseAdvertisedTrayFormat',
        'void _readAnnouncement',
      ),
    );

    expect(helper, contains('if(rawValue==null){'));
    expect(helper, contains('returnLocalDulaTrayFormat.quick5;'));

    expect(helper, contains("case'quick5':"));
    expect(helper, contains("case'5':"));
    expect(helper, contains("case'standard8':"));
    expect(helper, contains("case'8':"));
    expect(helper, contains("case'full12':"));
    expect(helper, contains("case'12':"));

    expect(helper, contains('default:returnnull;'));
    expect(
      helper,
      isNot(contains('orElse:()=>LocalDulaTrayFormat.quick5')),
    );
  });

  test('M2.21.7.9 discovery parser uses helper result without quick5 fallback', () {
    final parser = compact(
      between(
        source,
        'void _readAnnouncement',
        'void _acceptPeer',
      ),
    );

    expect(
      parser,
      contains(
        "finalrawTrayFormat=message['trayFormat'];"
        'finalparsedTrayFormat=_parseAdvertisedTrayFormat(rawTrayFormat);'
        'if(parsedTrayFormat==null)return;',
      ),
    );
    expect(parser, contains('trayFormat:parsedTrayFormat,'));
    expect(
      parser,
      isNot(contains('orElse:()=>LocalDulaTrayFormat.quick5')),
    );
  });

  test('M2.21.7.9 keeps host packet architecture unchanged', () {
    final responder = compact(
      between(
        source,
        'Future<void> _startDiscoveryResponder',
        'LocalDulaTrayFormat? _parseAdvertisedTrayFormat',
      ),
    );

    expect(responder, contains("'type':'announce'"));
    expect(responder, isNot(contains("'type':'announceContract'")));
    expect(responder, isNot(contains('PISONET_DIAG')));
  });
}
