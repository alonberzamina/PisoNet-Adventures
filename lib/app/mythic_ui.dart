import 'package:flutter/material.dart';
import 'ui_sfx.dart';

abstract final class MythicColors {
  static const background = Color(0xFF050A0D);
  static const surface = Color(0xFF091217);
  static const surfaceRaised = Color(0xFF0D181D);
  static const brass = Color(0xFFC58A3A);
  static const brassBright = Color(0xFFE1B66D);
  static const ink = Color(0xFFF1E3C7);
  static const muted = Color(0xFFA89678);
  static const border = Color(0xFF63451F);
  static const success = Color(0xFF91A936);
  static const warning = Color(0xFFD49A39);
  static const danger = Color(0xFFB84B42);
}

ThemeData buildMythicTheme({bool highContrast=false}) => ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: highContrast?Colors.black:MythicColors.background,
      colorScheme: ColorScheme.dark(
        primary: highContrast?const Color(0xFFFFD678):MythicColors.brass,
        secondary: highContrast?Colors.white:MythicColors.brassBright,
        surface: highContrast?const Color(0xFF030303):MythicColors.surface,
        error: highContrast?const Color(0xFFFF6B62):MythicColors.danger,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: highContrast?Colors.black:const Color(0xFF071116),
        foregroundColor: highContrast?Colors.white:MythicColors.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      dividerColor: MythicColors.border,
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontWeight: FontWeight.w700),
        headlineMedium: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontWeight: FontWeight.w700),
        titleLarge: TextStyle(fontFamily: 'Cinzel', color: MythicColors.ink, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontFamily: 'Cinzel', color: MythicColors.ink, fontWeight: FontWeight.w700),
      ),
      cardTheme: CardThemeData(
        color: MythicColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: MythicColors.border),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: highContrast?const Color(0xFF5E4300):const Color(0xFF4B3A18),
          foregroundColor: highContrast?Colors.white:MythicColors.ink,
          side: BorderSide(color: highContrast?const Color(0xFFFFD678):MythicColors.brass),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.1),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: highContrast?Colors.white:MythicColors.brassBright,
          side: BorderSide(color: highContrast?const Color(0xFFFFD678):MythicColors.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: .8),
        ),
      ),
    );

class PisonetScreenHeader extends StatelessWidget implements PreferredSizeWidget {
  const PisonetScreenHeader({
    super.key,
    required this.title,
    required this.baybayin,
    this.actions = const [],
    this.showBack = true,
  });
  final String title;
  final String baybayin;
  final List<Widget> actions;
  final bool showBack;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) => AppBar(
        automaticallyImplyLeading: false,
        leading: showBack
            ? IconButton(
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  UiSfx.instance.back();
                  Navigator.maybePop(context);
                },
              )
            : null,
        toolbarHeight: 64,
        titleSpacing: showBack ? 0 : 20,
        title: Semantics(
          header: true,
          label: '$title screen',
          child: ExcludeSemantics(child: Stack(
            alignment: Alignment.centerLeft,
            children: [
            Text(
              baybayin,
              maxLines: 1,
              style: const TextStyle(
                fontFamily: 'NotoSansTagalog',
                color: Color(0x176E532D),
                fontSize: 32,
                letterSpacing: 5,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Cinzel',
                color: MythicColors.brassBright,
                fontSize: 21,
                fontWeight: FontWeight.w700,
                letterSpacing: .7,
                shadows: [Shadow(color: Colors.black, blurRadius: 8, offset: Offset(0, 2))],
              ),
            ),
            ],
          )),
        ),
        actions: actions,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: MythicColors.border),
        ),
      );
}

class MythicPanel extends StatelessWidget {
  const MythicPanel({super.key, required this.child, this.padding = const EdgeInsets.all(18)});
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF122129), Color(0xFF071116)]),
          border: Border.all(color: MythicColors.border),
          boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 18, offset: Offset(0, 8))],
        ),
        foregroundDecoration: BoxDecoration(border: Border.all(color: const Color(0x397F5A2B), width: 4)),
        child: child,
      );
}

