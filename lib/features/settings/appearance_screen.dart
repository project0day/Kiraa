import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/constants/assets.dart';
import '../../core/constants/theme_presets.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/app_models.dart';
import '../../core/providers/prayer_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/background_service.dart';
import '../../core/services/settings_service.dart' show PhotoFrame, SettingsState;
import '../../core/services/sky.dart';
import '../../shared/labels.dart';
import '../../shared/widgets/ayah.dart' show ChoiceBar;
import '../../shared/widgets/color_picker.dart';
import '../../shared/widgets/home_backdrop.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../shared/widgets/ornaments.dart';
import 'photo_frame_screen.dart';

final customBackgroundServiceProvider = Provider<CustomBackgroundService>((ref) {
  return CustomBackgroundService();
});

const _darkAccents = [0xFF58D0A4, 0xFF5FD0DC, 0xFF8DBBF0, 0xFFC0A6F2, 0xFFF2A0B8, 0xFFD9DDE2];
const _lightAccents = [0xFF17604C, 0xFF0E5F6C, 0xFF26518F, 0xFF5F4299, 0xFF93382F, 0xFF3A3F46];

/// Appearance: ready themes, the home background and the accent. Every tap
/// is applied at once, to the whole app and to the previews here.
class AppearanceScreen extends ConsumerStatefulWidget {
  const AppearanceScreen({super.key});

  @override
  ConsumerState<AppearanceScreen> createState() => _AppearanceScreenState();
}

class _AppearanceScreenState extends ConsumerState<AppearanceScreen> {
  bool _picking = false;

  Future<void> _pickPhoto() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final service = ref.read(customBackgroundServiceProvider);
      final path = await service.pick();
      if (path == null) return;
      if (!mounted) return await service.discard(path);

      final old = ref.read(settingsProvider).customBgPath;
      final set = await _framePhoto(path);
      final unused = set ? old : path;
      if (unused != null) await service.discard(unused);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  /// Lets the user place the photo; true once it is the background. Waits for
  /// the screen to be gone, it draws the file until then.
  Future<bool> _framePhoto(String path, {PhotoFrame initial = const PhotoFrame()}) async {
    final set = ref.read(settingsProvider.notifier);
    final route = MaterialPageRoute<PhotoFrame>(
      fullscreenDialog: true,
      builder: (_) => PhotoFrameScreen(path: path, initial: initial),
    );
    final frame = await Navigator.of(context, rootNavigator: true).push(route);
    if (frame != null) await set.setCustomBg(path, frame);
    await route.completed;
    return frame != null;
  }

  Future<void> _removePhoto() async {
    final path = ref.read(settingsProvider).customBgPath;
    await ref.read(settingsProvider.notifier).setCustomBg(null);
    if (path != null) await ref.read(customBackgroundServiceProvider).discard(path);
  }

