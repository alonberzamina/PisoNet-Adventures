
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/home/domain/dev_match_config_store.dart';
import 'package:pisonet_adventures/features/home/domain/dev_tray_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    DevTrayRulesStore.clearRuntimeCacheForTest();
    DevMatchConfigStore.clearRuntimeCacheForTest();
  });

  test('M3.5 restores all six Dev settings including format', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      DevTrayRulesStore.persistenceKey: jsonEncode(<String, int>{
        'initialEnergy': 5,
        'energyGainPerRound': 2,
        'maxMoveOrAttackPerBeing': 3,
        'maxActionsPerTurn': 5,
        'maxSummonedBeingsPerGame': 5,
        'battleTrayCoinLimit': 8,
      }),
    });
    DevTrayRulesStore.clearRuntimeCacheForTest();

    await DevTrayRulesStore.restorePersisted();

    final rules = DevTrayRulesStore.current;
    expect(rules.initialEnergy, 5);
    expect(rules.energyGainPerRound, 2);
    expect(rules.maxMoveOrAttackPerBeing, 3);
    expect(rules.maxActionsPerTurn, 5);
    expect(rules.maxSummonedBeingsPerGame, 5);
    expect(rules.battleTrayCoinLimit, 8);
  });

  test('M3.5 invalid persisted rule values fall back safely', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      DevTrayRulesStore.persistenceKey: jsonEncode(<String, int>{
        'initialEnergy': 99,
        'energyGainPerRound': 99,
        'maxMoveOrAttackPerBeing': 99,
        'maxActionsPerTurn': 99,
        'maxSummonedBeingsPerGame': 99,
        'battleTrayCoinLimit': 99,
      }),
    });
    DevTrayRulesStore.clearRuntimeCacheForTest();

    await DevTrayRulesStore.restorePersisted();

    expect(DevTrayRulesStore.current.initialEnergy, 3);
    expect(DevTrayRulesStore.current.energyGainPerRound, 1);
    expect(DevTrayRulesStore.current.maxMoveOrAttackPerBeing, 2);
    expect(DevTrayRulesStore.current.maxActionsPerTurn, 3);
    expect(DevTrayRulesStore.current.maxSummonedBeingsPerGame, 3);
    expect(DevTrayRulesStore.current.battleTrayCoinLimit, 12);
  });

  test('M3.5 save persists settings and reset persists defaults', () async {
    await DevTrayRulesStore.restorePersisted();

    DevTrayRulesStore.save(
      const DevTrayRules(
        initialEnergy: 4,
        energyGainPerRound: 2,
        maxMoveOrAttackPerBeing: 2,
        maxActionsPerTurn: 4,
        maxSummonedBeingsPerGame: 4,
        battleTrayCoinLimit: 5,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 80));

    DevTrayRulesStore.clearRuntimeCacheForTest();
    await DevTrayRulesStore.restorePersisted();
    expect(DevTrayRulesStore.current.battleTrayCoinLimit, 5);
    expect(DevTrayRulesStore.current.initialEnergy, 4);

    DevTrayRulesStore.reset();
    await Future<void>.delayed(const Duration(milliseconds: 80));

    DevTrayRulesStore.clearRuntimeCacheForTest();
    await DevTrayRulesStore.restorePersisted();
    expect(DevTrayRulesStore.current.battleTrayCoinLimit, 12);
    expect(DevTrayRulesStore.current.initialEnergy, 3);
  });

  test('M3.5 selected Dev Court persists independently', () async {
    final courts = BibayCourtManifest.devDulaCourts;
    expect(courts, isNotEmpty);
    final chosen = courts.length > 1 ? courts.elementAt(1) : courts.first;

    await DevMatchConfigStore.saveCourt(chosen.id);
    DevMatchConfigStore.clearRuntimeCacheForTest();
    await DevMatchConfigStore.restoreCourt();

    expect(DevMatchConfigStore.selectedCourtId, chosen.id);
  });

  test('M3.5 invalid Court restore falls back to Court 15', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      DevMatchConfigStore.courtPersistenceKey: 'future-court-not-playable',
    });
    DevMatchConfigStore.clearRuntimeCacheForTest();

    await DevMatchConfigStore.restoreCourt();

    expect(
      DevMatchConfigStore.selectedCourtId,
      BibayCourtManifest.siquijorHexCourt15.id,
    );
  });

  test('M3.5 Dev Tray restores rules/court before per-format loadout', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    final rules = source.indexOf('await DevTrayRulesStore.restorePersisted();');
    final court = source.indexOf('await DevMatchConfigStore.restoreCourt();');
    final loadout = source.indexOf('await DevTestTrayStore.restorePersisted();');

    expect(rules, greaterThanOrEqualTo(0));
    expect(court, greaterThan(rules));
    expect(loadout, greaterThan(court));
    expect(
      source,
      contains('_selectedCourtId = DevMatchConfigStore.selectedCourtId;'),
    );
    expect(
      source,
      contains('DevMatchConfigStore.saveCourt(value);'),
    );
    expect(source, contains('_ensureDevTrayFilled();'));
  });

  test('M3.5 persistence keys remain Dev-only', () {
    final appState = File('lib/app/app_state.dart').readAsStringSync();
    expect(appState, isNot(contains(DevTrayRulesStore.persistenceKey)));
    expect(
      appState,
      isNot(contains(DevMatchConfigStore.courtPersistenceKey)),
    );
  });
}
