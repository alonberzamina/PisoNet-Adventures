import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.37.1 keeps real assets and Test Tray-specific presentation sizing', () {
    final source = File('lib/features/home/presentation/play_screen.dart').readAsStringSync();
    expect(source.contains("Image.asset("), isTrue);
    expect(source.contains("focusedCoinSize = widget.testTray"), isTrue);
    expect(source.contains("? 210.0"), isTrue);
    expect(source.contains("? 280.0"), isTrue);
    expect(source.contains("(constraints.maxHeight * .47).clamp(240.0, 300.0)"), isTrue);
    expect(source.contains("? 58.0"), isTrue);
    expect(source.contains("? 100.0"), isTrue);
    expect(source.contains("tabletLandscape ? 100.0"), isTrue);
    expect(source.contains("key: ValueKey('test-tray-coin-\$coinKey')"), isTrue);
  });

  test('B2.37.1 retains all nine real coin files', () {
    const ids = [
      'aswang','tikbalang','kapre','manananggal','duwende','sirena',
      'snare_wire','guardian_veil','ipo_ipo',
    ];
    for (final id in ids) {
      final file = File('assets/coins/$id.png');
      expect(file.existsSync(), isTrue, reason: 'missing $id');
      expect(file.lengthSync(), greaterThan(10000));
    }
  });
}
