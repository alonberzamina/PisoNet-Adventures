import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main() {
  test('M70 keeps endgame prototype behind debug gate', () {
    final source = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();
    expect(source, contains('kDebugMode'));
    expect(source, contains('ENDGAME PROTOTYPE'));
  });
}
