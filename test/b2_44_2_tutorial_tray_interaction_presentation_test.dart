import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.44.2 interactive Tutorial Tray coach and action overlay are present',(){
    final src=File('lib/features/home/presentation/tutorial_tray_screen.dart').readAsStringSync();
    expect(src,contains("ValueKey('tutorial-tray-coach')"));
    expect(src,contains("ValueKey('start-tutorial-button')"));
    expect(src,contains('MEET DUWENDE'));
    expect(src,contains('WAKE ITS CHOICES'));
    expect(src,contains('CALL YOUR FRIEND'));
    expect(src,contains('_CoinActionOverlay'));
    expect(src,contains("'trap:snare_wire': 0"));
    expect(src,contains("'power:ipo_ipo': 2"));
    expect(src,contains("'trap:guardian_veil': 2"));
    expect(src,contains('step>=3'));
    expect(src,contains('tutorialMode: true'));
  });
}
