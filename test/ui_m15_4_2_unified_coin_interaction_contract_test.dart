import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Collection uses the unified Coin Action Ring instead of a sheet', () {
    final source = File('lib/features/coins/presentation/collection_screen.dart').readAsStringSync();
    expect(source, contains('class _CollectionCoinActionRing extends StatelessWidget'));
    expect(source, contains("label:'DETAILS'"));
    expect(source, contains("label:'ADD 1'"));
    expect(source, contains("label:'ADD 2'"));
    expect(source, contains('showGeneralDialog<void>'));
    expect(source, isNot(contains('showModalBottomSheet')));
  });

  test('Collection retains tap Details and long-press Action Ring protocol', () {
    final source = File('lib/features/coins/presentation/collection_screen.dart').readAsStringSync();
    expect(source, contains('onTap:()=>_open(context,e.key)'));
    expect(source, contains('onLongPress:()=>_quick(context,e.key)'));
    expect(source, contains('canAddOne:state.canAdd(key)'));
    expect(source, contains('canAddTwo:state.canAdd(key,2)'));
  });

  test('physical Coin renderer has no detached straight highlight', () {
    final source = File('lib/features/coins/presentation/coin_art.dart').readAsStringSync();
    expect(source, isNot(contains('top: rim * .75')));
    expect(source, isNot(contains('Color(0xAAFFF0B9)')));
    expect(source, contains('class DepthCoinArt extends StatelessWidget'));
  });
}