class MythicImageHero extends StatelessWidget {
  const MythicImageHero({
    super.key,
    required this.imageAsset,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String imageAsset;
  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: MediaQuery.sizeOf(context).width < 600 ? 2.05 : 3.8,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: MythicColors.brass, width: 1.1),
            image: DecorationImage(image: AssetImage(imageAsset), fit: BoxFit.cover),
          ),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x22000000), Color(0xE8071116)],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xB5121718),
                    border: Border.all(color: MythicColors.brassBright),
                  ),
                  child: Icon(icon, color: MythicColors.brassBright, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(eyebrow, style: const TextStyle(color: MythicColors.brassBright, fontSize: 9, letterSpacing: 2.2, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(title, style: const TextStyle(fontFamily: 'Cinzel', fontSize: 24, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: MythicColors.muted, fontSize: 12)),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      );
}

class MythicMenuTile extends StatelessWidget {
  const MythicMenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.enabled = true,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool enabled;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          onTap: enabled
              ? () {
                  UiSfx.instance.tap();
                  onTap();
                }
              : () => UiSfx.instance.invalid(),
          borderRadius: BorderRadius.circular(3),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: enabled
                  ? const LinearGradient(colors: [Color(0xFF122129), Color(0xFF071116)])
                  : const LinearGradient(colors: [Color(0x88122129), Color(0x88071116)]),
              border: Border.all(color: MythicColors.border),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Row(children: [
              Icon(icon, color: enabled ? MythicColors.brass : MythicColors.muted),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(color: MythicColors.ink, fontWeight: FontWeight.w800, letterSpacing: .7)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(subtitle!, style: const TextStyle(color: MythicColors.muted, fontSize: 12)),
                  ],
                ]),
              ),
              trailing ?? const Icon(Icons.chevron_right, color: MythicColors.brass),
            ]),
          ),
        ),
      );
}

class MythicPageBody extends StatelessWidget {
  const MythicPageBody({super.key, required this.child, this.maxWidth = 960});
  final Widget child;
  final double maxWidth;
  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: child,
            ),
          ),
        ),
      );
}

class MythicBackdrop extends StatelessWidget {
  const MythicBackdrop({super.key, required this.child, this.glowAlignment = const Alignment(-.65, -.15)});
  final Widget child;
  final Alignment glowAlignment;

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: MythicColors.background),
          const Positioned.fill(
            child: Image(
              image: AssetImage('assets/ui/mockup_graphics/mythic_frame_background.png'),
              fit: BoxFit.cover,
              opacity: AlwaysStoppedAnimation(.72),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: glowAlignment,
                radius: 1.15,
                colors: const [Color(0x353D2B12), Color(0x120E241E), Colors.transparent],
                stops: const [0, .48, 1],
              ),
            ),
          ),
          const CustomPaint(painter: _MythicPatternPainter()),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: 1.05,
                colors: [Colors.transparent, Colors.black.withValues(alpha: .58)],
                stops: const [.48, 1],
              ),
            ),
          ),
          child,
        ],
      );
}

