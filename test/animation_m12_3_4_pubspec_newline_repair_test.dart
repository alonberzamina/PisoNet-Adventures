import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M12.3.4 pubspec keeps production atlas and retires old atlas entry', () {
    final pubspec = File('pubspec.yaml').readAsStringSync().replaceAll('\\', '/');

    expect(pubspec, contains('assets/beings/manananggal_production_atlas/'));
    expect(pubspec, isNot(contains('assets/beings/manananggal_atlas/')));
  });
}
