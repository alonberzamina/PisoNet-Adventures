import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M77.36J boss HP zero stays stored but becomes inactive/defeated', () {
    var state = const SuroyPveRuntimeState();
    state = const SuroyPveRuntime().spawnBook1Boss(
      state: state,
      boss: SuroyBook1EndgameBoss.manananggal,
      hex: 28,
      maxHp: 60,
    );
    final boss = state.activeBook1Bosses.single;

    state = const SuroyPveRuntime().damageBook1Boss(
      state: state,
      runtimeId: boss.runtimeId,
      damage: 999,
    );

    final defeated = state.book1Bosses[boss.runtimeId]!;
    expect(defeated.hp, 0);
    expect(defeated.isDefeated, isTrue);
    expect(defeated.isActive, isFalse);
    expect(state.book1Bosses.containsKey(boss.runtimeId), isTrue);
    expect(state.activeBook1Bosses, isEmpty);
  });

  test('M77.36J Story mounts transient boss death presentation from HP defeat', () {
    final story = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(story, contains('_book1BossDeathSnapshots'));
    expect(story, contains('_captureBook1BossDeathPresentation'));
    expect(story, contains('defeatOnMount: true'));
    // K40 retains upper death identity and preserves the lower-art suffix.
    expect(story, contains("boss.isLowerBody ? '\${boss.runtimeId}:defeat:lower' : '\${boss.runtimeId}:defeat'"));
    expect(story, contains('_book1BossDeathSnapshots.values'));
  });

  test('M77.36J death snapshot is independent of fog visibility gate', () {
    final story = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final snapshotLoop = RegExp(
      r'for \(final boss in _book1BossDeathSnapshots\.values\)'
      r'[\s\S]*?SuroyPixelCourtVisualBeing\('
      r'[\s\S]*?defeatOnMount: true',
    );
    expect(snapshotLoop.hasMatch(story), isTrue);

    final matched = snapshotLoop.firstMatch(story)!.group(0)!;
    expect(matched, isNot(contains('visible.contains(boss.hex)')));
  });

  test('M77.36J does not redefine Biringan objective completion contract', () {
    final story = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      story,
      isNot(contains('book1BossDeathCompletesObjective')),
    );
    expect(
      story,
      isNot(contains('bossDefeatStoryFlag')),
    );
  });
}
