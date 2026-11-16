import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_climax_milestone_contract.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_bakunawa_battlefield_presentation.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_gaba_bakunawa_court_art.dart';

void main() {
  const assetPath = SuroyGabaBakunawaVisualIdentity.assetPath;

  test('K66 registers one clean transparent normal Bakunawa source', () async {
    expect(SuroyGabaBakunawaVisualIdentity.revision, 'm77.36k.10.66.v1');
    expect(assetPath,
        'assets/beings/bakunawa/bakunawa_court_master.png');
    expect(SuroyGabaBakunawaVisualIdentity.sourcePixelWidth, 1620);
    expect(SuroyGabaBakunawaVisualIdentity.sourcePixelHeight, 971);
    expect(SuroyGabaBakunawaVisualIdentity.hasTransparentBackground, isTrue);
    expect(SuroyGabaBakunawaVisualIdentity.hasBakedGabaCorruption, isFalse);
    expect(SuroyGabaBakunawaVisualIdentity.usesDedicatedBakunawaIdentity,
        isTrue);

    final bytes = File(assetPath).readAsBytesSync();
    expect(bytes.sublist(1, 4), <int>[0x50, 0x4e, 0x47]);
    final header = ByteData.sublistView(bytes);
    expect(header.getUint32(16), 1620);
    expect(header.getUint32(20), 971);
    expect(bytes[25], 6, reason: 'PNG must be true-color with alpha.');

    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final rgba = await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);
    expect(rgba, isNotNull);
    expect(rgba!.getUint8(3), 0,
        reason: 'Top-left corner must be transparent.');
    frame.image.dispose();
    codec.dispose();
  });

  test('K66 records physical-right multi-hex staging facing the trio', () {
    expect(SuroyGabaBakunawaVisualIdentity.stagedOnPhysicalRight, isTrue);
    expect(
        SuroyGabaBakunawaVisualIdentity.facesPhysicalLeftTowardTrio, isTrue);
    expect(SuroyGabaBakunawaVisualIdentity.courtColumnSpan, greaterThanOrEqualTo(4));
    expect(SuroyGabaBakunawaVisualIdentity.courtRowSpan, 3);
    expect(SuroyGabaBakunawaVisualIdentity.courtWidth,
        greaterThan(SuroyGabaBakunawaVisualIdentity.courtHeight));
  });

  test('K66 maps every established Bakunawa visual phase', () {
    for (final phase in SuroyBakunawaVisualPhase.values) {
      final style = SuroyGabaBakunawaPhaseStyle.forPhase(phase);
      expect(style.opacity, inInclusiveRange(0, 1));
      expect(style.gabaAuraStrength, inInclusiveRange(0, 1));
    }
    expect(
      SuroyGabaBakunawaPhaseStyle.forPhase(
        SuroyBakunawaVisualPhase.hidden,
      ).visible,
      isFalse,
    );
    expect(
      SuroyGabaBakunawaPhaseStyle.forPhase(
        SuroyBakunawaVisualPhase.exposed,
      ).gabaAuraStrength,
      1,
    );
  });

  testWidgets('K66 applies Court GABA aura around the normal source',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SuroyGabaBakunawaCourtArt(
            phase: SuroyBakunawaVisualPhase.exposed,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('k1066_normal_bakunawa_source')), findsOneWidget);
    expect(find.byKey(const Key('k1066_bakunawa_gaba_aura')), findsOneWidget);
    expect(find.byType(SuroyGabaBakunawaCourtArt), findsOneWidget);
  });

  test('K66 stays asset-only and preserves dedicated boss architecture', () {
    final art = File(
      'lib/features/suroy/presentation/suroy_gaba_bakunawa_court_art.dart',
    ).readAsStringSync();
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final genericBeingKinds = File(
      'lib/features/suroy/objectives/domain/suroy_objective_pressure.dart',
    ).readAsStringSync();

    expect(art, isNot(contains('saveCampaign(')));
    expect(art, isNot(contains('saveRuntime(')));
    expect(art, isNot(contains('beginBattle(')));
    expect(screen, isNot(contains('SuroyGabaBakunawaCourtArt(')));
    expect(genericBeingKinds, isNot(contains('bakunawa')));
    expect(
      SuroyBook1ClimaxMilestoneCatalog.definitions,
      contains(SuroyBook1ClimaxMilestone.gabaBakunawaAsset),
    );
    expect(
      SuroyBook1ClimaxLockedContract.globalRules.join('\n'),
      contains('dedicated identities'),
    );
  });
}
