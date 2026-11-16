
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

String section(String source,String start,String end){
  final a=source.indexOf(start);
  expect(a,greaterThanOrEqualTo(0),reason:'Missing $start');
  final b=source.indexOf(end,a+start.length);
  expect(b,greaterThan(a),reason:'Missing $end');
  return source.substring(a,b);
}

void main(){
  const court=
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart';
  const ai='lib/features/dula/ai/baguhan_dula_ai_controller.dart';

  test('AI-M10.4-R1 has one bounded forced-pass recovery path',(){
    final source=File(court).readAsStringSync();
    final hasM103=source.contains('void _armAiProgressWatchdog(');
    final watchdogName=
        hasM103 ? 'void _armAiProgressWatchdog(' : 'void _armAiStallPass(';

    expect(source,contains(watchdogName));
    final body=section(source,watchdogName,'void _scheduleAiTurn(');

    expect(body,contains('match.passAction()'));
    expect(body,contains('_isAiTurn'));
    expect(body,contains('_hasAiPendingDecision'));
    expect(body,contains('_moveVisualByInstance.isNotEmpty'));
    expect(body,contains('AI STALL RECOVERY · PASS'));

    if(hasM103){
      expect(source,isNot(contains('Timer? _aiStallPassTimer;')));
    }
  });

  test('AI-M10.4-R1 filters unreasonable attacks before scoring',(){
    final source=File(ai).readAsStringSync();
    final decide=section(
      source,
      'Future<DulaAiDecision?> decide(',
      'void _rememberPlan(',
    );

    expect(decide,contains('_isReasonableCandidate(action,state)'));
    expect(decide,contains('for (final action in candidates)'));
    expect(decide,contains('_targetQualityScore(action,state)'));
  });

  test('AI-M10.4-R1 empty attack zones are unreasonable',(){
    final source=File(ai).readAsStringSync();
    final helper=section(
      source,
      'bool _isReasonableCandidate(',
      'int _targetQualityScore(',
    );

    expect(helper,contains('being.globalHex==exactHex'));
    expect(helper,contains('being.zoneIndex==zone'));
    expect(helper,contains("action.attackId=='tiyanak_cry'"));
    expect(helper,contains('being.instanceId!=action.actorInstanceId'));
    expect(helper,contains("action.attackId=='kapre_smoke_burst'"));
    expect(helper,contains('return false;'));
  });

  test('AI-M10.4-R1 lethal targets receive priority',(){
    final source=File(ai).readAsStringSync();
    final helper=section(
      source,
      'int _targetQualityScore(',
      'void _rememberPlan(',
    );

    expect(helper,contains('effectiveDamage*3'));
    expect(helper,contains('attack.damage>=target.hp'));
    expect(helper,contains('score+=180'));
  });

  test('AI-M10.4-R1 preserves lower body MOVE exclusion',(){
    final source=File(
      'lib/features/dula/ai/dula_legal_action_enumerator.dart',
    ).readAsStringSync();
    final moves=section(source,'void _addMoves(','void _addAttacks(');
    expect(
      moves,
      contains('match.isManananggalLowerBody(being.instanceId)'),
    );
  });
}
