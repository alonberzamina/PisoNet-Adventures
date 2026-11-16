import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const dimensions = <String, List<int>>{
    'assets/ui/mockup_graphics/suroy_k36_manananggal_intro_01_shadow.png': <int>[1672, 941],
    'assets/ui/mockup_graphics/suroy_k36_manananggal_intro_02_aswang.png': <int>[1672, 941],
    'assets/ui/mockup_graphics/suroy_k36_manananggal_intro_03_reveal.png': <int>[1672, 941],
    'assets/ui/mockup_graphics/suroy_k36_manananggal_intro_04_standoff.png': <int>[1673, 940],
    'assets/ui/mockup_graphics/suroy_k36_manananggal_defeat_01_dissolve.png': <int>[1672, 941],
    'assets/ui/mockup_graphics/suroy_k36_manananggal_defeat_02_coin.png': <int>[1254, 1254],
    'assets/ui/mockup_graphics/suroy_k36_manananggal_defeat_03_light.png': <int>[1672, 941],
    'assets/ui/mockup_graphics/suroy_k36_manananggal_defeat_04_siquijor.png': <int>[1672, 941],
  };
  for (final entry in dimensions.entries) {
    test('K36 cinematic bundle decodes exact installed artwork: ${entry.key}', () async {
      final source = await File(entry.key).readAsBytes();
      expect(source, isNotEmpty);
      final data = await rootBundle.load(entry.key);
      final bundled = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      expect(bundled, orderedEquals(source), reason: 'Stale generated assets must not replace installed art.');
      final codec = await ui.instantiateImageCodec(bundled);
      try {
        final frame = await codec.getNextFrame();
        try {
          expect(frame.image.width, entry.value[0]);
          expect(frame.image.height, entry.value[1]);
        } finally {
          frame.image.dispose();
        }
      } finally {
        codec.dispose();
      }
    });
  }
}
