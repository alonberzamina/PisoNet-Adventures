import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/app_state.dart';
import 'package:pisonet_adventures/features/coins/presentation/coin_detail_screen.dart';
import 'package:pisonet_adventures/features/coins/presentation/collection_screen.dart';

Widget _host(AppState state, Widget screen) => AppStateScope(
      state: state,
      child: MaterialApp(home: screen),
    );

void main() {
  final collection = File('lib/features/coins/presentation/collection_screen.dart').readAsStringSync();
  final details = File('lib/features/coins/presentation/coin_detail_screen.dart').readAsStringSync();

  test('Collection defines explicit responsive Coin-grid classes', () {
    expect(collection, contains('PisonetResponsiveBuilder'));
    for (final layout in ['smallPhone', 'phone', 'largePhone', 'tabletPortrait', 'compactLandscape', 'tabletLandscape', 'wideLandscape']) {
      expect(collection, contains('PisonetLayoutClass.$layout'));
    }
    expect(collection, contains("PageStorageKey<String>('collection-grid-\${_filter.name}')"));
    expect(collection, contains('size:coinSize'));
  });

  test('Coin Details preserves live ownership, gameplay and Lore content', () {
    expect(details, contains("_SectionTitle('DESCRIPTION / LORE')"));
    expect(details, contains("_loreSection('TRADITION'"));
    expect(details, contains("_loreSection('REGIONAL ACCOUNT'"));
    expect(details, contains("_loreSection('PISONET STORY'"));
    expect(details, contains("_loreSection('SOURCES'"));
    expect(details, contains('state.ownedQty(coinKey)'));
    expect(details, contains('state.trayQty(coinKey)'));
    expect(details, contains('PisonetResponsiveBuilder'));
  });

  testWidgets('Collection renders on phone portrait', (tester) async {
    tester.view.physicalSize = const Size(393, 873);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();

    await tester.pumpWidget(_host(state, const CollectionScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('YOUR COINS'), findsOneWidget);
    expect(find.text('ALL'), findsOneWidget);
    expect(find.text('BEINGS'), findsOneWidget);
  });

  testWidgets('Collection renders on tablet landscape', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();

    await tester.pumpWidget(_host(state, const CollectionScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('TRAPS'), findsOneWidget);
    expect(find.text('POWER'), findsOneWidget);
  });

  testWidgets('Coin Details renders responsively and opens Lore', (tester) async {
    tester.view.physicalSize = const Size(393, 873);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();

    await tester.pumpWidget(_host(state, const CoinDetailScreen(coinKey: 'being:aswang')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('DESCRIPTION / LORE'), findsOneWidget);
    await tester.ensureVisible(find.text('DESCRIPTION / LORE'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -140));
    await tester.pumpAndSettle();
    await tester.tap(find.text('DESCRIPTION / LORE'));
    await tester.pumpAndSettle();
    expect(find.text('TRADITION'), findsOneWidget);
    expect(find.text('REGIONAL ACCOUNT'), findsOneWidget);
    expect(find.text('PISONET STORY'), findsOneWidget);
    expect(find.text('SOURCES'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Coin Details uses split composition in tablet landscape', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();

    await tester.pumpWidget(_host(state, const CoinDetailScreen(coinKey: 'being:aswang')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('ALN COST'), findsOneWidget);
    expect(find.text('ATTACKS'), findsOneWidget);
  });
}
