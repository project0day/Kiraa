import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import 'kira_icon.dart';
import 'ornaments.dart';

/// Page background of the theme: its gradient with the pattern melting away
/// under the app bar.
class PageBackdrop extends StatelessWidget {
  const PageBackdrop({super.key, this.pattern = true});

  final bool pattern;

  @override
  Widget build(BuildContext context) {
    final kira = context.kira;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            kira.bgTop,
            // Light themes stay light enough for muted text at the bottom.
            Color.lerp(kira.bgTop, kira.bgBottom, dark ? 1 : 0.65)!,
          ],
        ),
      ),
      child: pattern ? const PatternHeader() : const SizedBox.expand(),
    );
  }
}

/// Space under the last item of a scrolling page: the page runs behind the
/// transparent system navigation bar, so its height is added.
extension ListBottom on BuildContext {
  double get listBottom => AppInsets.xxxl + MediaQuery.paddingOf(this).bottom;
}

/// Standard KIRAA scaffold: one continuous themed background behind the
/// status bar, the transparent app bar and the body.
///
/// With [fullBleed] the screen brings its own full-screen backdrop in
/// [body], laid out from the very top of the screen (Home, Quote, Player).
class KiraScaffold extends StatelessWidget {
  const KiraScaffold({
    super.key,
    this.appBar,
    this.body,
    this.bottomBar,
    this.extendBody = false,
    this.fullBleed = false,
  });

  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Widget? bottomBar;
  final bool extendBody;

  /// The screen supplies its own full-bleed backdrop inside [body]:
  /// it is then laid out from y = 0, behind [appBar] (Quote / Player).
  final bool fullBleed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasBar = appBar != null;

    // Quote / Player: the body stack paints its own photo starting at the
    // very top of the screen — one continuous image under the app bar.
    if (fullBleed) {
      return Scaffold(
        backgroundColor: scheme.surface, // error/first-frame fallback
        appBar: appBar,
        extendBodyBehindAppBar: true,
        bottomNavigationBar: bottomBar,
        extendBody: extendBody,
        body: body ?? const SizedBox.shrink(),
      );
    }

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: appBar,
      extendBodyBehindAppBar: hasBar,
      bottomNavigationBar: bottomBar,
      extendBody: extendBody,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PageBackdrop(),
          SafeArea(bottom: false, child: body ?? const SizedBox.shrink()),
        ],
      ),
    );
  }
}

/// Themed transparent app bar with a visible back button where needed.
/// Used by ALL nested screens → Back is always discoverable (P9).
class KiraAppBar extends StatelessWidget implements PreferredSizeWidget {
  const KiraAppBar({super.key, this.title, this.showBack = true, this.actions});

  final String? title;
  final bool showBack;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      leadingWidth: 64,
      leading: showBack && context.canPop()
          ? Center(
              child: RoundIconButton(
                icon: KiraIcons.back,
                iconSize: 16,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onTap: () => context.pop(),
              ),
            )
          : null,
      title: title == null
          ? null
          : Text(title!, style: AppStyles.display(context, 20, w: FontWeight.w600)),
      actions: actions,
      iconTheme: IconThemeData(color: scheme.onSurface),
    );
  }
}

/// Geometric pattern melting away under the app bar of plain screens.
class PatternHeader extends StatelessWidget {
  const PatternHeader({super.key, this.height = 280});

  final double height;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: GirihPattern(
        color: context.kira.accentGold.withValues(
          alpha: Theme.of(context).brightness == Brightness.dark ? 0.16 : 0.22,
        ),
        tile: 58,
        fade: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Colors.transparent],
        ),
      ),
    ),
  );
}

/// Round glass button used in app bars and on photo backgrounds.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onTap,
    this.size = 42,
    this.iconSize = 21,
  });

  final String icon;
  final String tooltip;
  final VoidCallback? onTap;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final kira = context.kira;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: kira.onPhotoSurface,
          shape: CircleBorder(
            side: BorderSide(color: kira.accentGold.withValues(alpha: 0.35), width: 0.8),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox.square(
              dimension: size,
              child: Center(
                child: KiraIcon(icon, size: iconSize, color: kira.accentGold),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Icon on a softly tinted rounded tile — leading element of list rows.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.size = 40, this.color});

  final String icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? context.kira.accentGold;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.withValues(alpha: 0.22), c.withValues(alpha: 0.07)],
        ),
        border: Border.all(color: c.withValues(alpha: 0.22), width: 0.8),
      ),
      child: KiraIcon(icon, size: size * 0.54, color: c),
    );
  }
}

