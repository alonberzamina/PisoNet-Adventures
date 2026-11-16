import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M9 exposes the Court15 prototype from the existing Suroy screen', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(
      source.contains(
        "import '../../suroy/presentation/suroy_endgame_court_screen.dart';",
      ),
      isTrue,
    );
    expect(source.contains("label: 'ENDGAME PROTOTYPE'"), isTrue);
    expect(source.contains('const SuroyEndgameCourtScreen()'), isTrue);
  });
}
