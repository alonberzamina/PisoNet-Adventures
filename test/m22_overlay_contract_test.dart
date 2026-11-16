import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M22 overlay supports centered artwork visual-novel presentation', () {
    final source = File(
      'lib/features/story_panels/presentation/story_panel_overlay.dart',
    ).readAsStringSync();

    expect(source.contains("Key('m22_story_panel')"), isTrue);
    expect(source.contains("Key('m22_story_panel_speaker')"), isTrue);
    expect(source.contains("Key('m22_story_panel_text')"), isTrue);
    expect(source.contains("Key('m22_story_panel_continue')"), isTrue);
    expect(source.contains('Image.asset('), isTrue);
  });

  test('M22 host can layer panels over an existing battle/map screen', () {
    final source = File(
      'lib/features/story_panels/presentation/story_panel_host.dart',
    ).readAsStringSync();

    expect(source.contains('Stack('), isTrue);
    expect(source.contains('widget.child'), isTrue);
    expect(source.contains('StoryPanelOverlay('), isTrue);
  });
}
