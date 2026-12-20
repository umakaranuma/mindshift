// ignore_for_file: prefer_initializing_formals
import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/brand.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_meta.dart';

// ---------------------------------------------------------------- cards
class BentoCard extends StatelessWidget {
  const BentoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.gradient,
    this.borderColor,
    this.radius = 24,
  });
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  final Gradient? gradient;
  final Color? borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    // Light mode is flat white: tints and gradients become a white card with
    // a coloured outline.
    final flat = !C.dark;
    Color? edge = borderColor;
    if (flat && edge == null && gradient is LinearGradient) {
      edge = (gradient as LinearGradient).colors.first.withValues(alpha: .45);
    }
    final box = Ink(
      decoration: BoxDecoration(
        color: flat ? C.card : (gradient == null ? (color ?? C.card) : null),
        gradient: flat ? null : gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: edge ?? C.border),
      ),
      padding: padding,
      child: child,
    );
    return Material(
      color: Colors.transparent,
      child: onTap == null
          ? box
          : InkWell(
              borderRadius: BorderRadius.circular(radius),
              onTap: onTap,
              child: box,
            ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing, this.padding});
  final String text;
  final Widget? trailing;
  final EdgeInsets? padding;
  @override
  Widget build(BuildContext context) => Padding(
    padding: padding ?? const EdgeInsets.fromLTRB(4, 22, 4, 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
              color: C.muted,
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

class Pill extends StatelessWidget {
  const Pill(
    this.label, {
    super.key,
    this.selected = false,
    this.onTap,
    this.icon,
    this.color,
  });
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? C.mint;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? c.withValues(alpha: .14) : C.card,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: selected ? c : C.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon case final IconData ic) ...[
              Icon(ic, size: 15, color: selected ? c : C.muted),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? c : C.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SegToggle<T> extends StatelessWidget {
  const SegToggle({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });
  final T value;
  final Map<T, String> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: C.border),
      ),
      child: Row(
        children: [
          for (final e in items.entries)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(e.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: e.key == value ? C.card2 : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: e.key == value ? C.border : Colors.transparent,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    e.value,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: e.key == value ? C.text : C.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton(
    this.label, {
    super.key,
    this.onTap,
    this.icon,
    Color? color,
    this.expand = true,
  }) : _color = color;
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? _color;
  Color get color => _color ?? C.mint;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return SizedBox(
      width: expand ? double.infinity : null,
      height: 54,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: C.onAccent,
          disabledBackgroundColor: C.card2,
          disabledForegroundColor: C.faint,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: enabled ? C.onAccent : C.faint),
              const SizedBox(width: 8),
            ],
            Text(label),
          ],
        ),
      ),
    );
  }
}

class GhostButton extends StatelessWidget {
  const GhostButton(
    this.label, {
    super.key,
    this.onTap,
    this.icon,
    this.expand = false,
  });
  final bool expand;
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    width: expand ? double.infinity : null,
    child: OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: C.text,
        side: BorderSide(color: C.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
          Text(label),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------- rings
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.color,
    this.size = 120,
    this.stroke = 11,
    this.child,
    this.duration = const Duration(milliseconds: 700),
  });
  final double value; // 0..1
  final Color color;
  final double size;
  final double stroke;
  final Widget? child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value.clamp(0.0, 1.0)),
        duration: duration,
        curve: Curves.easeOutCubic,
        builder: (_, v, _) => CustomPaint(
          painter: _RingPainter(v, color, stroke),
          child: Padding(
            padding: EdgeInsets.all(stroke + 6),
            child: Center(
              child: FittedBox(fit: BoxFit.scaleDown, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v, this.color, this.stroke);
  final double v;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (size.shortestSide - stroke) / 2;
    final c = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = color.withValues(alpha: .13),
    );
    if (v <= 0) return;
    canvas.drawArc(
      rect,
      -pi / 2,
      2 * pi * v,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.v != v || o.color != color || o.stroke != stroke;
}

// ------------------------------------------------------------- app icon
class AppIcon extends StatelessWidget {
  const AppIcon(this.pkg, {super.key, this.size = 40});
  final String pkg;
  final double size;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppMetaStore>();
    store.request(pkg);
    final icon = store.of(pkg)?.icon;
    final radius = BorderRadius.circular(size * .28);
    if (icon != null) {
      return ClipRRect(
        borderRadius: radius,
        child: Image.memory(
          icon,
          width: size,
          height: size,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
        ),
      );
    }
    final brand = brandOf(pkg);
    final color = brand?.color ?? C.muted;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .15),
        borderRadius: radius,
        border: Border.all(color: color.withValues(alpha: .35)),
      ),
      alignment: Alignment.center,
      child: brand != null
          ? FaIcon(brand.icon, size: size * .48, color: color)
          : Text(
              fallbackName(pkg).characters.first.toUpperCase(),
              style: TextStyle(
                fontSize: size * .42,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
    );
  }
}

