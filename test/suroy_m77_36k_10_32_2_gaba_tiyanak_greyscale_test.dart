import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/being_battle_art.dart';

void main() {
  const grey = ColorFilter.matrix(<double>[
    .2126, .7152, .0722, 0, 0,
    .2126, .7152, .0722, 0, 0,
    .2126, .7152, .0722, 0, 0,
    0, 0, 0, 1, 0,
  ]);
  const half = ColorFilter.matrix(<double>[
    .6063, .3576, .0361, 0, 0,
    .1063, .8576, .0361, 0, 0,
    .1063, .3576, .5361, 0, 0,
    0, 0, 0, 1, 0,
  ]);
  for (final entry in <({String id, bool gaba, bool dead, ColorFilter filter})>[
    (id: 'tiyanak', gaba: true, dead: false, filter: grey),
    (id: 'tiyanak', gaba: true, dead: true, filter: grey),
    (id: 'tiyanak', gaba: false, dead: false,
      filter: const ColorFilter.mode(Colors.transparent, BlendMode.dst)),
    (id: 'aswang', gaba: true, dead: false, filter: half),
  ]) {
    testWidgets('figure filter ${entry.id} gaba=${entry.gaba} dead=${entry.dead}', (tester) async {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: BeingBattleFigure(
        beingId: entry.id, ownerId: 'player_b',
        hp: entry.dead ? 0 : 35, maxHp: 35,
        gabaManifestation: entry.gaba, defeated: entry.dead,
        defeatOnMount: entry.dead,
      ))));
      final filter = tester.widget<ColorFiltered>(find.byKey(
        const ValueKey('suroy_creature_manifestation_filter')));
      expect(filter.colorFilter, entry.filter);
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.widget<ColorFiltered>(find.byKey(
        const ValueKey('suroy_creature_manifestation_filter'))).colorFilter, entry.filter);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });
  }
}
