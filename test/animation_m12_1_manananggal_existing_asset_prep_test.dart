import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M12.1 historical prep now resolves to production Manananggal assets', () {
    final dir = Directory('assets/beings/manananggal_production_atlas');
    expect(dir.existsSync(), isTrue);
    expect(File('${dir.path}/manananggal_right_idle_1.png').existsSync(), isTrue);
    expect(File('${dir.path}/manananggal_left_idle_1.png').existsSync(), isTrue);
    expect(Directory('assets/beings/manananggal_atlas').existsSync(), isFalse);
  });
}
