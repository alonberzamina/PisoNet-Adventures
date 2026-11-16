import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M27 keeps M17 routing internal while the player sees only Book 1', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source.contains('journeyBuilder:'), isTrue);
    expect(source.contains('SuroyAdventureHexMapScreen('), isTrue);
    expect(source.contains('storyFacing: true'), isTrue);
    expect(source.contains("book: 'BOOK 1'"), isTrue);
    expect(source.contains("Key('m17_map_current_destination')"), isTrue);
  });
}
