import 'package:flutter/widgets.dart';

/// Tracks finite live Court animations; idle/victory loops are excluded.
class SuroyActionPresentationActivity {
  final Set<AnimationController> _controllers = {};
  void addAll(Iterable<AnimationController> controllers) => _controllers.addAll(controllers);
  void removeAll(Iterable<AnimationController> controllers) => _controllers.removeAll(controllers);
  bool get busy => _controllers.any((controller) => controller.isAnimating);
}
class SuroyActionPresentationScope extends InheritedWidget {
  const SuroyActionPresentationScope({super.key, required this.activity, required super.child});
  final SuroyActionPresentationActivity activity;
  static SuroyActionPresentationActivity? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SuroyActionPresentationScope>()?.activity;
  @override bool updateShouldNotify(SuroyActionPresentationScope oldWidget) =>
      !identical(activity, oldWidget.activity);
}
