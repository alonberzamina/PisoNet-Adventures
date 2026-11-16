import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M19.3 requires a confirmed Court before arranged readiness', () {
    final source = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();

    expect(source, contains('class MatchPreparationScreen extends StatefulWidget'));
    expect(source, contains("selectedCourt == null ? 'COURT NOT SELECTED' : '\$selectedCourt SELECTED'"));
    expect(source, contains("selectedCourt == null ? 'SELECT COURT' : 'CHANGE COURT'"));
    expect(source, contains('widget.courtSelectable && selectedCourt == null ? null'));
    expect(source, contains("MutualReadyScreen(mode: widget.mode, court: selectedCourt ?? 'MATCHMAKING ASSIGNED')"));
    expect(source, contains("Text('\${widget.mode} · \${widget.court}'"));
  });
}
