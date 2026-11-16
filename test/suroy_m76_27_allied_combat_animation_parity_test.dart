import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.27 controlled and allied Story Beings retain copied combat animation lifecycle', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/dula_court_presentation_parity.dart',
    ).readAsStringSync();

    // Summon and controlled-attack presentation stay on the copied Dula court.
    expect(screen, contains('summonOnMount: true'));
    expect(court, contains('_pendingSummonIds.addAll('));
    expect(court, contains('_commitAttackPresentation(attackerId, attack);'));

    // Allied/controlled hit feedback is driven by actual post-shield damage,
    // never by HP delta (which would incorrectly recoil on Kapre healing).
    expect(screen, contains('final actualDamageByBeingId = <String, int>{};'));
    expect(screen, contains('_alliedRecoilPulseByBeingId[entry.key]'));
    expect(screen, contains('_alliedReceivedDamageByBeingId[entry.key] = entry.value;'));
    expect(screen, contains('recoilPulse:\n                        _alliedRecoilPulseByBeingId[being.runtimeId] ?? 0'));
    expect(screen, contains('receivedDamage:\n                        _alliedReceivedDamageByBeingId[being.runtimeId] ?? 0'));

    // Allied defeat uses explicit party-runtime truth and the same copied
    // Dula defeat retention/controller already used for GABA.
    expect(screen, contains('defeatedAlliedInstanceIds: <String>{'));
    expect(screen, contains('if (!being.isActive || being.hp <= 0) ...<String>['));
    expect(court, contains('final Set<String> defeatedAlliedInstanceIds;'));
    expect(court, contains('widget.defeatedAlliedInstanceIds'));
    expect(court, contains('defeatOnMount: true'));

    // Existing allied-AI attack presentation remains intact for Kapre.
    expect(screen, contains('_alliedAiAttackPulseByBeingId[alliedAiKapreId]'));
    expect(screen, contains("alliedAiKapreAttackId = 'kapre_heavy_strike';"));
    expect(screen, contains("alliedAiKapreAttackId = 'kapre_smoke_burst';"));
  });
}
