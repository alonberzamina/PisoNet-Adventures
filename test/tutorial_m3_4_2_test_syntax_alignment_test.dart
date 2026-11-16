import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('Tutorial M3.4.2 aligns stale Snare and matcher syntax contracts',(){
    final m33=File(
      'test/tutorial_m3_3_exact_snare_and_responsive_hud_test.dart',
    ).readAsStringSync();
    final m34=File(
      'test/tutorial_m3_4_complete_exact_target_guidance_test.dart',
    ).readAsStringSync();
    expect(m33,isNot(contains("contains('(_tutorialStep==5 && _trapDeployId==null)')")));
    expect(m34,contains("expect(source,isNot(contains('Widget _tutorialAlitaptap(')))"));
    expect(m34,isNot(contains("expect(source,contains('Widget _tutorialAlitaptap('),isFalse)")));
  });
}
