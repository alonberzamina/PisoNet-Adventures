import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_story_access_registry.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_hex_access.dart';

void main() {
  const catalog = SuroyBook1EndgamePhaseCatalog();
  const registry = SuroyBook1StoryAccessRegistry();

  SuroyCampaignState campaignFor(SuroyBook1EndgamePhase phase) {
    final definition = catalog.definitionFor(phase);
    return SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: definition.chapterId,
      currentStoryNodeId: 'book1_endgame_siquijor_hold',
      activeCheckpointId: definition.savepointId,
    );
  }

  const fullCourtPhases = <SuroyBook1EndgamePhase>{
    SuroyBook1EndgamePhase.ch17SiquijorHoldGround,
    SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
    SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated,
    SuroyBook1EndgamePhase.ch17KapreDefeatCinematic,
    SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand,
    SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic,
    SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
  };

  for (final phase in fullCourtPhases) {
    test('${phase.name} keeps every Siquijor Court hex accessible', () {
      final campaign = campaignFor(phase);
      final profile = registry.resolve(mapId: 'siquijor', campaign: campaign);

      expect(profile.accessibleHexes, hasLength(30));
      expect(profile.accessibleHexes, {for (var hex = 0; hex < 30; hex++) hex});
      for (var hex = 0; hex < 30; hex++) {
        expect(
          profile.canEnter(hex, campaign.storyFlags),
          isTrue,
          reason: '${phase.name} must not strand a surviving trio Being.',
        );
      }
    });
  }

  test('Chapter 16 return keeps its authored partial-access boundary', () {
    final campaign = campaignFor(
      SuroyBook1EndgamePhase.ch16SiquijorReturn,
    );
    final profile = registry.resolve(mapId: 'siquijor', campaign: campaign);

    expect(profile.accessibleHexes, isNot(hasLength(30)));
    expect(profile.accessibleHexes, containsAll(<int>{1, 2, 3, 5, 8}));
  });

  test('Kaptan still requires its existing explicit story flag', () {
    final campaign = campaignFor(
      SuroyBook1EndgamePhase.ch19KaptanTributeCinematic,
    );
    final withoutFlag =
        registry.resolve(mapId: 'siquijor', campaign: campaign);
    final withFlag = registry.resolve(
      mapId: 'siquijor',
      campaign: campaign.copyWith(
        storyFlags: const <String>{SuroyBook1StoryGates.kaptanEndgame},
      ),
    );

    expect(withoutFlag.id, isNot('book1.siquijor.kaptan_endgame'));
    expect(withFlag.id, 'book1.siquijor.kaptan_endgame');
    expect(withFlag.accessibleHexes, hasLength(30));
  });

  test('Court MOVE highlights and live screen share the access profile', () {
    final parity = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(parity, contains('final Set<int>? accessibleHexes;'));
    expect(
      parity,
      contains('legal.intersection(accessible)'),
      reason: 'The Court must not advertise a Story-blocked destination.',
    );
    expect(
      screen,
      contains('accessibleHexes: _currentAccessibleHexes.toSet()'),
      reason: 'Live Suroy must supply the same profile used by movement.',
    );
  });

  test('repair remains isolated from frozen Dula source', () {
    final dula = File(
      'lib/features/dula/presentation/dula_court_presentation_parity.dart',
    ).readAsStringSync();
    expect(dula, isNot(contains('accessibleHexes')));
  });
}
