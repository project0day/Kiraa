import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_theme.dart';

/// Vertices of an eight-pointed star (khatam): two overlapping squares.
Path khatamPath(Offset c, double r, {double inner = 0.7654, double rotation = 0}) {
  final path = Path();
  for (var i = 0; i < 16; i++) {
    final radius = i.isEven ? r : r * inner;
    final a = rotation + i * math.pi / 8;
    final p = c + Offset(math.cos(a) * radius, math.sin(a) * radius);
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

/// Tiled star-and-cross geometric pattern (Moorish zellige layout), drawn
/// as vectors so it stays crisp at any size and follows the theme color.
class GirihPattern extends StatelessWidget {
  const GirihPattern({
    super.key,
    required this.color,
    this.tile = 64,
    this.strokeWidth = 0.9,
    this.fade,
  });

  final Color color;
  final double tile;
  final double strokeWidth;

  /// Optional mask (alpha of the gradient) to melt the pattern away.
  final Gradient? fade;

  @override
  Widget build(BuildContext context) {
    Widget child = RepaintBoundary(
      child: CustomPaint(size: Size.infinite, painter: _GirihPainter(color, tile, strokeWidth)),
    );
    if (fade != null) {
      child = ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => fade!.createShader(r),
        child: child,
      );
    }
    return IgnorePointer(child: ExcludeSemantics(child: child));
  }
}

class _GirihPainter extends CustomPainter {
  const _GirihPainter(this.color, this.tile, this.strokeWidth);
  final Color color;
  final double tile;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final r = tile / 2;
    final path = Path()
      ..addPath(khatamPath(Offset.zero, r), Offset.zero)
      ..addPath(khatamPath(Offset.zero, r * 0.52, rotation: math.pi / 8), Offset.zero);
    // Spokes joining the inner star to the outer one.
    for (var i = 0; i < 8; i++) {
      final a = math.pi / 8 + i * math.pi / 4;
      final d = Offset(math.cos(a), math.sin(a));
      path
        ..moveTo(d.dx * r * 0.52, d.dy * r * 0.52)
        ..lineTo(d.dx * r * 0.7654, d.dy * r * 0.7654);
    }
    // Small diamond in the heart of each cross (cell corner).
    final k = r * 0.2;
    path
      ..moveTo(r, r - k)
      ..lineTo(r + k, r)
      ..lineTo(r, r + k)
      ..lineTo(r - k, r)
      ..close();

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    for (var y = 0.0; y < size.height + tile; y += tile) {
      for (var x = 0.0; x < size.width + tile; x += tile) {
        canvas.save();
        canvas.translate(x, y);
        canvas.drawPath(path, paint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_GirihPainter old) =>
      old.color != color || old.tile != tile || old.strokeWidth != strokeWidth;
}

/// Eight-pointed star badge around an icon or a number.
class StarMedallion extends StatelessWidget {
  const StarMedallion({super.key, required this.child, this.size = 44, this.filled = false});

  final Widget child;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final kira = context.kira;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MedallionPainter(
          line: kira.accentGold.withValues(alpha: filled ? 0 : 0.55),
          fill: filled
              ? [kira.goldSoft, kira.accentGold]
              : [kira.accentGold.withValues(alpha: 0.18), kira.accentGold.withValues(alpha: 0.05)],
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _MedallionPainter extends CustomPainter {
  const _MedallionPainter({required this.line, required this.fill});
  final Color line;
  final List<Color> fill;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final path = khatamPath(c, size.shortestSide / 2 - 1, inner: 0.86);
    canvas
      ..drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: fill,
          ).createShader(Offset.zero & size),
      )
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 1
          ..color = line,
      );
  }

  @override
  bool shouldRepaint(_MedallionPainter old) => old.line != line || old.fill != fill;
}

/// Thin gold rule with a star in the middle.
class OrnamentDivider extends StatelessWidget {
  const OrnamentDivider({super.key, this.width = 180, this.color});

  final double width;
  final Color? color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(width, 14),
      painter: _DividerPainter(color ?? context.kira.accentGold),
    ),
  );
}

