import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M50 Story Court routes Dagit and Hagupit through dedicated Manananggal runtime', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains("import '../pve/domain/suroy_manananggal_skill_runtime.dart';"));
    expect(source, contains('_activeManananggalSkillRuntime.useDagit'));
    expect(source, contains('_activeManananggalSkillRuntime.useHagupit'));
    expect(source, contains("Key('m50_hagupit')"));
    expect(source, contains("child: const Text('HAGUPIT')"));
  });
}
