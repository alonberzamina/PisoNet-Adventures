import 'package:flutter/material.dart';
import 'app/orientation_policy.dart';
import 'app/pisonet_adventures_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // B2.47.3: remove stale phone/tablet orientation requests first. HomeScreen
  // applies the real menu policy after the first full set of window metrics.
  OrientationPolicy.clearForBootstrap();
  runApp(const PisoNetAdventuresApp());
}