  Future<void> _pickColor(Color initial, Future<void> Function(int argb) apply) async {
    final color = await showKiraColorPicker(context, initial: initial);
    if (color != null) await apply(color.toARGB32());
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final kira = context.kira;
    final settings = ref.watch(settingsProvider);
    final set = ref.read(settingsProvider.notifier);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final auto = settings.themeMode == ThemeMode.system;
    final shown = dark ? settings.darkPreset : settings.lightPreset;

    return KiraScaffold(
      appBar: KiraAppBar(
        title: s.appearanceTitle,
        actions: [
          IconButton(
            tooltip: s.appearanceReset,
            icon: KiraIcon(KiraIcons.reset, size: 23, color: kira.accentGold),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await set.resetAppearance();
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(s.appearanceResetDone)));
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppInsets.xl,
          AppInsets.s,
          AppInsets.xl,
          AppInsets.xxxl + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          const _ThemePreview(),
          const SizedBox(height: AppInsets.xxl),

          // ── Ready themes ──────────────────────────────────────────
          SectionLabel(s.presetsLabel),
          for (final row in [ThemePreset.values.take(4), ThemePreset.values.skip(4)]) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, p) in row.indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: _PresetTile(
                      preset: p,
                      // With day/night switching both chosen themes are marked.
                      selected:
                          p == shown ||
                          auto && (p == settings.darkPreset || p == settings.lightPreset),
                      onTap: () => set.setPreset(p),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppInsets.m),
          ],
          _SwitchCard(
            title: s.autoThemeLabel,
            hint: s.autoThemeHint,
            value: auto,
            onChanged: (v) =>
                set.setThemeMode(v ? ThemeMode.system : (dark ? ThemeMode.dark : ThemeMode.light)),
          ),
          const SizedBox(height: AppInsets.xxl),

          // ── Accent ────────────────────────────────────────────────
          SectionLabel(s.accentColorLabel),
          _accents(s, settings, shown),
          const SizedBox(height: AppInsets.xxl),

          // ── Home background ───────────────────────────────────────
          SectionLabel(s.homeBgLabel),
          ChoiceBar<BgStyle>(
            values: {
              BgStyle.sky: s.bgStyleSky,
              BgStyle.gradient: s.bgStyleGradient,
              BgStyle.solid: s.bgStyleSolid,
              BgStyle.photo: s.bgStylePhotos,
            },
            selected: settings.bgStyle,
            onChanged: set.setBgStyle,
          ),
          const SizedBox(height: AppInsets.m),
          _HomePreview(settings: settings),
          const SizedBox(height: AppInsets.m),
          switch (settings.bgStyle) {
            BgStyle.sky => Text(s.skyHint, style: AppStyles.muted(context, 14, h: 1.45)),
            BgStyle.gradient => _gradients(s, settings, kira),
            BgStyle.solid => _solids(s, settings, kira),
            BgStyle.photo => _photos(s, settings),
          },
          if (settings.bgStyle == BgStyle.sky) ...[
            const SizedBox(height: AppInsets.m),
            _SwitchCard(
              title: s.mosqueLabel,
              hint: s.mosqueHint,
              value: settings.mosque,
              onChanged: set.setMosque,
            ),
            if (settings.mosque) ...[
              const SizedBox(height: AppInsets.m),
              Row(
                children: [
                  for (final (i, art) in MosqueArt.values.indexed) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: _Swatch(
                        height: 118,
                        label: switch (art) {
                          MosqueArt.palm => s.mosquePalm,
                          MosqueArt.lake => s.mosqueLake,
                          MosqueArt.court => s.mosqueCourt,
                        },
                        fill: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFF071030), Color(0xFF2B4478)],
                          ),
                          image: DecorationImage(
                            image: ResizeImage(AssetImage(art.night), width: 330),
                            fit: BoxFit.cover,
                          ),
                        ),
                        selected: settings.mosqueArt == art,
                        onTap: () => set.setMosqueArt(art),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ] else ...[
            const SizedBox(height: AppInsets.m),
            _SwitchCard(
              title: s.liveSkyLabel,
              hint: s.liveSkyHint,
              value: settings.liveSky,
              onChanged: set.setLiveSky,
            ),
          ],
          const SizedBox(height: AppInsets.m),
          _SwitchCard(
            title: s.weatherLabel,
            hint: s.weatherHint,
            value: settings.weather,
            onChanged: set.setWeather,
          ),
        ],
      ),
    );
  }

  Widget _accents(S s, SettingsState settings, ThemePreset shown) {
    final set = ref.read(settingsProvider.notifier);
    final picks = shown.dark ? _darkAccents : _lightAccents;
    final own = settings.accentColor;
    return _DotRow(
      children: [
        _Dot(
          label: s.accentOfTheme,
          fill: BoxDecoration(color: shown.accent),
          selected: own == null,
          onTap: () => set.setAccentColor(null),
        ),
        for (final c in picks)
          _Dot(
            label: '#${c.toRadixString(16).substring(2)}',
            fill: BoxDecoration(color: Color(c)),
            selected: own == c,
            onTap: () => set.setAccentColor(c),
          ),
        _Dot.own(
          label: s.accentCustom,
          color: own != null && !picks.contains(own) ? Color(own) : null,
          onTap: () => _pickColor(own == null ? shown.accent : Color(own), set.setAccentColor),
        ),
      ],
    );
  }

  Widget _gradients(S s, SettingsState settings, KiraPalette kira) {
    final set = ref.read(settingsProvider.notifier);
    final (a, b) = HomeBackdrop.gradientColors(settings, kira);
    final own = settings.bgGradTop != null || settings.bgGradBottom != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (i, g) in GradientShape.values.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _Swatch(
                  label: shapeName(s, g),
                  fill: BoxDecoration(gradient: g.build(a, b)),
                  selected: settings.gradientShape == g,
                  onTap: () => set.setGradientShape(g),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppInsets.m),
        Row(
          children: [
            Expanded(
              child: Text(
                own ? s.ownColors : s.themeColors,
                style: AppStyles.body(context, 14, w: FontWeight.w600),
              ),
            ),
            if (own)
              IconButton(
                tooltip: s.themeColors,
                icon: KiraIcon(KiraIcons.reset, size: 21, color: kira.accentGold),
                onPressed: () => set.setBgGradient(null, null),
              ),
            _Dot.own(
              label: s.gradTopLabel,
              color: a,
              selected: false,
              onTap: () => _pickColor(a, (c) => set.setBgGradient(c, b.toARGB32())),
            ),
            const SizedBox(width: 10),
            _Dot.own(
              label: s.gradBottomLabel,
              color: b,
              selected: false,
              onTap: () => _pickColor(b, (c) => set.setBgGradient(a.toARGB32(), c)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _solids(S s, SettingsState settings, KiraPalette kira) {
    final set = ref.read(settingsProvider.notifier);
    return _DotRow(
      children: [
        for (final (i, t) in ThemePreset.solidSteps.indexed)
          _Dot(
            label: '${s.bgStyleSolid} ${i + 1}',
            fill: BoxDecoration(color: Color.lerp(kira.bgTop, kira.bgBottom, t)),
            selected: settings.bgSolid == null && settings.solidStep == i,
            onTap: () => set.setSolidStep(i),
          ),
        _Dot.own(
          label: s.accentCustom,
          color: settings.bgSolid == null ? null : Color(settings.bgSolid!),
          onTap: () => _pickColor(HomeBackdrop.solidColor(settings, kira), set.setBgSolid),
        ),
      ],
    );
  }

  Widget _photos(S s, SettingsState settings) {
    final set = ref.read(settingsProvider.notifier);
    final scheme = Theme.of(context).colorScheme;
    final path = settings.customBgPath;
    final own = path != null && File(path).existsSync();
    final standards = {
      StandardBg.emeraldNight: s.bgDefault,
      StandardBg.kaaba: s.bgKaaba,
      StandardBg.nightMosque: s.bgNight,
      StandardBg.desert: s.bgDesert,
      StandardBg.arches: s.bgArch,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GoldButton(
          label: own ? s.customBgReplaceBtn : s.customBgChooseBtn,
          icon: KiraIcons.images,
          enabled: !_picking,
          expanded: true,
          onTap: _pickPhoto,
        ),
        if (own) ...[
          const SizedBox(height: AppInsets.s),
          OutlinedButton(
            onPressed: _picking ? null : () => _framePhoto(path, initial: settings.photoFrame),
            style: OutlinedButton.styleFrom(
              foregroundColor: context.kira.accentGold,
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(s.photoFrameTitle),
          ),
          TextButton(
            onPressed: _removePhoto,
            style: TextButton.styleFrom(
              foregroundColor: scheme.error,
              minimumSize: const Size.fromHeight(44),
            ),
            child: Text(s.delete),
          ),
        ],
        const SizedBox(height: AppInsets.m),
        SizedBox(
          height: 132,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final MapEntry(key: bg, value: label) in standards.entries)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: SizedBox(
                    width: 84,
                    child: _Swatch(
                      height: 104,
                      label: label,
                      fill: BoxDecoration(
                        image: DecorationImage(
                          image: ResizeImage(AssetImage(bg.asset!), width: 260),
                          fit: BoxFit.cover,
                        ),
                      ),
                      selected: !own && settings.standardBg == bg,
                      onTap: () async {
                        // A ready picture replaces the own one on the screen.
                        if (own) await _removePhoto();
                        await set.setStandardBg(bg);
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// How the app looks right now: a small prayer card in the current theme.
class _ThemePreview extends ConsumerWidget {
  const _ThemePreview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final kira = context.kira;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final gold = dark ? kira.accentGold : Color.lerp(kira.goldSoft, Colors.white, 0.6)!;
    final next = ref.watch(prayerProvider).next;
    final id = next?.entry.id ?? PrayerId.asr;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kira.heroTop, kira.heroBottom],
        ),
        border: Border.all(color: gold.withValues(alpha: 0.6)),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: GirihPattern(color: gold.withValues(alpha: 0.14), tile: 58)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.nextPrayerLabel,
                        style: AppStyles.body(context, 13, w: FontWeight.w600, color: gold),
                      ),
                      Text(
                        prayerName(s, id),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppStyles.display(
                          context,
                          28,
                          h: 1.25,
                        ).copyWith(color: AppColors.ivory),
                      ),
                      Text(
                        next == null ? '—' : formatHm(next.entry.time),
                        style: AppStyles.body(
                          context,
                          40,
                          w: FontWeight.w700,
                          h: 1.1,
                          color: AppColors.ivory,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    GoldCalligraphy(
                      prayerNameArabic(id),
                      size: 38,
                      colors: [Color.lerp(gold, Colors.white, 0.45)!, gold],
                    ),
                    const SizedBox(height: 12),
                    if (next != null)
                      Text(
                        timeLeft(s, next.remaining),
                        style: AppStyles.body(context, 13, w: FontWeight.w600, color: gold),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The home background in small, living through a whole day.
class _HomePreview extends ConsumerStatefulWidget {
  const _HomePreview({required this.settings});
  final SettingsState settings;

  @override
  ConsumerState<_HomePreview> createState() => _HomePreviewState();
}

class _HomePreviewState extends ConsumerState<_HomePreview> with SingleTickerProviderStateMixin {
  late final AnimationController _day = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _day.stop();
    } else if (!_day.isAnimating) {
      _day.repeat();
    }
  }

  @override
  void dispose() {
    _day.dispose();
    super.dispose();
  }

  static const _sample = {
    PrayerId.fajr: 390.0,
    PrayerId.sunrise: 460.0,
    PrayerId.dhuhr: 785.0,
    PrayerId.asr: 960.0,
    PrayerId.maghrib: 1110.0,
    PrayerId.isha: 1190.0,
  };

  @override
  Widget build(BuildContext context) {
    final prayer = ref.watch(prayerProvider);
    final day = prayer.today.isEmpty ? _sample : SkyFrame.minutes(prayer.today);
    final now = prayer.locationNow ?? DateTime.now();
    final start = now.hour * 60.0 + now.minute;
    final moon = MoonPhase.at(now);
    final live = HomeBackdrop.isLive(widget.settings);

    return LayoutBuilder(
      builder: (context, box) {
        final height = box.maxWidth * 0.86;
        return ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: SizedBox(
            height: height,
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _day,
                builder: (context, _) {
                  final minute = (start + (live ? _day.value * 1440 : 0)) % 1440;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      HomeBackdrop(
                        settings: widget.settings,
                        frame: SkyFrame.at(minute, day),
                        moon: moon,
                        horizon: height + 22,
                        moment: now.add(Duration(seconds: ((minute - start) * 60).round())),
                        latitude: prayer.location?.lat ?? 45,
                        longitude: prayer.location?.lng ?? 0,
                      ),
                      if (live)
                        Positioned(
                          left: 12,
                          top: 12,
                          child: DecoratedBox(
                            decoration: const ShapeDecoration(
                              color: Color(0x9E061C28),
                              shape: StadiumBorder(),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              child: Text(
                                '${(minute ~/ 60).toString().padLeft(2, '0')}:'
                                '${(minute.toInt() % 60).toString().padLeft(2, '0')}',
                                style: AppStyles.body(
                                  context,
                                  14,
                                  w: FontWeight.w600,
                                  color: AppColors.ivory,
                                ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Miniature of the app in one of the themes.
class _PresetTile extends StatelessWidget {
  const _PresetTile({required this.preset, required this.selected, required this.onTap});

  final ThemePreset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final line = preset.dark ? const Color(0x38FFFFFF) : const Color(0xD9FFFFFF);
    Widget bar() => Container(
      height: 7,
      margin: const EdgeInsets.only(top: 5),
      decoration: BoxDecoration(color: line, borderRadius: BorderRadius.circular(4)),
    );
    return _Swatch(
      height: 94,
      label: presetName(s, preset),
      selected: selected,
      onTap: onTap,
      fill: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [preset.top, preset.bottom],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 34,
              padding: const EdgeInsets.only(left: 7),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [preset.heroTop, preset.heroBottom],
                ),
              ),
              child: Container(
                width: 24,
                height: 6,
                decoration: BoxDecoration(
                  color: preset.dark
                      ? preset.accent
                      : Color.lerp(preset.accent, Colors.white, 0.75),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            bar(),
            bar(),
          ],
        ),
      ),
    );
  }
}

/// Rounded sample with a name; the chosen one gets a ring and a check.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.fill,
    required this.selected,
    required this.onTap,
    this.height = 74,
    this.child,
  });

  final String label;
  final BoxDecoration fill;
  final bool selected;
  final VoidCallback onTap;
  final double height;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final kira = context.kira;
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: height,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? kira.accentGold : Colors.transparent,
                  width: 2.4,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: fill.copyWith(
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: const Color(0x40808080)),
                    ),
                    child: child,
                  ),
                  if (selected)
                    Positioned(
                      right: 5,
                      top: 5,
                      child: Container(
                        width: 22,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: kira.accentGold, shape: BoxShape.circle),
                        child: KiraIcon(KiraIcons.check, size: 13, color: scheme.onPrimary),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: AppStyles.body(context, 13, w: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// All samples in one line, whatever the width.
class _DotRow extends StatelessWidget {
  const _DotRow({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final c in children)
        Flexible(
          child: Padding(padding: const EdgeInsets.only(right: 2), child: c),
        ),
    ],
  );
}

/// Round color sample.
class _Dot extends StatelessWidget {
  const _Dot({required this.label, required this.fill, required this.selected, required this.onTap})
    : own = false;

  /// Opens the color picker; a rainbow until a color is chosen.
  _Dot.own({required this.label, required Color? color, required this.onTap, bool? selected})
    : own = true,
      selected = selected ?? color != null,
      fill = color != null
          ? BoxDecoration(color: color)
          : const BoxDecoration(
              gradient: SweepGradient(
                colors: [
                  Color(0xFFE5736B),
                  Color(0xFFE8C15A),
                  Color(0xFF6CC58B),
                  Color(0xFF5FB2E0),
                  Color(0xFFA98BE0),
                  Color(0xFFE5736B),
                ],
              ),
            );

  final String label;
  final BoxDecoration fill;
  final bool selected;
  final bool own;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final kira = context.kira;
    final color = fill.color;
    final mark = color == null || color.computeLuminance() > 0.4
        ? const Color(0xFF14202A)
        : Colors.white;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 50,
            height: 50,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? kira.accentGold : Colors.transparent,
                width: 2.4,
              ),
            ),
            child: Container(
              alignment: Alignment.center,
              decoration: fill.copyWith(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x59808080)),
              ),
              child: own
                  ? KiraIcon(KiraIcons.dropper, size: 18, color: mark)
                  : selected
                  ? KiraIcon(KiraIcons.check, size: 16, color: mark)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _SwitchCard extends StatelessWidget {
  const _SwitchCard({
    required this.title,
    required this.hint,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: EdgeInsets.zero,
    child: SwitchListTile(
      value: value,
      onChanged: onChanged,
      contentPadding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
      title: Text(title, style: AppStyles.body(context, 15, w: FontWeight.w600)),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(hint, style: AppStyles.muted(context, 13, h: 1.35)),
      ),
    ),
  );
}
