import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Balat-Kayo has separate directional limb-safe figures', () async {
    for (final direction in <String>['right', 'left']) {
      final path =
          'assets/beings/balat_kayo/balat_kayo_$direction.png';
      final bytes = await File(path).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final image = (await codec.getNextFrame()).image;
      expect(image.width, 512, reason: path);
      expect(image.height, 512, reason: path);
      final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      expect(rgba, isNotNull, reason: path);

      var minX = image.width;
      var minY = image.height;
      var maxX = -1;
      var maxY = -1;
      for (var y = 0; y < image.height; y++) {
        for (var x = 0; x < image.width; x++) {
          if (rgba!.getUint8((y * image.width + x) * 4 + 3) == 0) {
            continue;
          }
          if (x < minX) minX = x;
          if (y < minY) minY = y;
          if (x > maxX) maxX = x;
          if (y > maxY) maxY = y;
        }
      }
      expect(minX, greaterThanOrEqualTo(48), reason: 'left: $path');
      expect(minY, greaterThanOrEqualTo(48), reason: 'top: $path');
      expect(image.width - 1 - maxX, greaterThanOrEqualTo(48),
          reason: 'right: $path');
      expect(image.height - 1 - maxY, greaterThanOrEqualTo(48),
          reason: 'bottom: $path');
    }
  });

  test('Court renderer switches Balat-Kayo art from authoritative status', () {
    final art = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final court = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(art, contains('widget.balatKayoActive'));
    expect(art, contains('balat_kayo_\$aswangFrameDirection.png'));
    expect(art, contains('AnimatedSwitcher'));
    expect(art, contains('child:isSirena'));
    expect(art, contains(':isDuwende'));
    expect(art, contains(':isAswang'));
    expect(art, contains(':Image.asset('));
    expect(court, contains('balatKayoActiveInstanceIds.contains('));
  });
}
