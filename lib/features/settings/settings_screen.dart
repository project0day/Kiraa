import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/app_models.dart';
import '../../core/providers/prayer_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../shared/labels.dart';
import '../../shared/widgets/ayah.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';

/// Settings root: navigation into all sub-screens + method/madhab pickers.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final settings = ref.watch(settingsProvider);
    final locale = Localizations.localeOf(context);
    final prayer = ref.watch(prayerProvider);

    return KiraScaffold(
      appBar: KiraAppBar(title: s.settingsTitle),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppInsets.xxl,
          AppInsets.m,
          AppInsets.xxl,
          AppInsets.xxxl,
        ),
        children: [
          // ── 1. Général (langue, apparence, widgets) ─────────────────
          SectionLabel(s.settingsSectionGeneral),
          _NavTile(
            icon: KiraIcons.translate,
            label: s.languageLabel,
            value: settings.localeCode == 'system'
                ? s.themeSystem
                : _languageName(settings.localeCode),
            onTap: () => context.push('/settings/language'),
          ),
          _NavTile(
            icon: KiraIcons.palette,
            label: s.appearanceLabel,
            value: presetName(
                s,
                Theme.of(context).brightness == Brightness.dark
                    ? settings.darkPreset
                    : settings.lightPreset),
            onTap: () => context.push('/settings/appearance'),
          ),
          _NavTile(
            icon: KiraIcons.widgets,
            label: s.settingsWidgetsLabel,
            value: s.settingsWidgetsDesc,
            onTap: () => context.push('/settings/widgets'),
          ),
          _NavTile(
            icon: KiraIcons.quran,
            label: s.ayahDisplayLabel,
            value: [
              if (settings.showArabic) s.ayahArabic,
              if (settings.showTranslit) s.ayahTranslit,
              if (settings.showTranslation) s.ayahTranslation,
            ].join(' + '),
            onTap: () => showAyahDisplaySheet(context),
          ),
          const SizedBox(height: AppInsets.xxl),

          // ── 2. Notifications ──────────────────────────────────────
          SectionLabel(s.notificationsLabel),
          _NavTile(
            icon: KiraIcons.bell,
            label: s.notificationsLabel,
            value: settings.notificationsEnabled ? s.notifScheduledOk : s.notifStateOff,
            onTap: () => context.push('/settings/notifications'),
          ),
          const SizedBox(height: AppInsets.xxl),

          // ── 3. Prière & calcul (méthode, madhab, emplacement) ─────
          SectionLabel(s.settingsSectionPrayer),
          _NavTile(
            icon: KiraIcons.calculator,
            label: s.calcMethodLabel,
            value: methodName(s, settings.effectiveMethod),
            onTap: () => _pickMethod(context, ref, s, settings.methodAuto ? null : settings.method),
          ),
          _NavTile(
            icon: KiraIcons.asr,
            label: s.asrMadhabLabel,
            value: settings.hanafiAsr ? s.madhabHanafi : s.madhabStandard,
            onTap: () => _pickMadhab(context, ref, s, settings.hanafiAsr),
          ),
          _NavTile(
            icon: KiraIcons.sliders,
            label: s.adjustLabel,
            value: settings.offsets.isEmpty ? s.adjustNone : s.adjustActive,
            onTap: () => context.push('/settings/adjust'),
          ),
          _NavTile(
            icon: KiraIcons.pin,
            label: s.locationLabel,
            value:
                settings.location?.labelFor(locale) ??
                '${prayer.location?.lat.toStringAsFixed(2) ?? '—'}, ${prayer.location?.lng.toStringAsFixed(2) ?? '—'}',
            onTap: () => context.push('/location-setup'),
          ),
          const SizedBox(height: AppInsets.xxl),

          // ── 4. À propos ───────────────────────────────────────────
          SectionLabel(s.aboutLabel),
          _NavTile(
            icon: KiraIcons.info,
            label: s.aboutLabel,
            value: '',
            onTap: () => context.push('/settings/about'),
          ),
        ],
      ),
    );
  }

  String _languageName(String code) => switch (code) {
    'fr' => 'Français',
    'en' => 'English',
    'ru' => 'Русский',
    'es' => 'Español',
    'it' => 'Italiano',
    'ar' => 'العربية',
    _ => code,
  };

  Future<void> _pickMethod(BuildContext context, WidgetRef ref, S s, CalcMethod? current) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheet) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * 0.75),
          // null = automatic; wrapped in a record because RadioGroup uses
          // null for "nothing selected".
          child: RadioGroup<(CalcMethod?,)>(
            groupValue: (current,),
            onChanged: (v) {
              if (v != null) ref.read(settingsProvider.notifier).setMethod(v.$1);
              Navigator.of(sheet).pop();
            },
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: AppInsets.l),
              children: [
                RadioListTile<(CalcMethod?,)>(
                  value: (null,),
                  title: Text(s.methodAuto, style: AppStyles.body(context, 14, w: FontWeight.w700)),
                ),
                for (final m in CalcMethod.values)
                  RadioListTile<(CalcMethod?,)>(
                    value: (m,),
                    title: Text(methodName(s, m), style: AppStyles.body(context, 14)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickMadhab(BuildContext context, WidgetRef ref, S s, bool hanafi) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheet) => SafeArea(
        child: RadioGroup<bool>(
          groupValue: hanafi,
          onChanged: (v) {
            ref.read(settingsProvider.notifier).setHanafiAsr(v ?? false);
            Navigator.of(sheet).pop();
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: AppInsets.m),
              RadioListTile<bool>(
                value: false,
                title: Text(s.madhabStandard, style: AppStyles.body(context, 13)),
              ),
              RadioListTile<bool>(
                value: true,
                title: Text(s.madhabHanafi, style: AppStyles.body(context, 13)),
              ),
              const SizedBox(height: AppInsets.m),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SurfaceCard(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            IconTile(icon, size: 42),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppStyles.body(context, 15, w: FontWeight.w600)),
                  if (value.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.muted(context, 12.5),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            KiraIcon(KiraIcons.next, size: 15, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
