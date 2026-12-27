import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/constants/app_theme.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/compass_providers.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../shared/widgets/ornaments.dart';

/// Qibla compass: real magnetometer heading + great-circle bearing.
/// Engraved dial turning under a fixed pointer, Kaaba marker on the ring,
/// alignment feedback (color + haptic), distance, map link.
class QiblaCompassScreen extends ConsumerStatefulWidget {
  const QiblaCompassScreen({super.key});

  @override
  ConsumerState<QiblaCompassScreen> createState() => _QiblaCompassScreenState();
}

class _QiblaCompassScreenState extends ConsumerState<QiblaCompassScreen> {
  bool _wasAligned = false;

  /// Continuous heading (never jumps from 359° to 0°) for the animation.
  double _turn = 0;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;
    final state = ref.watch(compassProvider).value ?? const CompassState();
    final qibla = ref.watch(qiblaProvider);
    final heading = state.heading;
    final bearing = qibla?.bearing;

    if (heading != null) {
      _turn += ((heading - _turn) % 360 + 540) % 360 - 180;
    }
    final aligned =
        heading != null && bearing != null && _angularDiff(heading, bearing) < 5;
    if (aligned != _wasAligned) {
      _wasAligned = aligned;
      if (aligned) HapticFeedback.mediumImpact();
    }

    final mapButton = GoldButton(
      label: s.qiblaOpenMap,
      icon: KiraIcons.map,
      onTap: () => context.push('/qibla-map'),
    );

    if (!state.available) {
      return KiraScaffold(
        appBar: KiraAppBar(title: s.qiblaTitle, showBack: false),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppInsets.xxxl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const StarMedallion(size: 96, child: KiraIcon(KiraIcons.compass, size: 42)),
                const SizedBox(height: AppInsets.xl),
                Text(s.qiblaCompassUnavailable,
                    textAlign: TextAlign.center, style: AppStyles.display(context, 20)),
                const SizedBox(height: AppInsets.s),
                Text(
                  s.qiblaCompassUnavailableBody,
                  textAlign: TextAlign.center,
                  style: AppStyles.muted(context, 14, h: 1.6),
                ),
                const SizedBox(height: AppInsets.xxl),
                mapButton,
              ],
            ),
          ),
        ),
      );
    }

    return KiraScaffold(
      appBar: KiraAppBar(title: s.qiblaTitle, showBack: false),
      body: LayoutBuilder(builder: (context, box) {
        final dial = math.min(box.maxWidth - 48, 340.0);
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(AppInsets.xxl, AppInsets.s, AppInsets.xxl,
              MediaQuery.paddingOf(context).bottom + AppInsets.xxl),
          child: Column(
            children: [
              SizedBox(
                height: 64,
                child: Center(
                  child: Text(
                    aligned ? s.qiblaAlignedMsg : s.qiblaInstructions,
                    textAlign: TextAlign.center,
                    style: aligned
                        ? AppStyles.body(context, 17, w: FontWeight.w700, color: kira.success)
                        : AppStyles.muted(context, 13.5, h: 1.45),
                  ),
                ),
              ),
              const SizedBox(height: AppInsets.l),
              CustomPaint(
                size: const Size(26, 16),
                painter: _PointerPainter(aligned ? kira.success : kira.accentGold),
              ),
              const SizedBox(height: 4),
              SizedBox.square(
                dimension: dial,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedRotation(
                      turns: -_turn / 360,
                      duration: const Duration(milliseconds: 180),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: Size.square(dial),
                            painter: _DialPainter(
                              surface: scheme.surfaceContainerHighest,
                              deep: scheme.surface,
                              text: scheme.onSurface,
                              gold: kira.accentGold,
                              qibla: bearing,
                              ray: aligned ? kira.success : kira.accentGold,
                            ),
                          ),
                          if (bearing != null)
                            Transform.rotate(
                              angle: bearing * math.pi / 180,
                              child: Align(
                                alignment: const Alignment(0, -0.60),
                                child: SvgPicture.asset(KiraIcons.kaaba, width: 44, height: 44),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      width: dial * 0.35,
                      height: dial * 0.35,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.surface,
                        border: Border.all(
                          color: aligned ? kira.success : kira.accentGold.withValues(alpha: 0.6),
                          width: 1.4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (aligned ? kira.success : Colors.black)
                                .withValues(alpha: aligned ? 0.45 : 0.25),
                            blurRadius: 22,
                          ),
                        ],
                      ),
                      child: Text(
                        bearing != null ? '${bearing.round() % 360}°' : '—',
                        style: AppStyles.body(context, 28, w: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppInsets.xxl),
              if (qibla != null)
                SurfaceCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      const IconTile(KiraIcons.mosque),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.qiblaDistanceKm(qibla.distanceKm.toStringAsFixed(0)),
                              style: AppStyles.body(context, 15, w: FontWeight.w600),
                            ),
                            // Android reports -1 / 0 when it does not know.
                            if ((state.accuracy ?? 0) > 0)
                              Text(
                                s.qiblaAccuracy(state.accuracy!.toStringAsFixed(0)),
                                style: AppStyles.muted(context, 12.5),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: AppInsets.xl),
              mapButton,
            ],
          ),
        );
      }),
    );
  }

  double _angularDiff(double a, double b) {
    final d = (a - b).abs() % 360;
    return d > 180 ? 360 - d : d;
  }
}

