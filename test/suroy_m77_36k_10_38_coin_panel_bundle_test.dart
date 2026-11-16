import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_manananggal_cinematic.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('approved courtyard coin is the real bundled second defeat panel', () async {
    const path = 'assets/ui/mockup_graphics/suroy_k38_manananggal_defeat_02_coin_courtyard.png';
    expect(SuroyManananggalCinematic.defeatAssets[1], path);
    final source = await File(path).readAsBytes();
    final data = await rootBundle.load(path);
    final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    expect(bytes, orderedEquals(source));
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      final frame = await codec.getNextFrame();
      try {
        expect(frame.image.width, 1672);
        expect(frame.image.height, 941);
      } finally { frame.image.dispose(); }
    } finally { codec.dispose(); }
    expect(SuroyManananggalCinematic.defeatAssets, hasLength(4));
    expect(SuroyManananggalCinematic.introAssets, hasLength(4));
  });
}
