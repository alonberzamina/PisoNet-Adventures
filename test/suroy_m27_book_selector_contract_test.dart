import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M27 player-facing Suroy selector is Book 1 Book 2 Book 3', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source.contains("'CHOOSE A BOOK'"), isTrue);
    expect(source.contains("book: 'BOOK 1'"), isTrue);
    expect(source.contains("book: 'BOOK 2'"), isTrue);
    expect(source.contains("book: 'BOOK 3'"), isTrue);
    expect(source.contains("subtitle: 'CURRENT STORY'"), isTrue);
  });
}