/// Themed frosted-glass card (works on photo and plain backgrounds alike).
///
/// v1.3.0 — STABLE matte glass: a real engine `BackdropFilter` inside
/// scrollable content breaks on Android — while the finger is down the
/// scroll view repaints inside its own boundary, the backdrop (painted
/// behind the scroll view) is no longer sampled and the blur silently
/// drops → the cards "melt" transparent and re-frost on release (user
/// bug report). Fix: no engine blur in scroll content — a layered
/// translucent tint (slightly denser at the top, airier at the bottom)
/// plus a hairline border. Medium translucency: the photo shimmers
/// through while text stays perfectly readable. The static nav pill
/// keeps its real backdrop blur.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    this.child,
    this.padding,
    this.borderRadius,
    this.onTap,
    this.color,
  });

  final Widget? child;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  /// Explicit tint color; its own alpha is respected as-is (flat tint).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;
    final radius = borderRadius ?? BorderRadius.circular(AppRadius.l);
    final base = color ?? scheme.surfaceContainerHighest;

    // Explicit color → flat tint at its own alpha. Default → frosted
    // gradient with a hint of accent in the lit corner.
    final dark = scheme.brightness == Brightness.dark;
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: color != null
          ? [base, base]
          : [
              Color.alphaBlend(
                kira.accentGold.withValues(alpha: dark ? 0.05 : 0.03),
                base,
              ).withValues(alpha: dark ? 0.84 : 0.94),
              base.withValues(alpha: dark ? 0.68 : 0.84),
            ],
    );

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: radius,
          border: Border.all(
            color: Color.lerp(kira.cardBorder, kira.accentGold, 0.22)!.withValues(alpha: 0.75),
            width: 0.8,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding ?? const EdgeInsets.all(AppInsets.xl), child: child),
        ),
      ),
    );
  }
}

/// Primary brushed-gold button: lit top edge, soft glow, press feedback.
class GoldButton extends StatefulWidget {
  const GoldButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.expanded = false,
    this.height = 54,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onTap;

  /// Asset from [KiraIcons].
  final String? icon;
  final bool expanded;
  final double height;
  final bool enabled;

  @override
  State<GoldButton> createState() => _GoldButtonState();
}

class _GoldButtonState extends State<GoldButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final kira = context.kira;
    final scheme = Theme.of(context).colorScheme;
    final disabled = !widget.enabled || widget.onTap == null;
    final fg = disabled ? scheme.onSurfaceVariant : scheme.onPrimary;
    final radius = BorderRadius.circular(18);

    return Semantics(
      button: true,
      enabled: !disabled,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 110),
        child: Container(
          height: widget.height,
          width: widget.expanded ? double.infinity : null,
          decoration: BoxDecoration(
            borderRadius: radius,
            color: disabled ? scheme.outlineVariant : null,
            gradient: disabled
                ? null
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      // Light theme: stay deep enough for the ivory label.
                      scheme.brightness == Brightness.dark
                          ? kira.goldSoft
                          : Color.lerp(kira.goldSoft, kira.accentGold, 0.75)!,
                      kira.accentGold,
                      Color.lerp(kira.accentGold, Colors.black, 0.12)!,
                    ],
                  ),
            border: Border.all(
              color: Colors.white.withValues(alpha: disabled ? 0 : 0.35),
              width: 0.8,
            ),
            boxShadow: disabled
                ? null
                : [
                    BoxShadow(
                      color: kira.accentGold.withValues(alpha: _pressed ? 0.15 : 0.28),
                      blurRadius: 18,
                      offset: const Offset(0, 7),
                    ),
                  ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onHighlightChanged: (v) => setState(() => _pressed = v),
              onTap: disabled
                  ? null
                  : () {
                      HapticFeedback.lightImpact();
                      widget.onTap!();
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icon != null) ...[
                      KiraIcon(widget.icon!, size: 21, color: fg),
                      const SizedBox(width: 10),
                    ],
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          style: AppStyles.body(context, 15.5, w: FontWeight.w700, color: fg),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small gold uppercase section label.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.onMore});
  final String text;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final gold = context.kira.accentGold;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppInsets.m),
      child: InkWell(
        onTap: onMore,
        borderRadius: BorderRadius.circular(AppRadius.s),
        child: LayoutBuilder(
          builder: (context, box) => Row(
            children: [
              CustomPaint(size: const Size.square(11), painter: _StarDot(gold)),
              const SizedBox(width: 9),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: box.maxWidth - 60),
                child: Text(
                  text.toUpperCase(),
                  style: AppStyles.gold(context, 12, w: FontWeight.w700).copyWith(
                    color: gold,
                    // Spacing would tear Arabic letters apart.
                    letterSpacing: Directionality.of(context) == TextDirection.rtl ? 0 : 1.6,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [gold.withValues(alpha: 0.45), gold.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
              if (onMore != null) KiraIcon(KiraIcons.next, size: 15, color: gold),
            ],
          ),
        ),
      ),
    );
  }
}

class _StarDot extends CustomPainter {
  const _StarDot(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    khatamPath(size.center(Offset.zero), size.shortestSide / 2),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_StarDot old) => old.color != color;
}

/// Themed error panel with a Retry action — never a fake fallback.
class ErrorPanel extends StatelessWidget {
  const ErrorPanel({
    super.key,
    required this.title,
    required this.body,
    required this.retryLabel,
    this.onRetry,
  });
  final String title;
  final String body;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppInsets.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KiraIcon(KiraIcons.cloudOff, size: 52, color: s.onSurfaceVariant),
            const SizedBox(height: AppInsets.xl),
            Text(title, style: AppStyles.display(context, 20), textAlign: TextAlign.center),
            const SizedBox(height: AppInsets.s),
            Text(body, style: AppStyles.muted(context, 14, h: 1.5), textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: AppInsets.xxl),
              GoldButton(label: retryLabel, onTap: onRetry, icon: KiraIcons.refresh),
            ],
          ],
        ),
      ),
    );
  }
}
