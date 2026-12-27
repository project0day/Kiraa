import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../core/providers/azkar_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../shared/widgets/ayah.dart';
import '../../shared/widgets/ornaments.dart';
import 'package:flutter/services.dart';

/// Digital prayer beads: a tap anywhere on the circle counts one.
class TasbihScreen extends ConsumerStatefulWidget {
  const TasbihScreen({super.key});

  @override
  ConsumerState<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends ConsumerState<TasbihScreen> {
  static const _key = 'kira.tasbih.v1';
  static const _phrases = [
    'subhan', 'hamd', 'akbar', 'istighfar', 'salawat', 'tahlil', 'hawqala', 'hamdihi', //
  ];

  var _phrase = _phrases.first;
  var _target = 33; // 0 counts without an end
  var _count = 0;
  var _round = 1;
  var _total = 0;
  var _day = '';

  static String _date() => DateTime.now().toIso8601String().substring(0, 10);

  @override
  void initState() {
    super.initState();
    try {
      final j = jsonDecode(ref.read(sharedPrefsProvider).getString(_key) ?? '{}') as Map;
      if (_phrases.contains(j['phrase'])) _phrase = j['phrase'] as String;
      _target = j['target'] as int? ?? _target;
      _count = j['count'] as int? ?? 0;
      _round = j['round'] as int? ?? 1;
      _day = j['day'] as String? ?? '';
      _total = _day == _date() ? j['total'] as int? ?? 0 : 0;
    } catch (_) {}
  }

  void _change(VoidCallback change) {
    setState(change);
    ref.read(sharedPrefsProvider).setString(
        _key,
        jsonEncode({
          'phrase': _phrase,
          'target': _target,
          'count': _count,
          'round': _round,
          'day': _day,
          'total': _total,
        }));
  }

  void _tap() => _change(() {
        if (_day != _date()) {
          _day = _date();
          _total = 0;
        }
        if (_target > 0 && _count >= _target) {
          _count = 0;
          _round++;
        }
        _count++;
        _total++;
        // The last bead of a round is felt more strongly.
        _target > 0 && _count == _target
            ? HapticFeedback.vibrate()
            : HapticFeedback.selectionClick();
      });

  void _restart() {
    _count = 0;
    _round = 1;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final lang = s.localeName;
    final texts = ref.watch(azkarProvider).valueOrNull?.texts;
    final dua = texts?[_phrase];
    return KiraScaffold(
      appBar: KiraAppBar(title: s.tasbihTitle, actions: [
        IconButton(
          tooltip: s.tasbihReset,
          onPressed: () => _change(_restart),
          icon: KiraIcon(KiraIcons.reset, size: 23, color: context.kira.accentGold),
        ),
      ]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(0, AppInsets.m, 0, AppInsets.xxxl),
        children: [
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppInsets.xxl),
              children: [
                for (final p in _phrases)
                  if (texts?[p] case final t?)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        showCheckmark: false,
                        selected: p == _phrase,
                        label: Text(_short(lang == 'ar' ? t.arabic : t.sound(lang))),
                        onSelected: (_) => _change(() {
                          _phrase = p;
                          _restart();
                        }),
                      ),
                    ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppInsets.xxl),
            child: Column(children: [
              const SizedBox(height: AppInsets.xl),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 120),
                child: dua == null
                    ? null
                    : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        GoldCalligraphy(dua.arabic, size: dua.arabic.length > 45 ? 23 : 32),
                        const SizedBox(height: 6),
                        Text(dua.sound(lang),
                            textAlign: TextAlign.center, style: AppStyles.gold(context, 14)),
                        const SizedBox(height: 4),
                        Text(dua.meaning(lang),
                            textAlign: TextAlign.center,
                            style: AppStyles.muted(context, 13, h: 1.4)),
                      ]),
              ),
              const SizedBox(height: AppInsets.xl),
              Semantics(
                button: true,
                label: s.tasbihTap,
                value: '$_count',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  // On touch, so that quick taps are never lost.
                  onTapDown: (_) => _tap(),
                  child: SizedBox.square(
                    dimension: math.min(300, MediaQuery.sizeOf(context).width - 72),
                    child: CustomPaint(
                      painter: _Beads(
                        _count,
                        _target,
                        context.kira.accentGold,
                        Theme.of(context).colorScheme.onSurface,
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('$_count',
                            style: AppStyles.display(context, 76)
                                .copyWith(height: 1.1, fontFeatures: const [FontFeature.tabularFigures()])),
                        Text(_target == 0 ? '∞' : '/ $_target', style: AppStyles.muted(context, 16)),
                        const SizedBox(height: 4),
                        Text(s.tasbihRound(_round), style: AppStyles.gold(context, 13)),
                      ]),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppInsets.l),
              Text(s.tasbihToday(_total), style: AppStyles.body(context, 15, w: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(s.tasbihTap, style: AppStyles.muted(context, 12)),
              const SizedBox(height: AppInsets.xl),
              ChoiceBar<int>(
                values: const {33: '33', 99: '99', 100: '100', 0: '∞'},
                selected: _target,
                onChanged: (v) => _change(() {
                  _target = v;
                  _restart();
                }),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  static String _short(String text) {
    final words = text.split(RegExp(r'[\s,]+'));
    return words.length <= 3 ? text : '${words.take(3).join(' ')}…';
  }
}

/// A string of beads in a circle; those already told are gold.
class _Beads extends CustomPainter {
  const _Beads(this.count, this.target, this.gold, this.ink);
  final int count;
  final int target;
  final Color gold;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    const beads = 33;
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 12;
    canvas.drawCircle(
        center,
        r - 18,
        Paint()
          ..shader = RadialGradient(colors: [
            gold.withValues(alpha: .20),
            gold.withValues(alpha: .05),
          ]).createShader(Rect.fromCircle(center: center, radius: r)));
    canvas.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = gold.withValues(alpha: .4));
    final told = target == 0
        ? (count == 0 ? 0 : (count - 1) % beads + 1)
        : (count * beads / target).ceil();
    for (var i = 0; i < beads; i++) {
      final a = -math.pi / 2 + 2 * math.pi * i / beads;
      final at = center + Offset(math.cos(a), math.sin(a)) * r;
      final on = i < told;
      final last = i == told - 1;
      final radius = last ? 11.0 : 8.5;
      canvas.drawCircle(
          at,
          radius,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(-.4, -.45),
              colors: on
                  ? [Color.lerp(gold, Colors.white, .55)!, gold, Color.lerp(gold, Colors.black, .35)!]
                  : [ink.withValues(alpha: .30), ink.withValues(alpha: .13)],
            ).createShader(Rect.fromCircle(center: at, radius: radius)));
    }
  }

  @override
  bool shouldRepaint(_Beads old) =>
      old.count != count || old.target != target || old.gold != gold || old.ink != ink;
}
