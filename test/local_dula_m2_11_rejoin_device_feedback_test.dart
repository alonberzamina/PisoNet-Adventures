import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';

void main() {
  test('M2.11 authoritative snapshots preserve every exact Being hex', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      beingTrayQuantities: const <String, int>{'aswang': 2, 'sirena': 2},
      trapTrayQuantities: const <String, int>{'guardian_veil': 1},
      powerTrayQuantities: const <String, int>{'ipo_ipo': 1},
    )
      ..exactHexByBeingInstance.addAll(const <String, int>{
        'aswang-a': 2,
        'sirena-a': 14,
        'aswang-b': 27,
      });

    final restored = DulaMatchSnapshotCodec.decode(
      DulaMatchSnapshotCodec.encode(match),
    );

    expect(restored.exactHexByBeingInstance, <String, int>{
      'aswang-a': 2,
      'sirena-a': 14,
      'aswang-b': 27,
    });
  });

  test('M2.11 Court uses the approved device feedback rules', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source, contains('if(playerPrimary && heartLost)'));
    expect(source, contains('(!networkPlayerAttackIsAoe || heartDamaged)'));
    expect(source, contains('_gauntletGuardianPlayerId=playerId'));
    expect(source, contains('deviceArt(tint:const Color(0xFF78F0C2))'));
    expect(source, contains('ImageFiltered('));
    expect(source, isNot(contains('companionVisible:')));
    expect(source, contains('_pendingAttack!.damage>=20'));
    expect(source, contains('ignoring:!widget.targetable'));
    expect(source, contains('onTap:widget.targetable?widget.onTap:null'));
  });
}
