import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_state.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  test('M4.5 AI state carries the active Court id', () {
    final match = DulaMatchController(
      courtDefinition: BibayCourtManifest.davaoRegionCourt16,
    );
    final state = DulaAiStateView.fromMatch(
      match: match,
      viewerPlayerId: 'player_a',
    );
    expect(state.courtId, BibayCourtManifest.davaoRegionCourt16.id);
  });

  test('M4.5 legacy/manual AI state keeps Court15 default compatibility', () {
    final source = File(
      'lib/features/dula/ai/dula_ai_state.dart',
    ).readAsStringSync();
    expect(source, contains("this.courtId = 'siquijor_hex_15'"));
  });

  test('M4.5 Aswang AI scoring uses Court-aware affinity lookup', () {
    final source = File(
      'lib/features/dula/ai/baguhan_dula_ai_controller.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('Court16DavaoHexMatrix.affinitiesAtGlobalHex(globalHex)'),
    );
    expect(
      source,
      contains('_affinitiesAt(state, actor.globalHex!)'),
    );

    final aswangStart = source.indexOf("if (actor.beingId == 'aswang'");
    expect(aswangStart, greaterThanOrEqualTo(0));
    final aswangWindow = source.substring(
      aswangStart,
      (aswangStart + 700).clamp(0, source.length),
    );
    expect(
      aswangWindow,
      isNot(contains('HexEngagementRules.terrainAt(actor.globalHex!)')),
    );
  });
}
