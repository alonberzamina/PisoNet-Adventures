import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M19 exposes arranged-match access and mutual-ready states', () {
    final source = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();

    expect(source, contains('class ArrangedMatchAccessScreen extends StatefulWidget'));
    expect(source, contains("const ArrangedMatchAccessScreen(mode: 'DIRECT MATCH')"));
    expect(source, contains("label: 'JOIN WITH CODE'"));
    expect(source, contains('LocalDulaLobbyScreen.host'));
    expect(source, contains('LocalDulaLobbyScreen.join'));
    expect(source, contains('class MutualReadyScreen extends StatefulWidget'));
    expect(source, contains("title: 'PLAYER STATUS'"));
    expect(source, contains("title: 'MATCH SUMMARY'"));
    expect(source, contains("label: opponentReady ? 'BEGIN DULA' : 'WAITING FOR OTHER PLAYER'"));
    expect(source, contains("_PreparationCheck(label: 'COURT CONFIRMED')"));
    expect(source, contains("widget.mode == 'RANKED' || widget.mode == 'UNRANKED' ? 'START MATCHMAKING' : 'CONFIRM READY'"));
  });
}

