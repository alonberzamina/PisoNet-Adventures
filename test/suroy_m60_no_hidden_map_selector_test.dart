import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M60 Replay Court uses internal Siquijor map without player map selector', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    expect(source, contains('assets/courts/approved_siquijor_map_v2.png'));
    expect(source.contains('DropdownButton'), isFalse);
    expect(source.contains('choose map'), isFalse);
  });
}
