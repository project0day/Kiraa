
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/notification_scheduler.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/ornaments.dart';

/// Shell of the main flow: slim themed bottom bar over the 3 tab branches.
///
/// Back behaviour (Android hardware back / iOS swipe):
///  * on a non-home tab → switch to the home tab;
///  * on the home tab → double-back-to-exit (predictable, no accidental exit).
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  DateTime? _lastBackPress;

  @override
  void initState() {
    super.initState();
    // Cold start into the main flow: (re)apply the reminder schedule —
    // covers date change / reboot / permission changes since last run.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(notificationSchedulerProvider.notifier).reschedule();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        final current = widget.navigationShell.currentIndex;
        if (current != 0) {
          widget.navigationShell.goBranch(0);
          return;
        }
        final now = DateTime.now();
        if (_lastBackPress != null &&
            now.difference(_lastBackPress!) < const Duration(seconds: 2)) {
          SystemNavigator.pop();
          return;
        }
        _lastBackPress = now;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(s.exitConfirm), duration: const Duration(seconds: 2)));
      },
      child: Scaffold(
        backgroundColor: scheme.surface,
        body: widget.navigationShell,
        extendBody: true,
        bottomNavigationBar: _KiraNavBar(shell: widget.navigationShell),
      ),
    );
  }
}

/// Floating pill: a nearly solid themed tint floating over the content (extendBody). The
/// area around the pill stays fully transparent — the system nav zone
/// shows the app content behind it, so no screen space is wasted.
class _KiraNavBar extends StatelessWidget {
  const _KiraNavBar({required this.shell});
  final StatefulNavigationShell shell;

  /// Height of the glass pill itself (icon + label).
  static const double pillHeight = 68;

  /// Screen-edge gap on the left/right of the pill.
  static const double sideMargin = 16;

  /// Gap between the pill and the (transparent) system nav area.
  static const double bottomMargin = 12;

  @override
  Widget build(BuildContext context) {
    final kira = context.kira;
    final radius = BorderRadius.circular(pillHeight / 2);

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(sideMargin, 0, sideMargin, bottomMargin),
        child: ClipRRect(
          borderRadius: radius,
          // Nearly solid instead of a live blur, which cost every frame of
          // scrolling under it.
          child: SizedBox(
            child: Material(
              color: kira.navBarBackground.withValues(alpha: 1),
              shape: RoundedRectangleBorder(
                borderRadius: radius,
                side: BorderSide(
                  color: kira.accentGold.withValues(alpha: 0.35),
                  width: 0.9,
                ),
              ),
              child: SizedBox(
                height: pillHeight,
                child: Row(
                  children: [
                    _TabButton(
                      shell: shell,
                      index: 0,
                      icon: KiraIcons.mosque,
                      labelKey: 'tabHome',
                    ),
                    _TabButton(
                      shell: shell,
                      index: 1,
                      icon: KiraIcons.compass,
                      labelKey: 'tabQibla',
                    ),
                    _TabButton(
                      shell: shell,
                      index: 2,
                      icon: KiraIcons.quran,
                      labelKey: 'tabQuran',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.shell,
    required this.index,
    required this.icon,
    required this.labelKey,
  });

  final StatefulNavigationShell shell;
  final int index;
  final String icon;
  final String labelKey;

  String _label(S s, String key) => switch (key) {
        'tabHome' => s.tabHome,
        'tabQibla' => s.tabQibla,
        'tabQuran' => s.tabQuran,
        _ => '',
      };

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final kira = context.kira;
    final scheme = Theme.of(context).colorScheme;
    final active = shell.currentIndex == index;
    final label = _label(s, labelKey);

    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            shell.goBranch(index, initialLocation: active);
          },
          borderRadius: BorderRadius.circular(AppRadius.m),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: active
                    ? StarMedallion(
                        key: const ValueKey(true),
                        size: 38,
                        filled: true,
                        child: KiraIcon(icon, size: 21, color: scheme.onPrimary),
                      )
                    : SizedBox.square(
                        key: const ValueKey(false),
                        dimension: 38,
                        child: Center(
                          child: KiraIcon(icon, size: 25, color: scheme.onSurfaceVariant),
                        ),
                      ),
              ),
              const SizedBox(height: 1),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppStyles.body(
                  context,
                  11,
                  w: active ? FontWeight.w600 : FontWeight.w500,
                  color: active ? kira.accentGold : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
