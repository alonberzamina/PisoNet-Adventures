import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M7 persistence remains isolated from Dula and Local Dula namespaces', () {
    const persistencePaths = <String>[
      'lib/features/suroy/data/suroy_persistence_codec.dart',
      'lib/features/suroy/data/suroy_persistence_repository.dart',
    ];
    final combined = persistencePaths
        .map((path) => File(path).readAsStringSync())
        .join('\n');

    expect(combined.contains('DulaMatchController'), isFalse);
    expect(combined.contains('local_dula'), isFalse);
    expect(combined.contains('dula_vs_ai'), isFalse);
    expect(combined.contains('pisonet.dula'), isFalse);
    expect(combined.contains('DulaMatchSnapshotCodec'), isFalse);

    final campaignState = File(
      'lib/features/suroy/domain/suroy_campaign_state.dart',
    ).readAsStringSync();
    expect(campaignState.contains('pisonet.suroy.campaign.v1'), isTrue);
    expect(
      combined.contains('pisonet.suroy.endgame.checkpoint.v1'),
      isTrue,
    );
    expect(
      combined.contains('SuroyCampaignState.persistenceNamespace'),
      isTrue,
    );
  });
}
