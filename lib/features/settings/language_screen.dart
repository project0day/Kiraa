import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/settings_provider.dart';
import '../../shared/widgets/kira_widgets.dart';

/// Language picker: Français (default), English, Русский, Español + System.
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;
    final current = ref.watch(settingsProvider.select((st) => st.localeCode));

    final options = <(String, String, String)>[
      ('system', s.themeSystem, '🌐'),
      ('fr', 'Français', '🇫🇷'),
      ('en', 'English', '🇬🇧'),
      ('ru', 'Русский', '🇷🇺'),
      ('es', 'Español', '🇪🇸'),
      ('it', 'Italiano', '🇮🇹'),
      ('ar', 'العربية', '🕌'),
    ];

    return KiraScaffold(
      appBar: KiraAppBar(title: s.languageLabel),
      body: RadioGroup<String>(
        groupValue: current,
        onChanged: (v) => ref.read(settingsProvider.notifier).setLocale(v!),
        child: ListView(
        padding: const EdgeInsets.fromLTRB(AppInsets.xxl, AppInsets.m, AppInsets.xxl, AppInsets.xxxl),
        children: [
          for (final (code, name, flag) in options)
            Padding(
              padding: const EdgeInsets.only(bottom: AppInsets.s),
              child: Material(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.m),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.m),
                  onTap: () => ref.read(settingsProvider.notifier).setLocale(code),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppInsets.l, vertical: AppInsets.s + 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.m),
                      border: Border.all(
                        color: current == code ? kira.accentGold : kira.cardBorder,
                        width: current == code ? 1.6 : 0.8,
                      ),
                    ),
                    child: RadioListTile<String>(
                      value: code,
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.trailing,
                      title: Row(
                        children: [
                          Text(flag, style: const TextStyle(fontSize: 18)),
                          const SizedBox(width: AppInsets.m),
                          Text(name, style: AppStyles.body(context, 14, w: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      ),
    );
  }
}
