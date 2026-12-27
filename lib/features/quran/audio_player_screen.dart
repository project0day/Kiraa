import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/constants/assets.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/audio_providers.dart';
import '../../core/providers/quran_providers.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../shared/widgets/ornaments.dart';
import '../../core/services/audio_service.dart' show PlayMode;
import '../../core/services/quran_downloads.dart';

/// Quran audio player: real streaming playback (quranicaudio.com),
/// full state machine (loading/buffering/playing/paused/completed/error),
/// seek bar, prev/next, reciter choice, speed, retry with precise errors.
class AudioPlayerScreen extends ConsumerStatefulWidget {
  const AudioPlayerScreen({super.key, required this.surah});

  final int surah;

  @override
  ConsumerState<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends ConsumerState<AudioPlayerScreen> {
  @override
  void initState() {
    super.initState();
    // Start loading the requested surah (unless it's already this one).
    final audio = ref.read(audioProvider);
    if (audio.surah != widget.surah || audio.status == AudioStatus.idle) {
      Future.microtask(() => ref.read(audioProvider.notifier).playSurah(surah: widget.surah));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;
    final audio = ref.watch(audioProvider);
    final surahs = ref.watch(surahsProvider);
    final lang = ref.watch(quranLocaleProvider);

    // Follows the recitation when it goes on to another surah.
    final shown = audio.status == AudioStatus.idle ? widget.surah : audio.surah;
    final su = surahs.valueOrNull == null || shown > 114 ? null : surahs.valueOrNull![shown - 1];

    return KiraScaffold(
      appBar: KiraAppBar(
        title: s.playerTitle,
        actions: [
          PopupMenuButton<Reciter>(
            tooltip: s.reciterLabel,
            icon: const KiraIcon(KiraIcons.reciter, size: 22),
            onSelected: (r) => ref.read(audioProvider.notifier).changeReciter(r),
            itemBuilder: (context) => [
              for (final r in Reciter.values)
                PopupMenuItem(
                  value: r,
                  child: Row(
                    children: [
                      if (audio.reciter == r)
                        KiraIcon(KiraIcons.check, size: 16, color: kira.accentGold)
                      else
                        const SizedBox(width: 16),
                      const SizedBox(width: 8),
                      Text(r.displayName),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      // The screen paints its own full-screen photo from y = 0 — one
      // continuous image behind the transparent app bar (no color shift).
      fullBleed: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Premium fixed backdrop for the player (both themes get scrims).
          Positioned.fill(
            child: Image.asset(
              AppAssets.playerBg,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  DecoratedBox(decoration: BoxDecoration(color: scheme.surface)),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.2, 0.75],
                  colors: [
                    kira.bottomScrim.withValues(alpha: 0.86),
                    kira.bottomScrim.withValues(alpha: 0.97),
                  ],
                ),
              ),
            ),
          ),
          // Centered when it fits, scrollable on small phones.
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppInsets.xxl),
                child: Column(
                  children: [
                    if (su != null) ...[
                      const _Rosette(),
                      const SizedBox(height: AppInsets.xl),
                      GoldCalligraphy(su.nameAr, size: 46),
                      const SizedBox(height: AppInsets.s),
                      Text(
                        '${su.nameTranslit} · ${su.meaning(lang)}',
                        textAlign: TextAlign.center,
                        style: AppStyles.gold(context, 13, w: FontWeight.w600),
                      ),
                      const SizedBox(height: AppInsets.xs),
                      Text(
                        audio.reciter.displayName,
                        style: AppStyles.muted(context, 12, w: FontWeight.w500),
                      ),
                    ],
                    const SizedBox(height: AppInsets.xxl),
                    _StatusBadge(state: audio),
                    const SizedBox(height: AppInsets.xl),
                    _ProgressSection(),
                    const SizedBox(height: AppInsets.xl),
                    _Controls(state: audio),
                    const SizedBox(height: AppInsets.xl),
                    _Extras(state: audio),
                    const SizedBox(height: AppInsets.xxl),
                    Text(
                      s.playerNote,
                      textAlign: TextAlign.center,
                      style: AppStyles.muted(context, 11, h: 1.5),
                    ),
                    const SizedBox(height: AppInsets.l),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Turning star rosette behind a mosque glyph: moves while audio plays.
class _Rosette extends ConsumerStatefulWidget {
  const _Rosette();

  @override
  ConsumerState<_Rosette> createState() => _RosetteState();
}

class _RosetteState extends ConsumerState<_Rosette> with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(vsync: this, duration: const Duration(seconds: 40));

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playing = ref.watch(audioProvider.select((a) => a.status == AudioStatus.playing));
    if (playing && !_turn.isAnimating) _turn.repeat();
    if (!playing && _turn.isAnimating) _turn.stop();
    final gold = context.kira.accentGold;
    final size = (MediaQuery.sizeOf(context).height * 0.2).clamp(110.0, 180.0);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          RotationTransition(
            turns: _turn,
            child: Stack(
              alignment: Alignment.center,
              children: [
                StarMedallion(size: size, child: const SizedBox.shrink()),
                Transform.rotate(
                  angle: 0.3927,
                  child: StarMedallion(size: size * 0.79, child: const SizedBox.shrink()),
                ),
              ],
            ),
          ),
          KiraIcon(KiraIcons.quran, size: size * 0.38, color: gold),
        ],
      ),
    );
  }
}

class _StatusBadge extends ConsumerWidget {
  const _StatusBadge({required this.state});
  final AudioState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final kira = context.kira;
    final scheme = Theme.of(context).colorScheme;

    final (label, color) = switch (state.status) {
      AudioStatus.idle => (s.loadingLabel, scheme.onSurfaceVariant),
      AudioStatus.loading => (s.loadingLabel, scheme.onSurfaceVariant),
      AudioStatus.buffering => (s.bufferingLabel, kira.accentGold),
      AudioStatus.playing => (s.playingLabel, kira.success),
      AudioStatus.paused => (s.pausedLabel, scheme.onSurfaceVariant),
      AudioStatus.completed => (s.completedLabel, kira.success),
      AudioStatus.error => (s.errorLabel, scheme.error),
    };

    if (state.status == AudioStatus.error) {
      return _ErrorCard(state: state);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: kira.selectedContainer,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.status == AudioStatus.loading || state.status == AudioStatus.buffering)
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: kira.accentGold),
            )
          else
            KiraIcon(KiraIcons.waveform, size: 14, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: AppStyles.body(context, 13, w: FontWeight.w600, color: kira.onSelectedContainer),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends ConsumerWidget {
  const _ErrorCard({required this.state});
  final AudioState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;

    final body = switch (state.error) {
      AudioErrorKind.network => s.errorNetwork,
      AudioErrorKind.server => s.errorServer,
      AudioErrorKind.format => s.errorFormat,
      AudioErrorKind.notFound => s.errorNotFound,
      _ => s.errorServer,
    };

    return SurfaceCard(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.96),
      child: Column(
        children: [
          KiraIcon(KiraIcons.wifiOff, size: 30, color: scheme.error),
          const SizedBox(height: AppInsets.m),
          Text(body, textAlign: TextAlign.center, style: AppStyles.body(context, 13, h: 1.5)),
          const SizedBox(height: AppInsets.l),
          GoldButton(
            label: s.retry,
            icon: KiraIcons.refresh,
            onTap: () => ref.read(audioProvider.notifier).retry(),
          ),
        ],
      ),
    );
  }
}

class _ProgressSection extends ConsumerStatefulWidget {
  const _ProgressSection();

  @override
  ConsumerState<_ProgressSection> createState() => _ProgressSectionState();
}

class _ProgressSectionState extends ConsumerState<_ProgressSection> {
  double? _dragValue;

  String _two(int v) => v.toString().padLeft(2, '0');

  String _fmt(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final sec = d.inSeconds % 60;
    return h > 0 ? '${_two(h)}:${_two(m)}:${_two(sec)}' : '${_two(m)}:${_two(sec)}';
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final audio = ref.watch(audioProvider);
    final duration = audio.duration ?? Duration.zero;
    final position = audio.position;
    final max = duration.inMilliseconds.toDouble();
    final value =
        _dragValue ?? (max > 0 ? position.inMilliseconds.clamp(0, max.toInt()).toDouble() : 0.0);

    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
          ),
          child: Slider(
            value: value.clamp(0, max > 0 ? max : 1).toDouble(),
            max: max > 0 ? max : 1,
            onChanged: audio.status == AudioStatus.error || max == 0
                ? null
                : (v) => setState(() => _dragValue = v),
            onChangeEnd: (v) {
              ref.read(audioProvider.notifier).seek(Duration(milliseconds: v.toInt()));
              setState(() => _dragValue = null);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppInsets.s),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_fmt(position), style: AppStyles.muted(context, 11, w: FontWeight.w600)),
              Text(
                duration > Duration.zero ? _fmt(duration) : s.loadingLabel,
                style: AppStyles.muted(context, 11, w: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// What comes next, the sleep timer, the download and learning by heart.
class _Extras extends ConsumerWidget {
  const _Extras({required this.state});
  final AudioState state;

  Future<void> _pickSleep(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(s.sleepTimer, style: AppStyles.display(context, 20)),
            const SizedBox(height: AppInsets.s),
            for (final m in [null, 10, 15, 30, 45, 60, 90])
              ListTile(
                title: Text(m == null ? s.sleepOff : s.minutesN(m), textAlign: TextAlign.center),
                onTap: () {
                  ref
                      .read(audioProvider.notifier)
                      .setSleep(m == null ? null : Duration(minutes: m));
                  Navigator.pop(sheet);
                },
              ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final kira = context.kira;
    final downloads = ref.watch(downloadsProvider(state.reciter));
    final here = downloads.sizes.containsKey(state.surah);
    final coming = downloads.waiting.contains(state.surah);
    final left = state.sleepAt?.difference(DateTime.now()).inMinutes;
    final mode = switch (state.mode) {
      PlayMode.stop => s.playStop,
      PlayMode.next => s.playNext,
      PlayMode.repeat => s.playRepeat,
    };
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final (icon, label, on, tap) in <(String, String, bool, VoidCallback)>[
        (
          KiraIcons.repeat,
          mode,
          state.mode != PlayMode.stop,
          () => ref
              .read(audioProvider.notifier)
              .setMode(PlayMode.values[(state.mode.index + 1) % PlayMode.values.length]),
        ),
        (
          KiraIcons.timer,
          left == null ? s.sleepTimer : s.minutesN(left + 1),
          left != null,
          () => _pickSleep(context, ref),
        ),
        (
          here ? KiraIcons.checkCircle : KiraIcons.download,
          here
              ? s.downloaded
              : coming
                  ? '${downloads.waiting.first == state.surah ? (downloads.progress * 100).round() : 0}%'
                  : s.downloadOne,
          here || coming,
          () => here || coming
              ? context.push('/downloads')
              : ref.read(downloadsProvider(state.reciter).notifier).add([state.surah]),
        ),
        (
          KiraIcons.memorize,
          s.memorizeTitle,
          false,
          () {
            ref.read(audioProvider.notifier).pause();
            context.push('/memorize/${state.surah}');
          },
        ),
      ])
        Expanded(
          child: InkWell(
            onTap: tap,
            borderRadius: BorderRadius.circular(AppRadius.m),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Column(children: [
                KiraIcon(icon,
                    size: 25,
                    color: on ? kira.accentGold : Theme.of(context).colorScheme.onSurface),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label,
                      maxLines: 1,
                      style: AppStyles.body(context, 12,
                          w: FontWeight.w600, color: on ? kira.accentGold : null)),
                ),
              ]),
            ),
          ),
        ),
    ]);
  }
}

class _Controls extends ConsumerWidget {
  const _Controls({required this.state});
  final AudioState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;
    final controller = ref.read(audioProvider.notifier);
    final playing =
        state.status == AudioStatus.playing ||
        state.status == AudioStatus.buffering ||
        state.status == AudioStatus.loading;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: s.prevSurah,
          onPressed: state.surah > 1 ? controller.previousSurah : null,
          icon: KiraIcon(KiraIcons.skipBack, size: 26, color: scheme.onSurface),
        ),
        const SizedBox(width: AppInsets.xl),
        GestureDetector(
          onTap: playing ? controller.pause : controller.resume,
          child: Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [kira.accentGold, kira.goldSoft],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: kira.accentGold.withValues(alpha: 0.35),
                  blurRadius: 22,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: KiraIcon(
                playing ? KiraIcons.pause : KiraIcons.play,
                size: 32,
                color: scheme.onPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppInsets.xl),
        IconButton(
          tooltip: s.nextSurah,
          onPressed: state.surah < 114 ? controller.nextSurah : null,
          icon: KiraIcon(KiraIcons.skipForward, size: 26, color: scheme.onSurface),
        ),
      ],
    );
  }
}
