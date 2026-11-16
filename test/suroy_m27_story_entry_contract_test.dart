import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M27 Book 1 continues canonical Story Mode instead of selecting a map', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source.contains('openSuroyStoryMode('), isTrue);
    expect(source.contains('storyFacing: true'), isTrue);
    expect(source.contains("label: 'BOOKS'"), isTrue);
  });
}
