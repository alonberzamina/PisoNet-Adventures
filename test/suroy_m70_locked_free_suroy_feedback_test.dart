import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main() {
  test('M70 locked persisted entry gives player-facing feedback', () {
    final source = File('lib/features/suroy/presentation/suroy_free_mode_entry.dart').readAsStringSync();
    expect(source, contains('Complete Book 1 Story Mode to unlock Free Suroy.'));
    expect(source, contains('SnackBar'));
  });
}
