import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../core/providers/audio_providers.dart';
import '../../core/providers/quran_providers.dart';
import '../../core/services/quran_downloads.dart';
import '../../shared/widgets/ayah.dart';

/// Surahs kept on the phone for listening without internet.
class DownloadsScreen extends ConsumerStatefulWidget {
  const DownloadsScreen({super.key});

  @override
  ConsumerState<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends ConsumerState<DownloadsScreen> {
  late var _reciter = ref.read(audioProvider).reciter;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final kira = context.kira;
    final d = ref.watch(downloadsProvider(_reciter));
    final downloads = ref.read(downloadsProvider(_reciter).notifier);
    final surahs = ref.watch(surahsProvider).valueOrNull ?? const <Surah>[];
    final busy = d.waiting.isNotEmpty;
    return KiraScaffold(
      appBar: KiraAppBar(title: s.downloadsTitle),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(
            AppInsets.xxl, AppInsets.m, AppInsets.xxl, AppInsets.xxxl),
        itemCount: surahs.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppInsets.l),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                ChoiceBar<Reciter>(
                  values: {for (final r in Reciter.values) r: r.displayName.split(' ').last},
                  selected: _reciter,
                  onChanged: (r) => setState(() => _reciter = r),
                ),
                const SizedBox(height: AppInsets.l),
                Text(s.downloadsUsed((d.bytes / 1048576).round(), d.sizes.length),
                    textAlign: TextAlign.center,
                    style: AppStyles.body(context, 15, w: FontWeight.w700)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (d.sizes.length + d.progress) / 114,
                    minHeight: 6,
                    color: kira.accentGold,
                    backgroundColor: kira.accentGold.withValues(alpha: .16),
                  ),
                ),
                const SizedBox(height: 10),
                Text(d.failed ? s.downloadFailed : s.downloadsHint,
                    textAlign: TextAlign.center, style: AppStyles.muted(context, 12.5, h: 1.4)),
                const SizedBox(height: AppInsets.l),
                if (busy || d.sizes.length < 114)
                  GoldButton(
                    label: busy ? s.downloadStop : s.downloadAll,
                    icon: busy ? KiraIcons.stop : KiraIcons.download,
                    expanded: true,
                    onTap: busy
                        ? downloads.stop
                        : () => downloads.add([for (var n = 1; n <= 114; n++) n]),
                  ),
                if (d.sizes.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => _delete(context, downloads),
                    icon: KiraIcon(KiraIcons.trash,
                        size: 19, color: Theme.of(context).colorScheme.error),
                    label: Text(s.downloadDelete,
                        style: AppStyles.body(context, 13.5,
                            w: FontWeight.w600, color: Theme.of(context).colorScheme.error)),
                  ),
              ]),
            );
          }
          final su = surahs[i - 1];
          final size = d.sizes[i];
          final coming = d.waiting.contains(i);
          final now = coming && d.waiting.first == i;
          return Column(children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              dense: true,
              leading: SizedBox(
                  width: 30,
                  child: Text('$i', textAlign: TextAlign.center, style: AppStyles.gold(context, 14))),
              title: Text(su.title(s.localeName), style: AppStyles.body(context, 15, w: FontWeight.w600)),
              subtitle: size == null
                  ? null
                  : Text('${(size / 1048576).toStringAsFixed(1)} MB',
                      style: AppStyles.muted(context, 12)),
              trailing: size != null
                  ? KiraIcon(KiraIcons.checkCircle, size: 23, color: kira.success)
                  : coming
                      ? SizedBox.square(
                          dimension: 23,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              value: now ? d.progress : 0,
                              color: kira.accentGold,
                              backgroundColor: kira.accentGold.withValues(alpha: .2)))
                      : KiraIcon(KiraIcons.download, size: 23, color: kira.accentGold),
              onTap: size != null || coming ? null : () => downloads.add([i]),
            ),
            Divider(height: 1, color: Theme.of(context).colorScheme.outlineVariant),
          ]);
        },
      ),
    );
  }

  Future<void> _delete(BuildContext context, QuranDownloads downloads) async {
    final s = S.of(context);
    final words = MaterialLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('${s.downloadDelete}?'),
        content: Text(_reciter.displayName),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false), child: Text(words.cancelButtonLabel)),
          TextButton(
              onPressed: () => Navigator.pop(dialog, true), child: Text(words.deleteButtonTooltip)),
        ],
      ),
    );
    if (yes ?? false) await downloads.deleteAll();
  }
}
