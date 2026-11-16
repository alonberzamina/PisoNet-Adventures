import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M35 manifests an allied Being with catalog combat stats', () {
    final state = const SuroyPlayerPartyRuntime().manifest(
      state: const SuroyPlayerPartyState(),
      kind: SuroyPlayerBeingKind.aswang,
      hex: 12,
    );

    final being = state.activeBeings.single;
    final stats = SuroyPlayerBeingStatsCatalog.forKind(
      SuroyPlayerBeingKind.aswang,
    );

    expect(being.hex, 12);
    expect(being.hp, stats.maxHp);
    expect(being.attackDamage, stats.attackDamage);
    expect(being.attackRange, stats.attackRange);
  });
}