class _PointerPainter extends CustomPainter {
  const _PointerPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(size.width / 2, 5, size.width, 0)
          ..lineTo(size.width / 2, size.height)
          ..close(),
        Paint()..color = color,
      );

  @override
  bool shouldRepaint(_PointerPainter old) => old.color != color;
}

/// The turning part of the compass; north is up at rest.
class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.surface,
    required this.deep,
    required this.text,
    required this.gold,
    required this.qibla,
    required this.ray,
  });

  final Color surface;
  final Color deep;
  final Color text;
  final Color gold;
  final double? qibla;
  final Color ray;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    Offset polar(double deg, double radius) {
      final a = (deg - 90) * math.pi / 180;
      return c + Offset(math.cos(a), math.sin(a)) * radius;
    }

    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..color = color;

    canvas
      ..drawCircle(
        c,
        r - 1,
        Paint()
          ..shader = RadialGradient(colors: [surface, Color.lerp(surface, deep, 0.75)!])
              .createShader(Rect.fromCircle(center: c, radius: r)),
      )
      ..drawCircle(c, r - 1.5, stroke(gold.withValues(alpha: 0.75), 1.6))
      ..drawCircle(c, r - 42, stroke(gold.withValues(alpha: 0.28), 0.8));

    // Engraved rosette: three turned eight-pointed stars.
    for (var i = 0; i < 3; i++) {
      canvas.drawPath(
        khatamPath(c, r - 44, inner: 0.7654, rotation: i * math.pi / 12),
        stroke(gold.withValues(alpha: 0.16), 0.9),
      );
    }

    for (var deg = 0; deg < 360; deg += 5) {
      final major = deg % 30 == 0;
      canvas.drawLine(
        polar(deg.toDouble(), r - 7),
        polar(deg.toDouble(), r - (major ? 17 : 12)),
        stroke(major ? gold : text.withValues(alpha: 0.35), major ? 1.8 : 1),
      );
    }

    for (final (deg, label) in const [(0.0, 'N'), (90.0, 'E'), (180.0, 'S'), (270.0, 'W')]) {
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontFamily: AppTheme.bodyFont,
            fontSize: deg == 0 ? 17 : 14,
            fontWeight: FontWeight.w700,
            color: deg == 0 ? gold : text.withValues(alpha: 0.75),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas
        ..save()
        ..translate(polar(deg, r - 29).dx, polar(deg, r - 29).dy)
        ..rotate(deg * math.pi / 180);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    if (qibla != null) {
      canvas.drawLine(polar(qibla!, r * 0.34), polar(qibla!, r * 0.46), stroke(ray, 3));
      canvas.drawLine(polar(qibla!, r * 0.75), polar(qibla!, r - 5), stroke(ray, 3));
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.surface != surface ||
      old.deep != deep ||
      old.text != text ||
      old.gold != gold ||
      old.qibla != qibla ||
      old.ray != ray;
}
