import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final source = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();

  test('UI-M13.1 gives narrow device headers a dedicated stacked composition', () {
    expect(source, contains('final compactHeader = constraints.maxWidth < 430'));
    expect(source, contains('if (compactHeader)'));
    expect(source, contains("Text('ACTIVE SUMMONING DEVICE', textAlign: TextAlign.center"));
    expect(source, contains('Text(selected.toUpperCase(), textAlign: TextAlign.center'));
  });

  test('UI-M13.1 retains the landscape active-device row', () {
    expect(source, contains('return Row(children: ['));
    expect(source, contains('_SummoningDeviceArtwork(name: selected, width: 116, height: 82)'));
    expect(source, contains("StatusBadge(label: 'COSMETIC'"));
  });
}
