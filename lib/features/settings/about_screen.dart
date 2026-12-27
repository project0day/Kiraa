import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../shared/widgets/ornaments.dart';
import 'support_cards.dart';

/// About: honest description, version, data sources, OSS licenses.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<String> _version() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return '${info.version} (${info.buildNumber})';
    } catch (_) {
      return '1.10.0';
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;

    return KiraScaffold(
      appBar: KiraAppBar(title: s.aboutTitle),
      body: ListView(
        padding: EdgeInsets.fromLTRB(AppInsets.xxl, AppInsets.m, AppInsets.xxl, context.listBottom),
        children: [
          const SizedBox(height: AppInsets.l),
          const Center(child: Basmala(width: 230)),
          const SizedBox(height: AppInsets.xl),
          Center(
            child: Text(
              'KIRAA',
              style: AppStyles.display(context, 42, w: FontWeight.w800).copyWith(
                letterSpacing: 8,
                color: kira.accentGold,
              ),
            ),
          ),
          const SizedBox(height: AppInsets.s),
          Center(
            child: Text(
              s.slogan,
              textAlign: TextAlign.center,
              style: AppStyles.muted(context, 12, h: 1.5),
            ),
          ),
          const SizedBox(height: AppInsets.xxl),
          SurfaceCard(
            child: Text(
              s.aboutBody,
              style: AppStyles.body(context, 13, h: 1.7),
            ),
          ),
          const SizedBox(height: AppInsets.l),
          const SupportCards(),
          const SizedBox(height: AppInsets.xl),
          SectionLabel(s.versionLabel),
          SurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: AppInsets.l, vertical: AppInsets.m),
            child: Row(
              children: [
                KiraIcon(KiraIcons.seal, size: 20, color: kira.accentGold),
                const SizedBox(width: AppInsets.m),
                const Text('KIRAA'),
                const Spacer(),
                FutureBuilder<String>(
                  future: _version(),
                  builder: (context, snap) => Text(
                    snap.data ?? '…',
                    style: AppStyles.muted(context, 13, w: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppInsets.xl),
          SectionLabel(s.sourcesLabel),
          SurfaceCard(
            child: Text(
              s.sourcesBody,
              style: AppStyles.muted(context, 12, h: 1.6),
            ),
          ),
          const SizedBox(height: AppInsets.xl),
          SectionLabel(s.creditsLabel),
          SurfaceCard(
            child: Text(
              'Phosphor Icons (MIT)\n'
              'Aref Ruqaa, Amiri, Inter, Playfair Display (SIL OFL)\n'
              'Basmala: Wikimedia Commons (CC0)\n'
              'Weather data: Open-Meteo.com (CC BY 4.0)\n'
              'Translations and Latin transcription: tanzil.net\n'
              '(Э. Кулиев · Saheeh International · M. Hamidullah · J. Cortés · H. R. Piccardo)\n'
              'Кириллическая транскрипция: alquran.cloud\n'
              'Moon: NASA/GSFC/Arizona State University\n'
              'Star catalogue: d3-celestial, Olaf Frohn (BSD-3)\n'
              'Places: GeoNames.org (CC BY 4.0)\n'
              'Adhan: ejaz215 (CC BY 3.0), Aaqib Azeez (CC0),\n'
              'Adhan Recordings from Doha, archive.org (public domain)\n'
              'Verse by verse recitation: everyayah.com\n'
              '© OpenStreetMap contributors',
              style: AppStyles.muted(context, 12, h: 1.7),
            ),
          ),
          const SizedBox(height: AppInsets.xl),
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: KiraIcon(KiraIcons.article, size: 20, color: kira.accentGold),
              title: Text(s.licensesLabel, style: AppStyles.body(context, 13, w: FontWeight.w600)),
              trailing: KiraIcon(KiraIcons.next, size: 15, color: scheme.onSurfaceVariant),
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'KIRAA',
                applicationVersion: '1.13.0',
                useRootNavigator: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
