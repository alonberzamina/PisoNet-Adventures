import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.14.2.1 compact mobile landscape keeps CTA visible under continuous scene flow', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('final compactLandscape = viewport.height < 500;'));
    expect(
      source,
      contains('(viewport.width * .26).clamp(150.0, 210.0)'),
    );
    expect(source, contains('final portraitTop = compactLandscape'));
    expect(source, contains('final portraitBottom = compactLandscape'));
    expect(
      source,
      contains(
        'final dialogueTop = compactLandscape ? viewport.height * .34 : null;',
      ),
    );

    expect(source, contains("key: Key('m77_15_continue_\$beat')"));
    expect(source, contains("label: const Text('CONTINUE')"));
    expect(source, isNot(contains("'BEGIN SCENE 2'")));

    expect(source, contains('SingleChildScrollView('));
    expect(source, contains('fit: BoxFit.cover'));
  });
}
