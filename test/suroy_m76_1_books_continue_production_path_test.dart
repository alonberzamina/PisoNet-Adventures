import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.1 Book 1 Continue uses production Story entry and hidden map routing', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source, contains("book: 'BOOK 1'"));
    expect(source, contains('openSuroyStoryMode('));
    expect(source, contains('journeyBuilder:'));
    expect(source, contains('SuroyAdventureHexMapScreen('));
    expect(source, contains('mapId: destinationId'));
    expect(source, contains('storyFacing: true'));
  });
}
