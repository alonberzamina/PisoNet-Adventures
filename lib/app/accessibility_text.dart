import 'package:flutter/material.dart';

enum AccessibilityTextRole { reading, interface, tactical }

class AccessibilityScaleScope extends InheritedWidget {
  const AccessibilityScaleScope({
    super.key,
    required this.readingScale,
    required this.interfaceScale,
    required this.tacticalScale,
    required super.child,
  });

  final double readingScale;
  final double interfaceScale;
  final double tacticalScale;

  static AccessibilityScaleScope? maybeOf(BuildContext context)=>
      context.dependOnInheritedWidgetOfExactType<AccessibilityScaleScope>();

  double scaleFor(AccessibilityTextRole role)=>switch(role){
    AccessibilityTextRole.reading=>readingScale,
    AccessibilityTextRole.interface=>interfaceScale,
    AccessibilityTextRole.tactical=>tacticalScale,
  };

  @override
  bool updateShouldNotify(AccessibilityScaleScope oldWidget)=>
      readingScale!=oldWidget.readingScale ||
      interfaceScale!=oldWidget.interfaceScale ||
      tacticalScale!=oldWidget.tacticalScale;
}

class AccessibilityTextScope extends StatelessWidget {
  const AccessibilityTextScope({super.key,required this.role,required this.child});
  final AccessibilityTextRole role;
  final Widget child;

  @override
  Widget build(BuildContext context){
    final media=MediaQuery.of(context);
    final stored=AccessibilityScaleScope.maybeOf(context);
    final current=(media.textScaler.scale(16)/16).clamp(1.0,1.5).toDouble();
    final scale=stored?.scaleFor(role) ?? switch(role){
      AccessibilityTextRole.reading=>current,
      AccessibilityTextRole.interface=>current.clamp(1.0,1.25).toDouble(),
      AccessibilityTextRole.tactical=>1.0,
    };
    return MediaQuery(
      data:media.copyWith(textScaler:TextScaler.linear(scale)),
      child:child,
    );
  }
}
