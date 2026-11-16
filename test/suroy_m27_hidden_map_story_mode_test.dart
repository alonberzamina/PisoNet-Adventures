import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M27 story-facing hex map hides the underlying regional map name', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final endgameBranch =
        source.indexOf('if (widget.isEphemeralQa || _isEndgameCombat)');
    final fullBleedBody =
        source.indexOf('body: SafeArea(child: courtSurface)');
    final genericBookHeader =
        source.indexOf("title: 'BOOK 1 — \${_definition.displayName}'");

    expect(endgameBranch, greaterThanOrEqualTo(0));
    expect(fullBleedBody, greaterThan(endgameBranch));
    expect(genericBookHeader, greaterThan(fullBleedBody));

    // Endgame Story/QA returns through the full-bleed branch before the
    // generic regional-map header is reached.
    expect(
      source.substring(endgameBranch, genericBookHeader),
      isNot(contains("title: 'BOOK 1 —")),
    );
  });
}
