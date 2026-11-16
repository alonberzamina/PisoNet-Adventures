import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M19.2 completes arranged-match interaction states', () {
    final source = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();

    expect(source, contains("label: 'CREATE DIRECT MATCH'"));
    expect(source, contains("SelectableText('PISO-2718'"));
    expect(source, contains("label: 'JOIN WITH CODE'"));
    expect(source, contains('class CourtSelectionPlaceholder extends StatefulWidget'));
    expect(source, contains('selectedCourt == court.\$1'));
    expect(source, contains("label: selectedCourt == null ? 'SELECT A COURT' : 'CONFIRM \$selectedCourt'"));
    expect(source, contains("label: opponentReady ? 'BEGIN DULA' : 'WAITING FOR OTHER PLAYER'"));
    expect(source, contains("label: opponentReady ? 'RESET OPPONENT PREVIEW' : 'PREVIEW OPPONENT READY'"));
    expect(source, contains("const Text('DEVELOPMENT PREVIEW ONLY'"));
    expect(source, contains("mode: 'DIRECT MATCH', courtSelectable: true"));
  });
}