String appLabel(BuildContext context, String pkg) {
  final m = context.read<AppMetaStore>().of(pkg);
  return m?.label ?? fallbackName(pkg);
}

class AppLabel extends StatelessWidget {
  const AppLabel(this.pkg, {super.key, this.style});
  final String pkg;
  final TextStyle? style;
  @override
  Widget build(BuildContext context) {
    final m = context.watch<AppMetaStore>().of(pkg);
    return Text(
      m?.label ?? fallbackName(pkg),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}

// ------------------------------------------------------------ brain art
Color brainColor(int score) {
  if (score < 35) return C.mint;
  if (score < 70) return Color.lerp(C.mint, C.amber, (score - 35) / 35)!;
  return Color.lerp(C.amber, C.coral, ((score - 70) / 30).clamp(0, 1))!;
}

class BrainAvatar extends StatefulWidget {
  const BrainAvatar({super.key, required this.score, this.size = 150});
  final int score;
  final double size;
  @override
  State<BrainAvatar> createState() => _BrainAvatarState();
}

class _BrainAvatarState extends State<BrainAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) => SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: _BrainPainter(
            widget.score,
            Curves.easeInOut.transform(_c.value),
          ),
        ),
      ),
    );
  }
}

class _BrainPainter extends CustomPainter {
  _BrainPainter(this.score, this.t);
  final int score;
  final double t;

  static Path _left() => Path()
    ..moveTo(11.2, 4.2)
    ..cubicTo(8.4, 2.8, 5.2, 4.2, 4.6, 7.2)
    ..cubicTo(3.0, 8.2, 2.6, 10.8, 3.6, 12.4)
    ..cubicTo(3.0, 14.4, 4.0, 16.6, 6.0, 17.2)
    ..cubicTo(6.5, 19.4, 9.2, 20.8, 11.2, 19.6)
    ..close();

  static Path _fold() => Path()
    ..moveTo(6.5, 9.0)
    ..cubicTo(8.0, 9.6, 8.6, 11.0, 8.2, 12.4)
    ..moveTo(7.0, 14.8)
    ..cubicTo(8.4, 14.4, 9.4, 15.0, 9.8, 16.2)
    ..moveTo(8.0, 5.8)
    ..cubicTo(9.0, 6.4, 9.7, 7.4, 9.6, 8.7);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final right = Color.lerp(C.mint, C.coral, (score / 100).clamp(0, 1))!;
    final left = score >= 70 ? Color.lerp(C.mint, C.amber, .5)! : C.mint;
    final dim = score >= 70 ? .55 : 1.0;

    final flat = !C.dark;
    // glow (dark mode only)
    final glowR = size.width * (.50 + .03 * t);
    if (!flat) {
      canvas.drawCircle(
        size.center(Offset.zero),
        glowR,
        Paint()
          ..shader =
              RadialGradient(
                colors: [
                  Color.lerp(
                    left,
                    right,
                    .5,
                  )!.withValues(alpha: .20 * dim + .05 * t),
                  Colors.transparent,
                ],
              ).createShader(
                Rect.fromCircle(
                  center: size.center(Offset.zero),
                  radius: glowR,
                ),
              ),
      );
    }

    void half(bool isRight) {
      canvas.save();
      canvas.scale(s, s);
      if (isRight) {
        canvas.translate(24, 0);
        canvas.scale(-1, 1);
      }
      final col = isRight ? right : left;
      final p = _left();
      canvas.drawPath(
        p,
        Paint()
          ..color = col.withValues(alpha: .18 * dim + .05 * t)
          ..style = PaintingStyle.fill,
      );
      if (!flat) {
        canvas.drawPath(
          p,
          Paint()
            ..color = col.withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4),
        );
      }
      canvas.drawPath(
        p,
        Paint()
          ..color = col.withValues(alpha: dim)
          ..style = PaintingStyle.stroke
          ..strokeWidth = .9
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(
        _fold(),
        Paint()
          ..color = col.withValues(alpha: .85 * dim)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = .8,
      );
      // neural nodes
      for (final n in const [
        Offset(6.5, 9.0),
        Offset(8.2, 12.4),
        Offset(7.0, 14.8),
        Offset(9.8, 16.2),
        Offset(8.0, 5.8),
        Offset(9.6, 8.7),
      ]) {
        canvas.drawCircle(
          n,
          .55 + .12 * t,
          Paint()..color = col.withValues(alpha: dim),
        );
      }
      canvas.restore();
    }

