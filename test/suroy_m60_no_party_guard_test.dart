import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/presentation/suroy_replay_court_screen.dart';

void main() {
  testWidgets('M60 empty temporary Replay party is blocked safely', (tester) async {
    final session = const SuroyReplayRuntime().beginLostKey(seed: 1);
    await tester.pumpWidget(
      MaterialApp(
        home: SuroyReplayCourtScreen(
          initialSession: session,
          initialParty: const SuroyPlayerPartyState(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('m60_no_party')), findsOneWidget);
  });
}
