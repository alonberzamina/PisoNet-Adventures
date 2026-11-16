import 'dart:ui';
import 'package:flutter/services.dart';

class OrientationPolicy {
  // Explicitly allow every rotation on tablets. Using all four orientations
  // avoids leaving Android in a portrait-compatible/letterboxed state after a
  // prior phone-only lock or hot restart.
  static const List<DeviceOrientation> unrestricted = <DeviceOrientation>[
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  static bool get isTablet {
    final views = PlatformDispatcher.instance.views;
    if (views.isEmpty) return false;
    final view = views.first;

    // IMPORTANT: classify from the physical DISPLAY, not the current Flutter
    // view. The view can already be portrait-letterboxed, which would make a
    // tablet look like a phone and permanently re-apply the portrait lock.
    final display = view.display;
    final dpr = display.devicePixelRatio;
    if (dpr <= 0) return false;
    final logicalDisplay = display.size / dpr;
    return logicalDisplay.shortestSide >= 600;
  }

  static Future<void> clearForBootstrap() =>
      SystemChrome.setPreferredOrientations(unrestricted);

  static Future<void> applyMenuPolicy() => SystemChrome.setPreferredOrientations(
        isTablet
            ? unrestricted
            : const <DeviceOrientation>[
                DeviceOrientation.portraitUp,
                DeviceOrientation.portraitDown,
              ],
      );

  static Future<void> applyCourtPolicy() => SystemChrome.setPreferredOrientations(
        const <DeviceOrientation>[
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ],
      );
}
