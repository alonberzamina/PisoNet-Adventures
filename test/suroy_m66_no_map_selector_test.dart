import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M66 encounter choice does not expose implementation map selection', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_screen.dart',
    ).readAsStringSync();

    expect(source.contains('CHOOSE MAP'), isFalse);
    expect(source.contains('MAP SELECT'), isFalse);
    expect(source.contains('COURT 15'), isFalse);
    expect(source.contains('SIQUIJOR MAP'), isFalse);
  });
}
