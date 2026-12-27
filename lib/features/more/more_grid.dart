import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';

/// Entrances to everything beside the prayers, on the sheet of the home screen.
class MoreGrid extends StatelessWidget {
  const MoreGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final tiles = [
      (KiraIcons.moon, s.ramadanTitle, '/ramadan'),
      (KiraIcons.beads, s.tasbihTitle, '/tasbih'),
      (KiraIcons.bookmark, s.azkarTitle,
          DateTime.now().hour < 14 ? '/azkar/morning' : '/azkar/evening'),
      (KiraIcons.star, s.namesTitle, '/names'),
      (KiraIcons.mosque, s.mosquesTitle, '/mosques'),
      (KiraIcons.memorize, s.memorizeTitle, '/memorize/112'),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionLabel(s.moreTitle),
      SurfaceCard(
        onTap: () => context.push('/calendar'),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        child: Row(children: [
          const IconTile(KiraIcons.calendar, size: 42),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.calendarTitle, style: AppStyles.body(context, 15, w: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(s.calendarSubtitle, style: AppStyles.muted(context, 12.5)),
            ]),
          ),
          const SizedBox(width: 8),
          KiraIcon(KiraIcons.next,
              size: 15, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ]),
      ),
      const SizedBox(height: 10),
      for (final row in [tiles.sublist(0, 3), tiles.sublist(3)]) ...[
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final (i, (icon, label, route)) in row.indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: SurfaceCard(
                  onTap: () => context.push(route),
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                  child: Column(children: [
                    IconTile(icon, size: 42),
                    const SizedBox(height: 9),
                    Text(label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppStyles.body(context, 12, w: FontWeight.w600, h: 1.25)),
                  ]),
                ),
              ),
            ],
          ]),
        ),
        if (row.first == tiles.first) const SizedBox(height: 10),
      ],
    ]);
  }
}
