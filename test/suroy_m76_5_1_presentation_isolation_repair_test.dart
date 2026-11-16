import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.15 copied Being runtime remains inside Suroy presentation', () {
    final wrapper = File(
      'lib/features/suroy/presentation/suroy_endgame_being_figure.dart',
    ).readAsStringSync();
    final runtime = File(
      'lib/features/suroy/presentation/being_runtime/being_battle_art.dart',
    ).readAsStringSync();

    expect(wrapper, contains("import 'being_runtime/being_battle_art.dart';"));
    expect(wrapper, contains('SuroyBeingBattleFigure('));
    expect(runtime, contains('class SuroyBeingBattleFigure extends StatefulWidget'));
    expect(runtime, isNot(contains('/features/dula/')));
    expect(runtime, isNot(contains('/dula/presentation/')));
  });
}
