import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M17.7 provides explicit high-contrast route information styling', () {
    final source = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();
    expect(source, contains('class _DulaRouteBadge extends StatelessWidget'));
    expect(source, contains('color: Color(0xFF122127)'));
    expect(source, contains('Color(0xFFFFC85A)'));
    expect(source, contains('Color(0xFFFFF1C8)'));
    expect(source, contains('Color(0xFFFFF3DD)'));
    expect(source, contains('color.withValues(alpha: .16)'));
    expect(source, contains('color.withValues(alpha: .95)'));
  });
}
