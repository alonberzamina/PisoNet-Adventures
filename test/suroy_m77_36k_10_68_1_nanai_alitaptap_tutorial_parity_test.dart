import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_nanai_tutorial_alitaptap_guide.dart';

void main() {
  testWidgets('K68.1 mounts the established Nanai tutorial guide at the sweep front',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox.expand(
          child: SuroyNanaiTutorialAlitaptapGuide(clearCenter: true),
        ),
      ),
    );

    expect(find.byType(SuroyNanaiTutorialAlitaptapGuide), findsOneWidget);
    expect(
      find.bySemanticsLabel('Nanai’s alitaptap marks what to tap'),
      findsOneWidget,
    );
    final guidePaint = find.descendant(
      of: find.byType(SuroyNanaiTutorialAlitaptapGuide),
      matching: find.byType(CustomPaint),
    );
    expect(guidePaint, findsOneWidget);
    expect(
      tester.widget<CustomPaint>(guidePaint).painter,
      isA<SuroyNanaiTutorialAlitaptapPainter>(),
    );
  });

  test('K68.1 preserves tutorial painter identity and removes the 42-dot substitute',
      () {
    final tutorial = File(
      'lib/features/dula/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final parity = File(
      'lib/features/suroy/presentation/'
      'suroy_nanai_tutorial_alitaptap_guide.dart',
    ).readAsStringSync();
    final reveal = File(
      'lib/features/suroy/presentation/'
      'suroy_nanai_alitaptap_battlefield_reveal.dart',
    ).readAsStringSync();

    const sharedIdentity = <String>[
      'duration: const Duration(milliseconds: 3000)',
      'Nanai’s alitaptap marks what to tap',
      'const color = Color(0xFFCBFF72)',
      'const warm = Color(0xFFFFE47D)',
      'for (var i = 0; i < 4; i++)',
      'width: 5 * scale',
      'height: 2.5 * scale',
      '1.8 * scale',
      '1.0 * scale',
    ];
    for (final identity in sharedIdentity) {
      expect(tutorial.replaceAll(' ', ''), contains(identity.replaceAll(' ', '')));
      expect(parity.replaceAll(' ', ''), contains(identity.replaceAll(' ', '')));
    }

    expect(reveal, contains('SuroyNanaiTutorialAlitaptapGuide('));
    expect(reveal, contains('k1068_tutorial_alitaptap_reveal_front'));
    expect(reveal, isNot(contains('alitaptapCount')));
    expect(reveal, isNot(contains('i < 42')));
    expect(reveal, isNot(contains('Color(0xFFFFF2A6)')));
  });
}
