import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M20 keeps Suroy artwork internally while M27 exposes Books only', () {
    final home = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();
    final catalog = File(
      'lib/features/suroy/domain/suroy_adventure_map_catalog.dart',
    ).readAsStringSync();

    expect(home, contains("title: 'SUROY'"));
    expect(home, contains("title: 'BOOKS'"));
    expect(home, contains("assets/ui/mockup_graphics/play/suroy.jpg"));
    expect(home, contains("'CHOOSE A BOOK'"));
    expect(home, contains("book: 'BOOK 1'"));
    expect(home, contains("book: 'BOOK 2'"));
    expect(home, contains("book: 'BOOK 3'"));
    expect(home, contains("storyFacing: true"));

    expect(catalog, contains('assets/courts/approved_siquijor_map_v2.png'));
    expect(catalog, contains('assets/courts/davao_region_court_16.png'));
    expect(catalog, contains('assets/courts/biringan_court_17.png'));
  });
}
