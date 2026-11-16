import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.15 Suroy Being wrapper uses its own copied animation runtime', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_endgame_being_figure.dart',
    ).readAsStringSync();

    expect(source, contains("import 'being_runtime/being_battle_art.dart';"));
    expect(source, contains('class SuroyEndgameBeingFigure extends StatelessWidget'));
    expect(source, contains('return SuroyBeingBattleFigure('));
    expect(source, contains('beingId: beingId'));
    expect(source, contains('facesRight: true'));
    expect(source, contains('summonOnMount: true'));
    expect(source, contains('size: size'));
    expect(source, isNot(contains('/dula/')));
    expect(source, isNot(contains('ApprovedProductionBeingFigure')));
    expect(source, isNot(contains('Image.asset(')));
  });
}
