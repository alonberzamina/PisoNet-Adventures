
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M2.2.6 presentation precheck excludes Manananggal lower body', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    expect(
      compact,
      contains(
        'match.beingsForPlayer(match.currentPlayerId)'
        '.where((being)=>!match.isManananggalLowerBody(being.instanceId))'
        '.length>=3',
      ),
    );

    expect(
      compact,
      isNot(
        contains(
          'match.beingsForPlayer(match.currentPlayerId).length>=3',
        ),
      ),
    );

    expect(source, contains('MAX 3 BEINGS ON COURT'));
  });

  test('M2.2.6 AI active count uses the same logical Being-slot rule', () {
    final source = File(
      'lib/features/dula/ai/dula_legal_action_enumerator.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    expect(
      compact,
      contains(
        'finalactiveCount=match.beingsForPlayer(playerId)'
        '.where((being)=>!match.isManananggalLowerBody(being.instanceId))'
        '.length;',
      ),
    );

    expect(
      compact,
      isNot(contains('finalactiveCount=match.beingsForPlayer(playerId).length;')),
    );
  });

  test('M2.2.6 domain controller retains its existing normalized active count', () {
    final source = File(
      'lib/features/dula/domain/dula_match_controller.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    expect(
      compact,
      contains(
        'finalactiveCount=beingsForPlayer(currentPlayerId)'
        '.where((unit)=>!isManananggalLowerBody(unit.instanceId)).length;',
      ),
    );
  });
}
