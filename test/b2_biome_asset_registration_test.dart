import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.16.1 biome asset files exist', () {
    const assets = [
      'assets/biomes/village/hut_1.png',
      'assets/biomes/village/hut_2.png',
      'assets/biomes/village/crate.png',
      'assets/biomes/clearing/grass_1.png',
      'assets/biomes/clearing/grass_2.png',
      'assets/biomes/coast/rock.png',
      'assets/biomes/coast/reed.png',
      'assets/biomes/water/reed.png',
    ];
    for (final asset in assets) {
      expect(File(asset).existsSync(), isTrue, reason: asset);
    }
  });
}
