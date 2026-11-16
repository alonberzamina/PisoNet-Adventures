import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_climax_milestone_contract.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_gold_kaptan_coin_art.dart';

void main() {
  const assetPath = SuroyGoldKaptanCoinVisualIdentity.assetPath;

  test('K65 registers one approved transparent source for both sizes',
      () async {
    expect(SuroyGoldKaptanCoinVisualIdentity.revision, 'm77.36k.10.65.v1');
    expect(assetPath, 'assets/coins/gold_kaptan_coin.png');
    expect(SuroyGoldKaptanCoinVisualIdentity.sourcePixelDiameter, 1254);
    expect(SuroyGoldKaptanCoinVisualIdentity.cinematicDiameter, 420);
    expect(SuroyGoldKaptanCoinVisualIdentity.battleTrayDiameter, 64);
    expect(
      SuroyGoldKaptanCoinVisualIdentity.cinematicDiameter,
      greaterThan(SuroyGoldKaptanCoinVisualIdentity.battleTrayDiameter),
    );
    expect(SuroyGoldKaptanCoinVisualIdentity.hasTransparentBackground, isTrue);
    expect(SuroyGoldKaptanCoinVisualIdentity.isPortraitFree, isTrue);

    final bytes = File(assetPath).readAsBytesSync();
    expect(bytes.sublist(1, 4), <int>[0x50, 0x4e, 0x47]);
    final header = ByteData.sublistView(bytes);
    expect(header.getUint32(16), 1254);
    expect(header.getUint32(20), 1254);
    expect(bytes[25], 6, reason: 'PNG must be true-color with alpha.');

    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final rgba = await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);
    expect(rgba, isNotNull);
    final rgbaData = rgba!;
    expect(rgbaData.getUint8(3), 0,
        reason: 'Top-left corner must be transparent.');
    final centerAlphaOffset = ((627 * 1254) + 627) * 4 + 3;
    expect(rgbaData.getUint8(centerAlphaOffset), greaterThan(0));
    frame.image.dispose();
    codec.dispose();
  });

  testWidgets('K65 reusable art honors cinematic and Battle Tray sizing',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Row(
          children: <Widget>[
            SuroyGoldKaptanCoinArt(
              key: Key('cinematic'),
              surface: SuroyGoldKaptanCoinSurface.cinematicCloseUp,
            ),
            SuroyGoldKaptanCoinArt(
              key: Key('tray'),
              surface: SuroyGoldKaptanCoinSurface.battleTray,
            ),
          ],
        ),
      ),
    );
    await tester.pump();

    expect(tester.getSize(find.byKey(const Key('cinematic'))),
        const Size.square(420));
    expect(tester.getSize(find.byKey(const Key('tray'))),
        const Size.square(64));
    expect(find.byKey(const Key('k1065_gold_kaptan_coin_art')), findsNWidgets(2));
  });

  test('K65 remains asset-only and defers discovery, grant and Tribute', () {
    final art = File(
      'lib/features/suroy/presentation/suroy_gold_kaptan_coin_art.dart',
    ).readAsStringSync();
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(art, isNot(contains('saveCampaign(')));
    expect(art, isNot(contains('saveRuntime(')));
    expect(art, isNot(contains('TributeTransaction')));
    expect(art, isNot(contains('SuroyBattleTray')));
    expect(screen, isNot(contains('SuroyGoldKaptanCoinArt(')));
    expect(
      SuroyBook1ClimaxMilestoneCatalog.definitions,
      contains(SuroyBook1ClimaxMilestone.goldKaptanCoinAsset),
    );
    expect(
      SuroyBook1ClimaxLockedContract.globalRules,
      contains(
        'No Gold Coin or Coin Shine appears on Aswang, Tikbalang, or Duwende.',
      ),
    );
  });
}
