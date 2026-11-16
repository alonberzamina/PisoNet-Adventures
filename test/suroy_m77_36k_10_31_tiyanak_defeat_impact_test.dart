import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_tiyanak_defeat_impact.dart';

Widget _host({required bool active, required VoidCallback onComplete,
  bool reducedMotion = false, Widget child = const SizedBox.expand()}) => MaterialApp(
  home: MediaQuery(data: MediaQueryData(size: const Size(1280, 720), disableAnimations: reducedMotion),
    child: SuroyTiyanakDefeatImpact(active: active, onComplete: onComplete, child: child)),
);

Offset _offset(WidgetTester tester) {
  final transform = tester.widget<Transform>(find.byKey(const Key('k31_tiyanak_shake_offset'))).transform;
  return Offset(transform.storage[12], transform.storage[13]);
}

void main() {
  testWidgets('impact vibrates, settles, then completes once at 1100ms', (tester) async {
    var completed = 0;
    await tester.pumpWidget(_host(active: true, onComplete: () => completed++));
    await tester.pump(const Duration(milliseconds: 60));
    expect(_offset(tester).distance, greaterThan(.1));
    expect(completed, 0);
    await tester.pump(const Duration(milliseconds: 840));
    expect(_offset(tester), Offset.zero);
    expect(completed, 0, reason: 'The final quiet beat precedes panel entry.');
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    expect(completed, 1);
    await tester.pump(const Duration(seconds: 2));
    expect(completed, 1);
    expect(_offset(tester), Offset.zero);
  });

  testWidgets('inactive wrapper is stationary and never starts a scene', (tester) async {
    var completed = 0;
    await tester.pumpWidget(_host(active: false, onComplete: () => completed++));
    await tester.pump(const Duration(seconds: 3));
    expect(_offset(tester), Offset.zero);
    expect(completed, 0);
  });

  testWidgets('Reduce Motion completes without shake or overscan', (tester) async {
    var completed = 0;
    await tester.pumpWidget(_host(active: true, reducedMotion: true, onComplete: () => completed++));
    await tester.pump();
    expect(_offset(tester), Offset.zero);
    expect(tester.widget<Transform>(find.byKey(const Key('k31_tiyanak_shake_scale'))).transform.storage[0], 1);
    expect(completed, 1);
    await tester.pump(const Duration(seconds: 2));
    expect(completed, 1);
  });

  testWidgets('enabling Reduce Motion during impact stops movement and completes once', (tester) async {
    var completed = 0;
    await tester.pumpWidget(_host(active: true, onComplete: () => completed++));
    await tester.pump(const Duration(milliseconds: 60));
    expect(_offset(tester).distance, greaterThan(.1));
    await tester.pumpWidget(_host(active: true, reducedMotion: true, onComplete: () => completed++));
    await tester.pump();
    expect(_offset(tester), Offset.zero);
    expect(completed, 1);
  });

  testWidgets('shake blocks pointer input and preserves child state across activation', (tester) async {
    var completed = 0;
    var taps = 0;
    final childKey = GlobalKey();
    final child = Center(key: childKey, child: TextButton(onPressed: () => taps++, child: const Text('Court')));
    await tester.pumpWidget(_host(active: false, onComplete: () => completed++, child: child));
    final element = childKey.currentContext;
    await tester.tap(find.text('Court'));
    expect(taps, 1);
    await tester.pumpWidget(_host(active: true, onComplete: () => completed++, child: child));
    expect(identical(childKey.currentContext, element), isTrue);
    await tester.tapAt(tester.getCenter(find.text('Court')));
    expect(taps, 1);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump();
    await tester.pumpWidget(_host(active: false, onComplete: () => completed++, child: child));
    expect(identical(childKey.currentContext, element), isTrue);
    await tester.tap(find.text('Court'));
    expect(taps, 2);
  });

  testWidgets('disposal cancels the running effect without a late completion', (tester) async {
    var completed = 0;
    await tester.pumpWidget(_host(active: true, onComplete: () => completed++));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
    expect(completed, 0);
    expect(tester.takeException(), isNull);
  });
}