class _MythicPatternPainter extends CustomPainter {
  const _MythicPatternPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final faint = Paint()
      ..color = MythicColors.brass.withValues(alpha: .055)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final stronger = Paint()
      ..color = MythicColors.brass.withValues(alpha: .11)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const cell = 72.0;
    for (double x = -cell; x < size.width + cell; x += cell) {
      for (double y = -cell; y < size.height + cell; y += cell) {
        final center = Offset(x + ((y ~/ cell).isOdd ? cell / 2 : 0), y);
        final path = Path()
          ..moveTo(center.dx, center.dy - 10)
          ..lineTo(center.dx + 10, center.dy)
          ..lineTo(center.dx, center.dy + 10)
          ..lineTo(center.dx - 10, center.dy)
          ..close();
        canvas.drawPath(path, faint);
        canvas.drawCircle(center, 2, faint);
      }
    }
    final horizon = size.height * .84;
    canvas.drawLine(Offset(size.width * .05, horizon), Offset(size.width * .95, horizon), stronger);
    for (final factor in [.25, .5, .75]) {
      final x = size.width * factor;
      final path = Path()
        ..moveTo(x - 16, horizon)
        ..lineTo(x, horizon - 10)
        ..lineTo(x + 16, horizon)
        ..lineTo(x, horizon + 10)
        ..close();
      canvas.drawPath(path, stronger);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PisonetBrand extends StatelessWidget {
  const PisonetBrand({super.key, this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final titleSize = compact ? 38.0 : 58.0;
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: compact ? 0 : -10,
          child: Text(
            'ᜉᜒᜐᜓ',
            key: const ValueKey('piso-baybayin-brand'),
            style: TextStyle(
              fontFamily: 'NotoSansTagalog',
              color: MythicColors.brass.withValues(alpha: .13),
              fontSize: compact ? 82 : 132,
              letterSpacing: compact ? 9 : 15,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: compact ? 44 : 72),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('PISONET', style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: titleSize, height: .85, fontWeight: FontWeight.w700, letterSpacing: compact ? 2 : 4, shadows: const [Shadow(color: Colors.black, blurRadius: 12, offset: Offset(0, 3)), Shadow(color: Color(0x554A2D0B), blurRadius: 4)])),
            SizedBox(height: compact ? 10 : 14),
            Row(mainAxisSize: MainAxisSize.min, children: [
              const _BrandRule(),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('ADVENTURES', style: TextStyle(color: MythicColors.ink, fontSize: compact ? 14 : 18, fontWeight: FontWeight.w600, letterSpacing: compact ? 5 : 7))),
              const _BrandRule(),
            ]),
          ]),
        ),
      ],
    );
  }
}

class _BrandRule extends StatelessWidget {
  const _BrandRule();
  @override
  Widget build(BuildContext context) => Container(width: 42, height: 1, color: MythicColors.border);
}

class MythicNavigationCard extends StatefulWidget {
  const MythicNavigationCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.eyebrow,
    this.emphasis = false,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String? eyebrow;
  final VoidCallback onTap;
  final bool emphasis;
  @override
  State<MythicNavigationCard> createState() => _MythicNavigationCardState();
}

class _MythicNavigationCardState extends State<MythicNavigationCard> {
  bool hovered = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => hovered = true),
        onExit: (_) => setState(() => hovered = false),
        child: AnimatedScale(
          scale: hovered ? 1.012 : 1,
          duration: const Duration(milliseconds: 150),
          child: LayoutBuilder(builder: (context, constraints) {
            final dense = constraints.hasBoundedHeight && constraints.maxHeight < 78;
            return InkWell(
              onTap: () {
                UiSfx.instance.tap();
                widget.onTap();
              },
              customBorder: const _MockupCardBorder(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: EdgeInsets.symmetric(horizontal: dense ? 14 : 20, vertical: dense ? 6 : 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: widget.emphasis
                      ? const [Color(0xFF342612), Color(0xFF142025), Color(0xFF091217)]
                      : const [Color(0xFF122129), Color(0xFF09151A), Color(0xFF061015)],
                ),
                border: Border.all(color: hovered ? MythicColors.brassBright : const Color(0xFF7B5628), width: hovered ? 1.5 : 1),
                boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 18, offset: Offset(0, 8)), BoxShadow(color: Color(0x222D9F92), blurRadius: 10)],
              ),
              child: Stack(children: [
                const Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _CardOrnamentPainter()))),
                Row(children: [
                Container(
                  width: dense ? 40 : 50,
                  height: dense ? 40 : 50,
                  decoration: BoxDecoration(shape: BoxShape.circle, gradient: const RadialGradient(colors: [Color(0xFF473116), Color(0xFF11191B)]), border: Border.all(color: MythicColors.brass)),
                  child: Icon(widget.icon, color: MythicColors.brassBright, size: dense ? 21 : 25),
                ),
                const SizedBox(width: 16),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  if (!dense && widget.eyebrow != null) Text(widget.eyebrow!, style: const TextStyle(color: MythicColors.brass, fontSize: 9, letterSpacing: 2.2, fontWeight: FontWeight.w700)),
                  Text(widget.title, style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.ink, fontSize: dense ? 14 : (widget.emphasis ? 19 : 16), fontWeight: FontWeight.w700, letterSpacing: .5, shadows: const [Shadow(color: Colors.black, blurRadius: 5, offset: Offset(0, 2))])),
                  SizedBox(height: dense ? 2 : 4),
                  Text(widget.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: MythicColors.muted, fontSize: dense ? 10.5 : 12.5, letterSpacing: .2)),
                ])),
                const SizedBox(width: 10),
                const Icon(Icons.arrow_forward_ios_rounded, color: MythicColors.brass, size: 15),
                ]),
              ]),
              ),
            );
          }),
        ),
      );
}

