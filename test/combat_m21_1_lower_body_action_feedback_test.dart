import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Lower Body MOVE and ATTACK controls provide immediate feedback', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source, contains("void _beginMoveMode(){"));
    expect(
      source,
      contains("_showGameplayFeedback('LOWER BODY — CANNOT MOVE ON ITS OWN')"),
    );
    expect(source, contains("void _beginAttackMode(){"));
    expect(
      source,
      contains("_showGameplayFeedback('LOWER BODY — CANNOT ATTACK')"),
    );
  });

  test('feedback branches close the ring without entering an action mode', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final moveStart = source.indexOf('void _beginMoveMode(){');
    final attackStart = source.indexOf('void _beginAttackMode(){');
    final moveBranch = source.substring(moveStart, attackStart);
    final attackBranch = source.substring(
      attackStart,
      source.indexOf('void _cancelFieldMode(){', attackStart),
    );

    expect(moveBranch, contains('_closeBeingActionRing();'));
    expect(moveBranch, contains('return;'));
    expect(attackBranch, contains('_closeBeingActionRing();'));
    expect(attackBranch, contains('return;'));
  });
}
