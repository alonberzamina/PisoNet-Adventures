import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_climax_milestone_contract.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_kaptan_court_art.dart';

void main() {
  const assetPath = SuroyKaptanVisualIdentity.assetPath;

  test('K67 registers the approved transparent faceless Kaptan V2', () async {
    expect(SuroyKaptanVisualIdentity.revision, 'm77.36k.10.67.v2.faceless');
    expect(assetPath, 'assets/beings/kaptan/kaptan_court_master.png');
    expect(SuroyKaptanVisualIdentity.sourcePixelWidth, 1024);
    expect(SuroyKaptanVisualIdentity.sourcePixelHeight, 1536);
    expect(SuroyKaptanVisualIdentity.hasTransparentBackground, isTrue);
    expect(SuroyKaptanVisualIdentity.isFaceless, isTrue);
    expect(SuroyKaptanVisualIdentity.usesGreekDeityImagery, isFalse);
    expect(SuroyKaptanVisualIdentity.usesDedicatedKaptanIdentity, isTrue);

    final bytes = File(assetPath).readAsBytesSync();
    expect(bytes.sublist(1, 4), <int>[0x50, 0x4e, 0x47]);
    final header = ByteData.sublistView(bytes);
    expect(header.getUint32(16), 1024);
    expect(header.getUint32(20), 1536);
    expect(bytes[25], 6, reason: 'PNG must be true-color with alpha.');

    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final rgba = await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);
    expect(rgba, isNotNull);
    final rgbaData = rgba!;
    expect(rgbaData.getUint8(3), 0,
        reason: 'Top-left corner must be transparent.');

    final face = ((170 * 1024) + 560) * 4;
    final faceLuma = rgbaData.getUint8(face) +
        rgbaData.getUint8(face + 1) +
        rgbaData.getUint8(face + 2);
    expect(faceLuma, lessThan(90),
        reason: 'The approved Kaptan face must remain hidden in shadow.');
    expect(rgbaData.getUint8(face + 3), greaterThan(220));
    frame.image.dispose();
    codec.dispose();
  });

  test('K67 records single-hex left staging facing Bakunawa', () {
    expect(SuroyKaptanVisualIdentity.stagedOnPhysicalLeft, isTrue);
    expect(SuroyKaptanVisualIdentity.facesPhysicalRightTowardBakunawa, isTrue);
    expect(SuroyKaptanVisualIdentity.gameplayOccupancyHexCount, 1);
    expect(SuroyKaptanVisualIdentity.presentationRowSpan, 2);
    expect(SuroyKaptanVisualIdentity.courtHeight,
        greaterThan(SuroyKaptanVisualIdentity.courtWidth));
  });

  test('K67 maps all Kaptan presentation states', () {
    expect(SuroyKaptanPresentationState.values, hasLength(8));
    for (final state in SuroyKaptanPresentationState.values) {
      final style = SuroyKaptanPresentationStyle.forState(state);
      expect(style.opacity, inInclusiveRange(0, 1));
      expect(style.goldAuraStrength, inInclusiveRange(0, 1));
      expect(style.skyAuraStrength, inInclusiveRange(0, 1));
    }
    expect(
      SuroyKaptanPresentationStyle.forState(
        SuroyKaptanPresentationState.holyRainAttack,
      ).showHolyRain,
      isTrue,
    );
    expect(
      SuroyKaptanPresentationStyle.forState(
        SuroyKaptanPresentationState.departureDefeat,
      ).showDepartureMotes,
      isTrue,
    );
  });

  testWidgets('K67 renders the master and code-owned Holy Rain state',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SuroyKaptanCourtArt(
            state: SuroyKaptanPresentationState.holyRainAttack,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('k1067_kaptan_master_source')), findsOneWidget);
    expect(find.byKey(const Key('k1067_kaptan_sky_aura')), findsOneWidget);
    expect(find.byType(SuroyKaptanCourtArt), findsOneWidget);
  });

  test('K67 remains asset-only and preserves dedicated Kaptan identity', () {
    final art = File(
      'lib/features/suroy/presentation/suroy_kaptan_court_art.dart',
    ).readAsStringSync();
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(art, isNot(contains('saveCampaign(')));
    expect(art, isNot(contains('saveRuntime(')));
    expect(art, isNot(contains('commitTribute(')));
    expect(screen, isNot(contains('SuroyKaptanCourtArt(')));
    expect(
      SuroyBook1ClimaxMilestoneCatalog.definitions,
      contains(SuroyBook1ClimaxMilestone.kaptanAsset),
    );
    expect(SuroyBook1ClimaxLockedContract.implementedThrough,
        isNotEmpty);
  });
}
