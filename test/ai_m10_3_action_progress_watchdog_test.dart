
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String section(String source, String start, String end) {
  final a = source.indexOf(start);
  expect(a, greaterThanOrEqualTo(0), reason: 'Missing $start');
  final b = source.indexOf(end, a + start.length);
  expect(b, greaterThan(a), reason: 'Missing $end');
  return source.substring(a, b);
}

void main() {
  final path =
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart';

  test('AI-M10.3 watchdog participates in AI lifecycle', () {
    final source = File(path).readAsStringSync();

    expect(source, contains('Timer? _aiProgressWatchdog;'));
    expect(source, contains('void _armAiProgressWatchdog('));

    final cancel = section(
      source,
      'void _cancelAiTurn(',
      'void _armAiProgressWatchdog(',
    );
    expect(cancel, contains('_aiProgressWatchdog?.cancel();'));
    expect(cancel, contains('_aiProgressWatchdog=null;'));
  });

  test('AI-M10.3 scheduler arms progress watchdog', () {
    final source = File(path).readAsStringSync();

    final schedule = section(
      source,
      'void _scheduleAiTurn(',
      'Future<void> _runAiDecision(',
    );

    expect(schedule, contains('_armAiProgressWatchdog(generation);'));
    expect(schedule, contains("IS DECIDING"));
  });

  test('AI-M10.3 decision guard clears stale status', () {
    final source = File(path).readAsStringSync();

    final decision = section(
      source,
      'Future<void> _runAiDecision(',
      'final state=DulaAiStateView.fromMatch(',
    );

    expect(decision, contains('_aiProgressWatchdog?.cancel();'));
    expect(decision, contains('setState(()=>_aiStatusText=null);'));
  });

  test('AI-M10.3 delayed action guard clears ATTACKING status', () {
    final source = File(path).readAsStringSync();

    final action = section(
      source,
      "setState(()=>_aiStatusText=dramaticIpo",
      'final aiMoveFrom=',
    );

    expect(action, contains('_armAiProgressWatchdog('));
    expect(action, contains("if(!_shouldAiAct){"));
    expect(action, contains('_aiProgressWatchdog?.cancel();'));
    expect(action, contains('setState(()=>_aiStatusText=null);'));
  });

  test('AI-M10.3 successful execution disarms watchdog', () {
    final source = File(path).readAsStringSync();

    final execution = section(
      source,
      'final result=_aiExecutor.execute(',
      '_playAiActionAudio(decision.action);',
    );

    expect(execution, contains('_aiProgressWatchdog?.cancel();'));
    expect(execution, contains('_aiProgressWatchdog=null;'));
  });

  test('AI-M10.3 preserves M10.1 and M10.2 fixes', () {
    final court = File(path).readAsStringSync();
    expect(court, isNot(contains('if(!result.stale)_scheduleAiTurn(')));

    final enumerator = File(
      'lib/features/dula/ai/dula_legal_action_enumerator.dart',
    ).readAsStringSync();

    final moves = section(
      enumerator,
      'void _addMoves(',
      'void _addAttacks(',
    );

    expect(
      moves,
      contains('match.isManananggalLowerBody(being.instanceId)'),
    );

    final executor = File(
      'lib/features/dula/ai/dula_ai_action_executor.dart',
    ).readAsStringSync();

    expect(executor, contains('final spawnedBeings = match.activeBeings'));
  });
}
