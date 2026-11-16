
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.47.3 keeps compact tablet-landscape action and navigation behavior', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    expect(
      compact,
      contains(
        'finalcompactTrayLandscape=widget.testTray&&tabletLandscape;',
      ),
    );
    expect(
      compact,
      contains(
        'finalactionVertical=compactTrayLandscape||shortLandscape?3.0:15.0;',
      ),
    );
    expect(
      compact,
      contains(
        'style:(compactTrayLandscape||shortLandscape)?FilledButton.styleFrom(',
      ),
    );
    expect(compact, contains('finalcompact=landscape;'));
    expect(
      compact,
      contains('finalnavHeight=(compact?54.0:70.0)+(textScale-1)*36;'),
    );
  });
}
