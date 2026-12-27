import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/app_models.dart';
import '../../core/providers/audio_providers.dart';
import '../../core/providers/extras_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../shared/labels.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';

/// Whose adhan is heard, for which prayers and how loud; then the reminders
/// that are not about a prayer.
class AdhanSection extends ConsumerStatefulWidget {
  const AdhanSection({super.key});

  @override
  ConsumerState<AdhanSection> createState() => _AdhanSectionState();
}

class _AdhanSectionState extends ConsumerState<AdhanSection> {
  AudioPlayer? _player;
  String? _heard;

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  Future<void> _listen(String sound) async {
    final stop = _heard == sound;
    setState(() => _heard = stop ? null : sound);
    final player = _player ??= AudioPlayer();
    try {
      await player.stop();
      if (stop) return;
      unawaited(ref.read(audioProvider.notifier).pause());
      await player
          .setAudioSource(AudioSource.uri(Uri.parse('android.resource://app.kira/raw/$sound')));
      await player.play();
      await player.stop();
    } catch (e) {
      debugPrint('KIRAA adhan: $e');
    }
    if (mounted && _heard == sound) setState(() => _heard = null);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final kira = context.kira;
    final x = ref.watch(extrasProvider);
    final style = ref.watch(settingsProvider.select((v) => v.notifStyle));
    void set(Extras v) => ref.read(extrasProvider.notifier).set(v);

    Widget listen(String sound) => IconButton(
          onPressed: () => _listen(sound),
          icon: KiraIcon(_heard == sound ? KiraIcons.stop : KiraIcons.play,
              size: 24, color: kira.accentGold),
        );
    Widget toggle(String title, String? note, bool value, ValueChanged<bool> on) => SwitchListTile(
          value: value,
          onChanged: on,
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: AppInsets.m),
          title: Text(title, style: AppStyles.body(context, 13, w: FontWeight.w600)),
          subtitle: note == null ? null : Text(note, style: AppStyles.muted(context, 11)),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionLabel(s.adhanTitle),
      SurfaceCard(
        padding: const EdgeInsets.symmetric(vertical: AppInsets.s),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (style != NotifStyle.soundAndVibrate)
            Padding(
              padding: const EdgeInsets.all(AppInsets.m),
              child: Text(s.adhanNeedSound, style: AppStyles.gold(context, 12.5, h: 1.4)),
            ),
          RadioGroup<AdhanVoice>(
            groupValue: x.voice,
            onChanged: (v) => set(x.copyWith(voice: v)),
            child: Column(children: [
              for (final v in AdhanVoice.values)
                RadioListTile<AdhanVoice>(
                  value: v,
                  dense: true,
                  contentPadding: const EdgeInsetsDirectional.only(start: AppInsets.m, end: 4),
                  title: Text(
                      switch (v) {
                        AdhanVoice.medina => s.adhanMedina,
                        AdhanVoice.doha => s.adhanDoha,
                        AdhanVoice.azeez => s.adhanAzeez,
                        AdhanVoice.chime => s.adhanChime,
                      },
                      style: AppStyles.body(context, 13, w: FontWeight.w600)),
                  secondary: listen(v.sound),
                ),
            ]),
          ),
          if (x.voice != AdhanVoice.chime) ...[
            const Divider(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppInsets.m),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.adhanFor, style: AppStyles.body(context, 13, w: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 4, children: [
                  for (final p in PrayerId.values)
                    if (p != PrayerId.sunrise)
                      FilterChip(
                        label: Text(prayerName(s, p)),
                        selected: x.adhanFor.contains(p),
                        onSelected: (on) => set(x.copyWith(adhanFor: {
                          ...x.adhanFor.where((e) => e != p),
                          if (on) p,
                        })),
                      ),
                ]),
                const SizedBox(height: 6),
                Row(children: [
                  Expanded(
                    child:
                        Text(s.adhanFajrNote, style: AppStyles.muted(context, 11.5, h: 1.4)),
                  ),
                  listen('adhan_fajr'),
                ]),
              ]),
            ),
            const Divider(height: 14),
            toggle(s.adhanLoud, s.adhanLoudDesc, x.loud, (v) => set(x.copyWith(loud: v))),
          ],
        ]),
      ),
      const SizedBox(height: AppInsets.xl),
      SectionLabel(s.extraReminders),
      SurfaceCard(
        padding: const EdgeInsets.symmetric(vertical: AppInsets.s, horizontal: AppInsets.s),
        child: Column(children: [
          toggle(s.kahfLabel, null, x.kahf, (v) => set(x.copyWith(kahf: v))),
          toggle(s.azkarRemind, null, x.azkar, (v) => set(x.copyWith(azkar: v))),
          toggle(s.suhoorRemind, s.suhoorRemindDesc, x.suhoor, (v) => set(x.copyWith(suhoor: v))),
        ]),
      ),
    ]);
  }
}
