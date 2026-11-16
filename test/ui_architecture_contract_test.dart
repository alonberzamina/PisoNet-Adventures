import 'dart:io';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/pisonet_ui_architecture.dart';

void main() {
  final architecture = File('lib/app/pisonet_ui_architecture.dart').readAsStringSync();
  final gallery = File('lib/features/home/presentation/ui_component_gallery_screen.dart').readAsStringSync();
  final play = File('lib/features/home/presentation/play_screen.dart').readAsStringSync();

  test('responsive architecture declares every approved layout class', () {
    for (final value in ['smallPhone', 'phone', 'largePhone', 'tabletPortrait', 'compactLandscape', 'tabletLandscape', 'wideLandscape']) {
      expect(architecture, contains(value));
    }
    expect(architecture, contains('PisonetResponsiveSpec.fromConstraints'));
  });

  test('reference viewport sizes resolve to the intended layout classes', () {
    expect(PisonetResponsiveSpec.fromConstraints(const BoxConstraints(maxWidth: 360, maxHeight: 800)).layout, PisonetLayoutClass.smallPhone);
    expect(PisonetResponsiveSpec.fromConstraints(const BoxConstraints(maxWidth: 393, maxHeight: 873)).layout, PisonetLayoutClass.phone);
    expect(PisonetResponsiveSpec.fromConstraints(const BoxConstraints(maxWidth: 430, maxHeight: 932)).layout, PisonetLayoutClass.largePhone);
    expect(PisonetResponsiveSpec.fromConstraints(const BoxConstraints(maxWidth: 800, maxHeight: 1280)).layout, PisonetLayoutClass.tabletPortrait);
    expect(PisonetResponsiveSpec.fromConstraints(const BoxConstraints(maxWidth: 960, maxHeight: 600)).layout, PisonetLayoutClass.compactLandscape);
    expect(PisonetResponsiveSpec.fromConstraints(const BoxConstraints(maxWidth: 1280, maxHeight: 800)).layout, PisonetLayoutClass.tabletLandscape);
    expect(PisonetResponsiveSpec.fromConstraints(const BoxConstraints(maxWidth: 1340, maxHeight: 800)).layout, PisonetLayoutClass.wideLandscape);
  });

  test('dynamic identity and reusable ornamental components exist', () {
    for (final component in ['OrnateFrame', 'OrnateCard', 'PisonetOrnateButton', 'MythicSectionRail', 'MythicSlider', 'MythicToggle', 'StatusBadge', 'PlayerMedallion', 'RankCrest', 'MythicEmptyState', 'MythicLoadingState', 'MythicConfirmationPanel']) {
      expect(architecture, contains('class $component'));
    }
    expect(architecture, contains('ImageProvider? avatar'));
    expect(architecture, contains('errorBuilder'));
  });

  test('component gallery is reachable only through the development tray', () {
    expect(gallery, contains('class UiComponentGalleryScreen'));
    expect(play, contains("widget.testTray ? ["));
    expect(play, contains('UiComponentGalleryScreen'));
  });
}
