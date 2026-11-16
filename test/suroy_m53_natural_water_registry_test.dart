import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';

void main() {
  test('M53 uses only explicitly mapped natural Suroy Water terrain', () {
    expect(
      SuroySirenaNaturalWaterRegistry.forMap('siquijor_hex_15'),
      const <int>{18},
    );
    expect(
      SuroySirenaNaturalWaterRegistry.forMap('court_16_davao_region'),
      isEmpty,
    );
    expect(
      SuroySirenaNaturalWaterRegistry.forMap('court_17_biringan'),
      isEmpty,
    );
  });
}
