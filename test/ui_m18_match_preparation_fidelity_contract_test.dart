import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M18 provides responsive mode tray and Court preparation sections', () {
    final source = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();

    expect(source, contains('class _MatchModeIdentityPanel extends StatelessWidget'));
    expect(source, contains('Expanded(child: modePanel)'));
    expect(source, contains('Column(children: [modePanel'));
    expect(source, contains("'LOCAL HOST' => 'CREATE MATCH'"));
    expect(source, contains("'LOCAL JOIN' => 'JOIN MATCH'"));
    expect(source, contains("'DIRECT MATCH' => 'DIRECT MATCH'"));
    expect(source, contains("courtSelectable ? 'COURT SELECTABLE' : 'COURT ASSIGNED'"));
    expect(source, contains("widget.courtSelectable ? selectedCourt == null ? 'SELECT COURT' : 'CHANGE COURT' : 'COURT ASSIGNED LATER'"));
    expect(source, contains("widget.mode == 'RANKED' || widget.mode == 'UNRANKED' ? 'START MATCHMAKING' : 'CONFIRM READY'"));
    expect(source, contains('height: 180'));
    expect(source, contains('Color(0xFF122127)'));
  });
}

