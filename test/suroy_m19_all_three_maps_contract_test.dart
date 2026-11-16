import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M19 keeps all three Book 1 maps internal to the Suroy map catalog', () {
    final catalog = File(
      'lib/features/suroy/domain/suroy_adventure_map_catalog.dart',
    ).readAsStringSync();
    final home = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(catalog.contains('SuroyBook1AdventureMapCatalog'), isTrue);
    expect(catalog.contains('SuroyBook1MapIds.siquijor'), isTrue);
    expect(catalog.contains('SuroyBook1MapIds.davao'), isTrue);
    expect(catalog.contains('SuroyBook1MapIds.biringan'), isTrue);

    expect(home.contains("book: 'BOOK 1'"), isTrue);
    expect(home.contains('storyFacing: true'), isTrue);
    expect(home.contains("mapId: 'siquijor'"), isFalse);
    expect(home.contains("mapId: 'davao'"), isFalse);
    expect(home.contains("mapId: 'biringan'"), isFalse);
  });
}
