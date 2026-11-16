import 'package:flutter/material.dart';
import 'mythic_ui.dart';
import 'ui_sfx.dart';
import 'accessibility_text.dart';

enum PisonetLayoutClass {
  smallPhone,
  phone,
  largePhone,
  tabletPortrait,
  compactLandscape,
  tabletLandscape,
  wideLandscape,
}

@immutable
class PisonetResponsiveSpec {
  const PisonetResponsiveSpec({required this.layout, required this.size});
  final PisonetLayoutClass layout;
  final Size size;

  bool get isPortrait => size.height >= size.width;
  bool get isLandscape => !isPortrait;
  bool get isPhone => switch (layout) {
        PisonetLayoutClass.smallPhone || PisonetLayoutClass.phone || PisonetLayoutClass.largePhone => true,
        _ => false,
      };
  bool get isTablet => !isPhone;
  double get pagePadding => switch (layout) {
        PisonetLayoutClass.smallPhone => 14,
        PisonetLayoutClass.phone => 16,
        PisonetLayoutClass.largePhone => 18,
        PisonetLayoutClass.compactLandscape => 20,
        PisonetLayoutClass.tabletPortrait => 24,
        PisonetLayoutClass.tabletLandscape => 28,
        PisonetLayoutClass.wideLandscape => 36,
      };
  double get gap => isPhone ? 10 : 14;
  int get preferredColumns => switch (layout) {
        PisonetLayoutClass.smallPhone || PisonetLayoutClass.phone || PisonetLayoutClass.largePhone => 2,
        PisonetLayoutClass.tabletPortrait => 2,
        PisonetLayoutClass.compactLandscape => 3,
        PisonetLayoutClass.tabletLandscape || PisonetLayoutClass.wideLandscape => 4,
      };

  static PisonetResponsiveSpec fromConstraints(BoxConstraints constraints) {
    final size = Size(constraints.maxWidth, constraints.maxHeight);
    final shortest = size.shortestSide;
    final portrait = size.height >= size.width;
    final layout = portrait
        ? (shortest < 380
            ? PisonetLayoutClass.smallPhone
            : shortest < 420
                ? PisonetLayoutClass.phone
                : shortest < 600
                    ? PisonetLayoutClass.largePhone
                    : PisonetLayoutClass.tabletPortrait)
        : (size.width < 1000
            ? PisonetLayoutClass.compactLandscape
            : size.width < 1320
                ? PisonetLayoutClass.tabletLandscape
                : PisonetLayoutClass.wideLandscape);
    return PisonetResponsiveSpec(layout: layout, size: size);
  }
}

class PisonetResponsiveBuilder extends StatelessWidget {
  const PisonetResponsiveBuilder({super.key, required this.builder});
  final Widget Function(BuildContext context, PisonetResponsiveSpec spec) builder;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => builder(context, PisonetResponsiveSpec.fromConstraints(constraints)),
      );
}

class PisonetScreenScaffold extends StatelessWidget {
  const PisonetScreenScaffold({
    super.key,
    required this.title,
    required this.baybayin,
    required this.body,
    this.actions = const [],
    this.showBack = true,
  });
  final String title;
  final String baybayin;
  final Widget body;
  final List<Widget> actions;
  final bool showBack;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: PisonetScreenHeader(title: title, baybayin: baybayin, actions: actions, showBack: showBack),
        body: MythicBackdrop(child: SafeArea(top: false, child: body)),
      );
}

class OrnateFrame extends StatelessWidget {
  const OrnateFrame({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.selected = false,
    this.enabled = true,
    this.singleTopRail = false,
  });
  final Widget child;
  final EdgeInsets padding;
  final bool selected;
  final bool enabled;
  final bool singleTopRail;
  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _OrnateFramePainter(selected: selected, enabled: enabled, singleTopRail: singleTopRail),
        child: Container(
          padding: padding.add(const EdgeInsets.all(5)),
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xF212242C), Color(0xF8071116)]),
          ),
          child: Opacity(opacity: enabled ? 1 : .48, child: child),
        ),
      );
}