    half(false);
    half(true);
  }

  @override
  bool shouldRepaint(_BrainPainter o) => o.score != score || o.t != t;
}

// ------------------------------------------------------------ floating nav
class NavItemData {
  const NavItemData(this.icon, this.label);
  final IconData icon;
  final String label;
}

class FloatingNav extends StatelessWidget {
  const FloatingNav({
    super.key,
    required this.index,
    required this.items,
    required this.onTap,
  });
  final int index;
  final List<NavItemData> items;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: C.dark
                ? ImageFilter.blur(sigmaX: 18, sigmaY: 18)
                : ImageFilter.blur(sigmaX: 0, sigmaY: 0),
            child: Container(
              height: 68,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: C.dark ? C.card.withValues(alpha: .88) : C.card,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: C.border),
                boxShadow: C.dark
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .5),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      flex: i == index ? 21 : 13,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onTap(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutCubic,
                          decoration: BoxDecoration(
                            color: i == index
                                ? C.mint.withValues(alpha: .14)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                items[i].icon,
                                size: 23,
                                color: i == index ? C.mint : C.muted,
                              ),
                              if (i == index) ...[
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    items[i].label,
                                    maxLines: 1,
                                    overflow: TextOverflow.fade,
                                    softWrap: false,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: C.mint,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------- heatmap
class Heatmap extends StatelessWidget {
  const Heatmap({
    super.key,
    required this.days,
    required this.intensity,
    required this.color,
    this.onTapDay,
    this.maxCell = 22,
  });
  final double maxCell;
  final int days;
  final double? Function(String date) intensity; // 0..1, null = no data
  final Color color;
  final ValueChanged<String>? onTapDay;

  @override
  Widget build(BuildContext context) {
    final today = midnight(DateTime.now());
    final start = addDays(today, -(days - 1));
    // align the grid so rows are Mon..Sun
    final lead = start.weekday - 1;
    final totalCells = lead + days;
    final cols = (totalCells / 7).ceil();
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 3.0;
        final cell = min(maxCell, (c.maxWidth - gap * (cols - 1)) / cols);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var col = 0; col < cols; col++)
              Padding(
                padding: EdgeInsets.only(right: col == cols - 1 ? 0 : gap),
                child: Column(
                  children: [
                    for (var row = 0; row < 7; row++)
                      () {
                        final idx = col * 7 + row - lead;
                        if (idx < 0 || idx >= days) {
                          return SizedBox(width: cell, height: cell + gap);
                        }
                        final d = addDays(start, idx);
                        final k = dateKey(d);
                        final v = intensity(k);
                        final isToday = d == today;
                        return GestureDetector(
                          onTap: onTapDay == null ? null : () => onTapDay!(k),
                          child: Container(
                            width: cell,
                            height: cell,
                            margin: const EdgeInsets.only(bottom: gap),
                            decoration: BoxDecoration(
                              color: v == null
                                  ? C.card2
                                  : Color.lerp(
                                      color.withValues(alpha: .18),
                                      color,
                                      v.clamp(0, 1),
                                    ),
                              borderRadius: BorderRadius.circular(
                                max(2, cell * .22),
                              ),
                              border: isToday
                                  ? Border.all(color: C.text, width: 1.2)
                                  : null,
                            ),
                          ),
                        );
                      }(),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

// -------------------------------------------------------------- empty states
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    this.onAction,
    Color? color,
    this.secondary,
    this.onSecondary,
  }) : _color = color;
  final IconData icon;
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;
  final String? secondary;
  final VoidCallback? onSecondary;
  final Color? _color;
  Color get color => _color ?? C.sky;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      color: color.withValues(alpha: .07),
      borderColor: color.withValues(alpha: .30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: TextStyle(fontSize: 13, height: 1.45, color: C.muted),
          ),
          if (action != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(action!, onTap: onAction, color: color),
                ),
                if (secondary != null) ...[
                  const SizedBox(width: 10),
                  GhostButton(secondary!, onTap: onSecondary),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