class _DividerPainter extends CustomPainter {
  const _DividerPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    void rule(double from, double to) {
      final rect = Rect.fromLTRB(math.min(from, to), c.dy - 0.5, math.max(from, to), c.dy + 0.5);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: from < to ? Alignment.centerLeft : Alignment.centerRight,
            end: from < to ? Alignment.centerRight : Alignment.centerLeft,
            colors: [color.withValues(alpha: 0), color],
          ).createShader(rect),
      );
    }

    rule(0, c.dx - 18);
    rule(size.width, c.dx + 18);
    final fill = Paint()..color = color;
    canvas
      ..drawPath(khatamPath(c, 6), fill)
      ..drawPath(khatamPath(c - const Offset(13, 0), 2.6), fill)
      ..drawPath(khatamPath(c + const Offset(13, 0), 2.6), fill);
  }

  @override
  bool shouldRepaint(_DividerPainter old) => old.color != color;
}

/// Basmala in Thuluth script (vector, CC0 — Wikimedia Commons).
class Basmala extends StatelessWidget {
  const Basmala({super.key, this.width = 240, this.color});

  final double width;
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/calligraphy/basmala_thuluth.svg',
    width: width,
    semanticsLabel: 'بسم الله الرحمن الرحيم',
    colorFilter: ColorFilter.mode(color ?? context.kira.accentGold, BlendMode.srcIn),
  );
}

/// Calligraphic Arabic text (Aref Ruqaa) with a brushed-gold gradient.
class GoldCalligraphy extends StatelessWidget {
  const GoldCalligraphy(this.text, {super.key, this.size = 30, this.colors});

  final String text;
  final double size;
  final List<Color>? colors;

  @override
  Widget build(BuildContext context) {
    final kira = context.kira;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (r) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors ?? [kira.goldSoft, kira.accentGold],
      ).createShader(r),
      child: Text(
        text,
        textDirection: TextDirection.rtl,
        maxLines: 1,
        style: TextStyle(
          fontFamily: AppTheme.calligraphyFont,
          fontSize: size,
          fontWeight: FontWeight.w700,
          height: 1.5,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Double gold frame with star corners, for verses and surah headers.
class OrnateFrame extends StatelessWidget {
  const OrnateFrame({super.key, required this.child, this.padding = const EdgeInsets.all(28)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _FramePainter(context.kira.accentGold),
    child: Padding(padding: padding, child: child),
  );
}

class _FramePainter extends CustomPainter {
  const _FramePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 9.0;
    const notch = 16.0;
    // Inner rule with concave corners hosting a star.
    final r = (Offset.zero & size).deflate(inset);
    const radius = Radius.circular(notch);
    final path = Path()
      ..moveTo(r.left + notch, r.top)
      ..lineTo(r.right - notch, r.top)
      ..arcToPoint(Offset(r.right, r.top + notch), radius: radius, clockwise: false)
      ..lineTo(r.right, r.bottom - notch)
      ..arcToPoint(Offset(r.right - notch, r.bottom), radius: radius, clockwise: false)
      ..lineTo(r.left + notch, r.bottom)
      ..arcToPoint(Offset(r.left, r.bottom - notch), radius: radius, clockwise: false)
      ..lineTo(r.left, r.top + notch)
      ..arcToPoint(Offset(r.left + notch, r.top), radius: radius, clockwise: false);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color.withValues(alpha: 0.6),
    );
    final star = Paint()..color = color.withValues(alpha: 0.9);
    for (final p in [r.topLeft, r.topRight, r.bottomLeft, r.bottomRight]) {
      final inward = Offset(p.dx < size.width / 2 ? 3 : -3, p.dy < size.height / 2 ? 3 : -3);
      canvas.drawPath(khatamPath(p + inward, 5), star);
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.color != color;
}