class _OrnateFramePainter extends CustomPainter {
  const _OrnateFramePainter({required this.selected, required this.enabled, required this.singleTopRail});
  final bool selected;
  final bool enabled;
  final bool singleTopRail;
  @override
  void paint(Canvas canvas, Size size) {
    final color = enabled ? (selected ? MythicColors.brassBright : MythicColors.brass) : MythicColors.border;
    final outer = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = selected ? 1.6 : 1.1;
    final inner = Paint()..color = color.withValues(alpha: .42)..style = PaintingStyle.stroke..strokeWidth = .8;
    if (singleTopRail) {
      final centerX = size.width / 2;
      const railGap = 10.0;
      const diamondHalf = 4.5;
      final borderPath = Path()
        ..moveTo(0, 0)
        ..lineTo(centerX - railGap, 0)
        ..moveTo(centerX + railGap, 0)
        ..lineTo(size.width, 0)
        ..moveTo(size.width, 0)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..lineTo(0, 0);
      canvas.drawPath(borderPath, outer);
      final diamond = Path()
        ..moveTo(centerX, 0)
        ..lineTo(centerX + diamondHalf, diamondHalf)
        ..lineTo(centerX, diamondHalf * 2)
        ..lineTo(centerX - diamondHalf, diamondHalf)
        ..close();
      canvas.drawPath(diamond, outer);
      final innerPath = Path()
        ..moveTo(5, 5)
        ..lineTo(5, size.height - 5)
        ..lineTo(size.width - 5, size.height - 5)
        ..lineTo(size.width - 5, 5);
      canvas.drawPath(innerPath, inner);
    } else {
      canvas.drawRect(Offset.zero & size, outer);
      canvas.drawRect(Rect.fromLTWH(5, 5, size.width - 10, size.height - 10), inner);
    }
    const corner = 14.0;
    for (final origin in [Offset.zero, Offset(size.width, 0), Offset(0, size.height), Offset(size.width, size.height)]) {
      final sx = origin.dx == 0 ? 1.0 : -1.0;
      final sy = origin.dy == 0 ? 1.0 : -1.0;
      final path = Path()
        ..moveTo(origin.dx, origin.dy + sy * corner)
        ..lineTo(origin.dx + sx * 6, origin.dy + sy * 6)
        ..lineTo(origin.dx + sx * corner, origin.dy);
      canvas.drawPath(path, outer);
    }
  }
  @override
  bool shouldRepaint(covariant _OrnateFramePainter oldDelegate) => oldDelegate.selected != selected || oldDelegate.enabled != enabled || oldDelegate.singleTopRail != singleTopRail;
}

class OrnateCard extends StatelessWidget {
  const OrnateCard({super.key, required this.child, this.onTap, this.selected = false, this.enabled = true, this.semanticLabel});
  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final bool enabled;
  final String? semanticLabel;
  @override
  Widget build(BuildContext context) => Semantics(
        button: onTap != null,
        enabled: enabled,
        label: semanticLabel,
        child: InkWell(
          onTap: onTap == null
              ? null
              : enabled
                  ? () { UiSfx.instance.tap(); onTap!(); }
                  : () => UiSfx.instance.invalid(),
          child: OrnateFrame(selected: selected, enabled: enabled, child: child),
        ),
      );
}

class PisonetOrnateButton extends StatelessWidget {
  const PisonetOrnateButton({super.key, required this.label, this.icon, this.onPressed, this.primary = false, this.destructive = false});
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool primary;
  final bool destructive;
  @override
  Widget build(BuildContext context) {
    final foreground = destructive ? MythicColors.danger : MythicColors.brassBright;
    final child = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
        if (icon != null) ...[Icon(icon, size: 19), const SizedBox(width: 8)],
        Flexible(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: .8))),
      ]),
    );
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      child: ExcludeSemantics(
        child: primary
            ? FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(48, 48)), onPressed: onPressed, child: child)
            : OutlinedButton(style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48), foregroundColor: foreground, side: BorderSide(color: destructive ? MythicColors.danger : MythicColors.border)), onPressed: onPressed, child: child),
      ),
    );
  }
}

class MythicSectionRail extends StatelessWidget {
  const MythicSectionRail({super.key, required this.items, required this.selectedIndex, required this.onSelected});
  final List<(IconData, String)> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  @override
  Widget build(BuildContext context) => Column(children: [
        for (var i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OrnateCard(
              selected: i == selectedIndex,
              onTap: () => onSelected(i),
              child: Row(children: [Icon(items[i].$1, color: MythicColors.brassBright), const SizedBox(width: 12), Expanded(child: Text(items[i].$2, style: const TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.w700)))]),
            ),
          ),
      ]);
}

class MythicSlider extends StatelessWidget {
  const MythicSlider({super.key, required this.label, required this.value, required this.onChanged, this.icon});
  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Row(children: [
        if (icon != null) ...[Icon(icon, color: MythicColors.brass, size: 21), const SizedBox(width: 10)],
        SizedBox(width: 92, child: Text(label, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright))),
        Expanded(child: Slider(value: value, onChanged: onChanged, onChangeEnd: (_) => UiSfx.instance.confirm())),
        SizedBox(width: 44, child: Text('${(value * 100).round()}%', textAlign: TextAlign.end)),
      ]);
}

