
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late String source;
  late String compact;

  setUpAll(() {
    source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();
    compact = source.replaceAll(RegExp(r'\s+'), ' ');
  });

  test('M3.2.2 replaces old Active Rules summary with Test Match Settings', () {
    expect(
      source,
      contains('Widget _buildDevMatchSettingsPanel(BuildContext context)'),
    );
    expect(source, contains("'TEST MATCH SETTINGS'"));
    expect(source, isNot(contains('Widget _buildDevActiveRulesSummary(')));
    expect(source, isNot(contains("'ACTIVE DEV MATCH RULES'")));
  });

  test('M3.2.2 uses direct Dev Dula CTA instead of old summary wrapper', () {
    expect(source, contains('final dulaButton = rawDulaButton;'));
    expect(
      compact,
      contains("widget.testTray ? 'BEGIN TEST DULA' : 'DULA'"),
    );
    expect(
      source,
      isNot(contains('final dulaButton = widget.testTray ? Column(')),
    );
  });

  test('M3.2.2 settings panel shows all six active Dev rule values', () {
    for (final token in <String>[
      'rules.initialEnergy',
      'rules.energyGainPerRound',
      'rules.maxMoveOrAttackPerBeing',
      'rules.maxActionsPerTurn',
      'rules.maxSummonedBeingsPerGame',
      'rules.battleTrayCoinLimit',
    ]) {
      expect(source, contains(token), reason: token);
    }

    expect(source, contains("'TEST TRAY CHECK'"));
    expect(source, contains('devTrayReady'));
  });
}
