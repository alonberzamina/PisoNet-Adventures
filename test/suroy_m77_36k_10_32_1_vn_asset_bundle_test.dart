import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_tiyanak_introduction.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final path in SuroyTiyanakIntroduction.portraits) {
    test('VN bundle contains the exact decodable portrait: $path', () async {
      final source = await File(path).readAsBytes();
      expect(source, isNotEmpty);
      final data = await rootBundle.load(path);
      final bundled = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      expect(bundled, orderedEquals(source),
          reason: 'The real Flutter asset bundle must contain the installed approved art.');
      final codec = await ui.instantiateImageCodec(bundled);
      try {
        final frame = await codec.getNextFrame();
        expect(frame.image.width, greaterThan(0));
        expect(frame.image.height, greaterThan(0));
        frame.image.dispose();
      } finally {
        codec.dispose();
      }
    });
  }
}