class MythicToggle extends StatelessWidget {
  const MythicToggle({super.key, required this.label, required this.value, required this.onChanged, this.subtitle});
  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => SwitchListTile(
        title: Text(label, style: const TextStyle(fontFamily: 'Cinzel')),
        subtitle: subtitle == null ? null : AccessibilityTextScope(role:AccessibilityTextRole.reading,child:Text(subtitle!,style:const TextStyle(color:MythicColors.muted))),
        value: value,
        activeThumbColor: MythicColors.brassBright,
        onChanged: (next) { UiSfx.instance.tap(); onChanged(next); },
      );
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, this.color = MythicColors.success, this.icon});
  final String label;
  final Color color;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Status: $label',
        child: ExcludeSemantics(child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(border: Border.all(color: color.withValues(alpha: .75)), color: color.withValues(alpha: .1)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [if (icon != null) ...[Icon(icon, color: color, size: 15), const SizedBox(width: 6)], Text(label, style: TextStyle(color: color, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w800))]),
        )),
      );
}

class PlayerMedallion extends StatelessWidget {
  const PlayerMedallion({super.key, this.avatar, this.initials, this.size = 112});
  final ImageProvider? avatar;
  final String? initials;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * .055),
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: const RadialGradient(colors: [Color(0xFF4B361A), Color(0xFF111514)]), border: Border.all(color: MythicColors.brassBright, width: 1.6)),
        child: ClipOval(
          child: avatar != null
              ? Image(image: avatar!, fit: BoxFit.cover, errorBuilder: (_, _, _) => _fallback())
              : _fallback(),
        ),
      );
  Widget _fallback() => Container(color: const Color(0xFF101516), alignment: Alignment.center, child: initials != null && initials!.isNotEmpty ? Text(initials!, style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: size * .28, fontWeight: FontWeight.w700)) : Icon(Icons.person_outline, color: MythicColors.brassBright, size: size * .5));
}

class RankCrest extends StatelessWidget {
  const RankCrest({super.key, required this.rank, this.caption = 'CURRENT RANK', this.onView});
  final String rank;
  final String caption;
  final VoidCallback? onView;
  @override
  Widget build(BuildContext context) => OrnateFrame(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.workspace_premium_outlined, color: MythicColors.brassBright, size: 30),
        const SizedBox(height: 5),
        Text(caption, style: const TextStyle(color: MythicColors.muted, fontSize: 11, letterSpacing: 1.3)),
        Text(rank, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 24)),
        if (onView != null) ...[const SizedBox(height: 8), PisonetOrnateButton(label: 'VIEW RANK', onPressed: onView)],
      ]));
}

class MythicEmptyState extends StatelessWidget {
  const MythicEmptyState({super.key, required this.title, required this.message, this.icon = Icons.search_off, this.action});
  final String title;
  final String message;
  final IconData icon;
  final Widget? action;
  @override
  Widget build(BuildContext context) => OrnateFrame(child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: MythicColors.brass, size: 46), const SizedBox(height: 12), Text(title, style: const TextStyle(fontFamily: 'Cinzel', fontSize: 20, color: MythicColors.brassBright)), const SizedBox(height: 6), Text(message, textAlign: TextAlign.center, style: const TextStyle(color: MythicColors.muted)), if (action != null) ...[const SizedBox(height: 16), action!]])));
}

class MythicLoadingState extends StatelessWidget {
  const MythicLoadingState({super.key, this.label = 'PREPARING ADVENTURE'});
  final String label;
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const CircularProgressIndicator(color: MythicColors.brassBright), const SizedBox(height: 14), Text(label, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, letterSpacing: 1.2))]));
}

class MythicConfirmationPanel extends StatelessWidget {
  const MythicConfirmationPanel({super.key, required this.title, required this.message, required this.confirmLabel, required this.onConfirm, required this.onCancel, this.destructive = false});
  final String title;
  final String message;
  final String confirmLabel;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final bool destructive;
  @override
  Widget build(BuildContext context) => OrnateFrame(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(title, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Cinzel', fontSize: 21, color: MythicColors.brassBright)), const SizedBox(height: 8), Text(message, textAlign: TextAlign.center, style: const TextStyle(color: MythicColors.muted)), const SizedBox(height: 18), Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [PisonetOrnateButton(label: 'CANCEL', onPressed: onCancel), PisonetOrnateButton(label: confirmLabel, primary: !destructive, destructive: destructive, onPressed: onConfirm)])]));
}
