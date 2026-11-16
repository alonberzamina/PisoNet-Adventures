import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M26 final battle screen delegates panel choice to binder', () {
    final source = File('lib/features/suroy/presentation/suroy_bakunawa_final_battle_screen.dart').readAsStringSync();
    expect(source.contains('SuroyBakunawaStoryPanelBinder().select'), isTrue);
    expect(source.contains('_panelController.start(sequence)'), isTrue);
    expect(source.contains("title: 'GABA BAKUNAWA'"), isFalse);
  });
}
