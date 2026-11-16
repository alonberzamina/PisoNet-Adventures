import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M70.0.3 hub keeps ordinary-Suroy safety copy', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        'Ordinary Suroy objectives do not consume Coins or permanently sacrifice Beings.',
      ),
    );
  });
}