class _MockupCardBorder extends RoundedRectangleBorder {
  const _MockupCardBorder() : super(borderRadius: const BorderRadius.all(Radius.circular(3)));
}

class _CardOrnamentPainter extends CustomPainter {
  const _CardOrnamentPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final fine = Paint()
      ..color = MythicColors.brass.withValues(alpha: .32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .7;
    final inner = Rect.fromLTWH(4, 4, size.width - 8, size.height - 8);
    canvas.drawRect(inner, fine);
    const arm = 11.0;
    for (final corner in <Offset>[
      const Offset(4, 4),
      Offset(size.width - 4, 4),
      Offset(4, size.height - 4),
      Offset(size.width - 4, size.height - 4),
    ]) {
      final left = corner.dx < size.width / 2;
      final top = corner.dy < size.height / 2;
      final path = Path()
        ..moveTo(corner.dx, corner.dy + (top ? arm : -arm))
        ..lineTo(corner.dx, corner.dy)
        ..lineTo(corner.dx + (left ? arm : -arm), corner.dy);
      canvas.drawPath(path, fine);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class IllustratedDestinationPanel extends StatefulWidget {
  const IllustratedDestinationPanel({
    super.key,
    required this.imageAsset,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.imageAlignment = Alignment.center,
    this.compact = false,
  });

  final String imageAsset;
  final String title;
  final String? subtitle;
  final Alignment imageAlignment;
  final VoidCallback onTap;
  final bool compact;

  @override
  State<IllustratedDestinationPanel> createState() => _IllustratedDestinationPanelState();
}

class _IllustratedDestinationPanelState extends State<IllustratedDestinationPanel> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedScale(
          scale: _hovered ? 1.008 : 1,
          duration: const Duration(milliseconds: 160),
          child: InkWell(
            onTap: () {
              UiSfx.instance.tap();
              widget.onTap();
            },
            customBorder: const _MockupCardBorder(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              decoration: BoxDecoration(
                color: const Color(0xFF071116),
                border: Border.all(color: _hovered ? MythicColors.brassBright : MythicColors.brass, width: _hovered ? 2 : 1.2),
                boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 22, offset: Offset(0, 10))],
              ),
              child: Stack(fit: StackFit.expand, children: [
                Image.asset(widget.imageAsset, fit: BoxFit.cover, alignment: widget.imageAlignment),
                const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0x22000000), Color(0xF2050A0D)], stops: [0, .55, 1]))),
                const Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _CardOrnamentPainter()))),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(widget.compact ? 10 : 16, 10, widget.compact ? 10 : 16, widget.compact ? 12 : 20),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(widget.title, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: widget.compact ? 15 : 22, fontWeight: FontWeight.w700, letterSpacing: .6, shadows: const [Shadow(color: Colors.black, blurRadius: 8, offset: Offset(0, 3))])),
                      if (widget.subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(widget.subtitle!, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: TextStyle(color: MythicColors.ink, fontSize: widget.compact ? 9.5 : 11, letterSpacing: .8)),
                      ],
                      SizedBox(height: widget.compact ? 6 : 8),
                      Container(width: widget.compact ? 54 : 82, height: 1, color: MythicColors.brass),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
        ),
      );
}
