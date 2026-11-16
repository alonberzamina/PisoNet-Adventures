import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/presentation/suroy_player_being_marker.dart';

void main() {
  testWidgets('M35 allied Being marker renders HP', (tester) async {
    const being = SuroyPlayerBeing(
      runtimeId: 'ally_1',
      kind: SuroyPlayerBeingKind.aswang,
      hex: 1,
      maxHp: 50,
      hp: 40,
      attackDamage: 20,
      attackRange: 1,
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SuroyPlayerBeingMarker(being: being),
        ),
      ),
    );

    expect(find.byKey(const Key('m35_player_ally_1')), findsOneWidget);
    expect(find.byKey(const Key('m35_player_hp_ally_1')), findsOneWidget);
    expect(find.text('40'), findsOneWidget);
  });
}
