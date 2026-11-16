import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M35 GABA damage can defeat an allied Being without sacrifice semantics', () {
    final party = const SuroyPlayerPartyRuntime().manifest(
      state: const SuroyPlayerPartyState(),
      kind: SuroyPlayerBeingKind.duwende,
      hex: 3,
    );
    final being = party.activeBeings.single;

    final damaged = const SuroyPlayerPartyRuntime().applyDamage(
      state: party,
      runtimeId: being.runtimeId,
      damage: 999,
    );

    expect(damaged.activeBeings, isEmpty);
    expect(
      damaged.beings[being.runtimeId]!.status,
      SuroyPlayerBeingStatus.defeated,
    );
  });
}
