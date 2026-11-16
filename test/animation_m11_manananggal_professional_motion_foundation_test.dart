import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/manananggal_animation_runtime.dart';

void main() {
  test('Manananggal professional animation states are complete', () {
    expect(
      manananggalAnimationContracts.keys.toSet(),
      ManananggalAnimationState.values.toSet(),
    );
    expect(
      manananggalAnimationContracts.values
          .every((contract) => contract.frameCount >= 2),
      isTrue,
    );
  });

  test('Dagit, Hagupit and Pagaspas expose distinct combat timing', () {
    final dagit =
        manananggalAnimationContracts[ManananggalAnimationState.dagit]!;
    final hagupit =
        manananggalAnimationContracts[ManananggalAnimationState.hagupit]!;
    final pagaspas =
        manananggalAnimationContracts[ManananggalAnimationState.pagaspas]!;

    expect(dagit.impactProgress, .58);
    expect(hagupit.releaseProgress, .40);
    expect(hagupit.impactProgress, .68);
    expect(pagaspas.releaseProgress, .56);
  });

  test('upper-body attacks mirror while lower body never fakes an attack', () {
    final maya = sampleManananggalMotion(
      ManananggalAnimationState.dagit,
      .58,
      facesRight: true,
      bodyPart: 'upper',
    );
    final diego = sampleManananggalMotion(
      ManananggalAnimationState.dagit,
      .58,
      facesRight: false,
      bodyPart: 'upper',
    );
    final lower = sampleManananggalMotion(
      ManananggalAnimationState.dagit,
      .58,
      facesRight: true,
      bodyPart: 'lower',
    );

    expect(maya.x, greaterThan(0));
    expect(diego.x, lessThan(0));
    expect(maya.x, -diego.x);
    expect(lower.x, 0);
    expect(lower.y, 0);
    expect(lower.rotation, 0);
  });

  test('Reduce Motion keeps Manananggal presentation still', () {
    final sample = sampleManananggalMotion(
      ManananggalAnimationState.pagaspas,
      .56,
      facesRight: true,
      bodyPart: 'upper',
      reduceMotion: true,
    );
    expect(sample.x, 0);
    expect(sample.y, 0);
    expect(sample.rotation, 0);
    expect(sample.scaleX, 1);
    expect(sample.scaleY, 1);
  });

  test('live Court routes personalized Manananggal attacks into M11 runtime', () {
    final art = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    expect(art, contains("import 'manananggal_animation_runtime.dart';"));
    expect(art, contains("widget.attackId=='manananggal_talon_slash'"));
    expect(art, contains("widget.attackId=='manananggal_viscera_lash'"));
    expect(art, contains("widget.attackId=='manananggal_pagaspas'"));
    expect(art, contains('sampleManananggalMotion'));
    expect(art, contains('bodyPart:widget.manananggalBodyPart'));
  });
}
