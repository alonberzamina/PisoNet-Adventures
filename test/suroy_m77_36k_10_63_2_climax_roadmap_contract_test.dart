import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_climax_milestone_contract.dart';

void main() {
  const catalog = SuroyBook1ClimaxMilestoneCatalog();

  test('K63.2 registers one complete ordered K64 through K73 roadmap', () {
    expect(SuroyBook1ClimaxMilestoneCatalog.definitions, hasLength(10));
    expect(
      SuroyBook1ClimaxMilestoneCatalog.definitions.keys.toList(),
      SuroyBook1ClimaxMilestone.values,
    );
    for (var index = 0;
        index < SuroyBook1ClimaxMilestone.values.length;
        index++) {
      final milestone = SuroyBook1ClimaxMilestone.values[index];
      final definition = catalog.definitionFor(milestone);
      expect(definition.milestone, milestone);
      expect(definition.id, 'M77.36K.10.${64 + index}');
      expect(definition.title, isNotEmpty);
      expect(definition.requiredOutcomes, isNotEmpty);
      expect(definition.deferredOutcomes, isNotEmpty);
      if (index == 0) {
        expect(definition.prerequisites, isEmpty);
      } else {
        expect(
          definition.prerequisites,
          <SuroyBook1ClimaxMilestone>[
            SuroyBook1ClimaxMilestone.values[index - 1],
          ],
        );
      }
    }
  });

  test('locked Story contract preserves the approved count and order', () {
    expect(SuroyBook1ClimaxLockedContract.roadmapMilestoneId,
        'M77.36K.10.63.2');
    expect(SuroyBook1ClimaxLockedContract.nanaiLastStandCueCount, 3);
    expect(SuroyBook1ClimaxLockedContract.nanaiCueIntent, hasLength(3));
    expect(SuroyBook1ClimaxLockedContract.baletePanelCount, 4);
    expect(SuroyBook1ClimaxLockedContract.baletePanelOrder, hasLength(4));
    expect(SuroyBook1ClimaxLockedContract.baletePanelOrder[0],
        contains('searches inside the old balete tree'));
    expect(SuroyBook1ClimaxLockedContract.baletePanelOrder[1],
        contains('old tied coin pouch'));
    expect(SuroyBook1ClimaxLockedContract.baletePanelOrder[2],
        contains('Gold Kaptan Coin'));
    expect(SuroyBook1ClimaxLockedContract.baletePanelOrder[3],
        contains('look sincerely at the Boy'));
  });

  test('Coin belongs to player choice, never trio-mounted presentation', () {
    expect(SuroyBook1ClimaxLockedContract.noCoinPresentationOnTrio, isTrue);
    expect(SuroyBook1ClimaxLockedContract.fogClearBelongsToNanaiAlitaptap,
        isTrue);
    expect(SuroyBook1ClimaxLockedContract.boyRefusesAutomaticTribute, isTrue);
    expect(SuroyBook1ClimaxLockedContract.playerPerformsTributeFromBattleTray,
        isTrue);
    expect(SuroyBook1ClimaxLockedContract.reuseExistingTributeInfrastructure,
        isTrue);
    expect(SuroyBook1ClimaxLockedContract.reuseExistingKaptanBakunawaClimax,
        isTrue);
  });

  test('roadmap explicitly protects compatibility and mode architecture', () {
    final rules = SuroyBook1ClimaxLockedContract.globalRules.join('\n');
    expect(rules, contains('all thirty Siquijor Court fog hexes'));
    expect(rules, contains('physical right'));
    expect(rules, contains('Existing K.10.63 Coin Shine saves'));
    expect(rules, contains('canonical QA'));
    expect(rules, contains('no parallel battle engine'));
    expect(rules, contains('Dula remains frozen'));
  });

  test('repository plan and handoff point future chats to the code contract', () {
    final plan = File(
      'docs/SUROY_BOOK1_CLIMAX_K10_64_TO_73_PLAN.md',
    ).readAsStringSync();
    final parentPlan =
        File('docs/SUROY_BOOK1_ENDGAME_MILESTONE_PLAN.md').readAsStringSync();
    final handoff =
        File('docs/AI_HANDOFF_SUROY_BOOK1_ENDGAME.md').readAsStringSync();

    expect(plan, contains('M77.36K.10.64'));
    expect(plan, contains('M77.36K.10.73'));
    expect(plan, contains('Aswang -> Tikbalang -> Duwende'));
    expect(plan, contains('superseded'));
    for (final source in <String>[parentPlan, handoff]) {
      expect(source, contains('suroy_book1_climax_milestone_contract.dart'));
      expect(source, contains('SUROY_BOOK1_CLIMAX_K10_64_TO_73_PLAN.md'));
      expect(source, contains('M77.36K.10.64'));
    }
  });

  test('roadmap registration does not make future gameplay reachable', () {
    final contract = File(
      'lib/features/suroy/domain/suroy_book1_climax_milestone_contract.dart',
    ).readAsStringSync();
    expect(contract, isNot(contains('SuroyGabaBeingKind.manananggal')));
    expect(contract, isNot(contains('SuroyGabaBeingKind.bakunawa')));
    expect(contract, isNot(contains('saveCampaign(')));
    expect(contract, isNot(contains('saveRuntime(')));
    expect(contract, isNot(contains('Navigator.')));
  });
}
