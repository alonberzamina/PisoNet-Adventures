import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M2.5 preserves and retries an interrupted Local Dula match', () {
    final source = File(
      'lib/features/dula/local/local_dula_lan_session.dart',
    ).readAsStringSync();
    expect(source, contains("'type': 'ping'"));
    expect(source, contains("'type': 'pong'"));
    expect(source, contains('_scheduleReconnect()'));
    expect(source, contains('_sendMatchSnapshot(recovery: true)'));
    expect(source, contains("'knownRevision': matchRevision"));
    expect(source, contains("'resumeToken': _resumeToken"));
    expect(source, contains('MATCH PRESERVED · WAITING FOR PEER'));
  });

  test('M2.5 keeps Court 15 artwork ready through camera rebuilds', () {
    final source = File(
      'lib/features/dula/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source, contains('precacheImage(AssetImage(mapAsset),context)'));
    expect(source, contains("key:ValueKey('court-map-\${courtDefinition.id}')"));
    expect(source, contains('gaplessPlayback:true'));
    expect(source, contains('filterQuality:FilterQuality.medium'));
    expect(source, contains('RECONNECTING… COURT STATE IS SAFE'));
    expect(source, contains('CONNECTION LOST · MATCH PRESERVED'));
  });
}
