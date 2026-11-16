import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AI action executor keeps its action-kind switch exhaustive', () {
    final source = File(
      'lib/features/dula/ai/dula_ai_action_executor.dart',
    ).readAsStringSync();

    expect(
      source.contains('AI-M3 does not execute this action type.'),
      isFalse,
    );
  });

  test('AI status labels keep their action-kind switch exhaustive', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final labels = source
        .split('String _aiActionLabel(DulaAiAction action)')
        .last
        .split('void _playAiActionAudio')[0];

    expect(labels.contains("_=>'ACTING'"), isFalse);
  });

  test('B2.58 contract follows the approved 680 ms movement timing', () {
    final contract = File(
      'test/b2_58_court_interaction_animation_polish_test.dart',
    ).readAsStringSync();

    expect(
      contract.contains(
        "duration:const Duration(milliseconds:680)",
      ),
      isTrue,
    );
    expect(
      contract.contains(
        "duration:const Duration(milliseconds:340)",
      ),
      isFalse,
    );
  });
}
