import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('Tutorial M3.4.1 aligns M3.3 Snare guidance with dynamic targets',(){
    final testSource=File(
      'test/tutorial_m3_3_exact_snare_and_responsive_hud_test.dart',
    ).readAsStringSync();
    expect(testSource,isNot(contains("contains('snareTarget?_tutorialSnareWireLink:_tutorialDuwendeLink')")));
    expect(testSource,contains("contains('snareTarget?_tutorialSnareWireLink:')"));
    expect(testSource,contains("contains('duwendeCoinTarget?_tutorialDuwendeLink:_tutorialDynamicTargetLink')"));
  });
}
