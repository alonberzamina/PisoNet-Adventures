import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/presentation/suroy_replay_court_screen.dart';

void main() {
  testWidgets('M60 exact-hex Replay Court renders with injected temporary party', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const being = SuroyPlayerBeing(
      runtimeId: 'ally',
      kind: SuroyPlayerBeingKind.aswang,
      hex: 14,
      maxHp: 50,
      hp: 50,
      attackDamage: 36,
      attackRange: 1,
    );
    final session = const SuroyReplayRuntime().beginLostKey(seed: 1);

    await tester.pumpWidget(
      MaterialApp(
        home: SuroyReplayCourtScreen(
          initialSession: session,
          initialParty: const SuroyPlayerPartyState(
            beings: <String, SuroyPlayerBeing>{'ally': being},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('m60_replay_court')), findsOneWidget);
    expect(find.byKey(const Key('m60_exact_hex_stack')), findsOneWidget);
    expect(find.byKey(const Key('m60_replay_hud')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
