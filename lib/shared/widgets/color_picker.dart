import 'package:flutter/material.dart';

import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';

/// Compact in-app color picker: a saturation/value pad over a hue slider.
/// No external dependency — pure HSV math, deterministic and testable.
/// Returns the picked color via [Navigator.pop].
class KiraColorPicker extends StatefulWidget {
  const KiraColorPicker({super.key, required this.initial});

  final Color initial;

  @override
  State<KiraColorPicker> createState() => _KiraColorPickerState();
}

class _KiraColorPickerState extends State<KiraColorPicker> {
  late HSVColor _hsv;

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(widget.initial);
  }

  void _updateFromPad(Offset local, Size size) {
    final s = (local.dx / size.width).clamp(0.0, 1.0);
    final v = 1 - (local.dy / size.height).clamp(0.0, 1.0);
    setState(() => _hsv = _hsv.withSaturation(s).withValue(v));
  }

  void _updateFromSlider(Offset local, Size size) {
    final h = (local.dx / size.width).clamp(0.0, 1.0) * 360;
    setState(() => _hsv = _hsv.withHue(h));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final current = _hsv.toColor();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.pickColorTitle, style: AppStyles.display(context, 18, w: FontWeight.w600)),
          const SizedBox(height: 16),

          // ── Saturation / value pad ──────────────────────────────────
          LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, 190);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanDown: (d) => _updateFromPad(d.localPosition, size),
                onPanUpdate: (d) => _updateFromPad(d.localPosition, size),
                child: Container(
                  width: size.width,
                  height: size.height,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.white, Colors.black],
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        colors: [
                          _hsv.withSaturation(0).withValue(1).toColor(),
                          _hsv.withSaturation(1).withValue(1).toColor(),
                        ],
                      ),
                    ),
                    child: _PadCursor(hsv: _hsv),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),

          // ── Hue slider ──────────────────────────────────────────────
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanDown: (d) => _updateFromSlider(d.localPosition, Size(width, 28)),
                onPanUpdate: (d) => _updateFromSlider(d.localPosition, Size(width, 28)),
                child: Container(
                  height: 28,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(
                      colors: [
                        for (var h = 0.0; h <= 360; h += 45)
                          HSVColor.fromAHSV(1, h, 1, 1).toColor(),
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: (_hsv.hue / 360).clamp(0.0, 1.0) * width - 10,
                        top: 1,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: HSVColor.fromAHSV(1, _hsv.hue, 1, 1).toColor(),
                            border: Border.all(color: Colors.white, width: 2.5),
                            boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 4)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 18),

          // ── Current color + hex ─────────────────────────────────────
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: current,
                  border: Border.all(color: scheme.outline, width: 1.2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '#${current.toARGB32().toRadixString(16).toUpperCase().padLeft(8, '0')}',
                  style: AppStyles.body(context, 14, w: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: scheme.onSurfaceVariant,
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                  ),
                  child: Text(s.cancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(current),
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                  ),
                  child: Text(s.confirm),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Cursor showing the current S/V position on the pad.
class _PadCursor extends StatelessWidget {
  const _PadCursor({required this.hsv});
  final HSVColor hsv;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final dx = hsv.saturation * constraints.maxWidth;
        final dy = (1 - hsv.value) * constraints.maxHeight;
        return Stack(
          children: [
            Positioned(
              left: dx - 9,
              top: dy - 9,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hsv.toColor(),
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: const [
                    BoxShadow(color: Color(0x55000000), blurRadius: 3, offset: Offset(0, 1)),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Opens [KiraColorPicker] in a themed dialog and returns the picked
/// color, or null when cancelled.
Future<Color?> showKiraColorPicker(BuildContext context, {required Color initial}) {
  return showDialog<Color>(
    context: context,
    builder: (dialogContext) => Dialog(child: KiraColorPicker(initial: initial)),
  );
}
