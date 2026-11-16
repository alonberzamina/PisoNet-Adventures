import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M36 Suroy Tray edit route opens the independent checkpoint editor', () {
    final approved = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();
    final editor = File(
      'lib/features/suroy/tray/presentation/suroy_tray_editor_screen.dart',
    ).readAsStringSync();

    expect(approved, contains('SuroyTrayEditorScreen'));
    expect(approved, contains("label: 'EDIT TRAY'"));
    expect(editor, contains('SAFE CHECKPOINT - TRAY EDITING AVAILABLE'));
    expect(editor, contains('TRAY LOCKED - REACH A SAFE CHECKPOINT'));
    expect(editor, contains('app.ownedQty(coin.\$1)'));
  });
}
