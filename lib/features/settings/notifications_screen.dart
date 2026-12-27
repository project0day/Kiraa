import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/app_models.dart';
import '../../core/providers/extras_provider.dart';
import '../../core/providers/notification_scheduler.dart';
import '../../core/providers/settings_provider.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import 'adhan_section.dart';

/// Notification settings — organized as CLEAR SECTIONS (v1.4.0):
///   1. Autorisations système  — live status of the three permissions
///      prayer reminders depend on (notifications / exact alarms /
///      battery exemption), each with a one-tap fix action;
///   2. Rappels                — master switch;
///   3. Rappels par prière     — one switch per prayer slot;
///   4. Rappels anticipés      — 15/30-minute pre-reminders;
///   5. Style de notification  — sound+vibrate / vibrate / silent;
///   6. Tests                  — instant sound & vibration checks.
/// Every switch drives real behaviour and re-schedules immediately.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen>
    with WidgetsBindingObserver {
  bool _checking = false;
  bool? _permNotifications;
  bool? _permExact;
  bool? _permBattery;
  int? _planned;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from a system settings page → re-read the real status.
    if (state == AppLifecycleState.resumed) _refreshPermissions();
  }

  /// Reads the three permission states the reminder chain depends on.
  /// Every channel call is guarded: in plugin-dead environments (tests)
  /// the statuses simply stay null ("…") instead of crashing.
  Future<void> _refreshPermissions() async {
    setState(() => _checking = true);
    try {
      final service = ref.read(notificationServiceProvider);

      bool? notifications;
      try {
        notifications = await service.ensurePermission(); // asks if not yet asked
      } catch (_) {}

      bool? exact;
      bool? battery;
      if (Platform.isAndroid) {
        try {
          exact = await service.canScheduleExact();
        } catch (_) {}
        try {
          final st = await Permission.ignoreBatteryOptimizations.status;
          battery = st.isGranted;
        } catch (_) {}
      }

      final planned = await service.pendingCount();

      if (mounted) {
        setState(() {
          _planned = planned;
          _permNotifications = notifications;
          _permExact = exact;
          _permBattery = battery;
        });
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  /// Notifications row: ask → if still denied, deep-link to app settings.
  Future<void> _fixNotifications() async {
    final service = ref.read(notificationServiceProvider);
    final granted = await service.ensurePermission();
    if (!granted) {
      await openAppSettings(); // OS refuses re-asking: open the app page
    }
    await _refreshPermissions();
    if (granted) {
      await ref.read(notificationSchedulerProvider.notifier).reschedule();
    }
  }

  /// Exact alarms row: opens the special-access system page (Android 12+).
  Future<void> _fixExact() async {
    await ref
        .read(notificationServiceProvider)
        .requestExactAlarmPermission();
    await _refreshPermissions();
  }

  /// Battery row: shows the "ignore battery optimizations" system dialog.
  Future<void> _fixBattery() async {
    await Permission.ignoreBatteryOptimizations.request();
    await _refreshPermissions();
  }

  Future<void> _reschedule() async {
    await ref.read(notificationSchedulerProvider.notifier).reschedule();
  }

  Future<void> _testScheduled(S s, NotifStyle style) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref.read(notificationServiceProvider).testScheduled(
        title: s.testNotifTitle,
        body: s.testNotifBody,
        style: style,
        sound: ref.read(extrasProvider).voice.sound,
        loud: ref.read(extrasProvider).loud);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(ok ? s.scheduledTestDone : s.notifPermissionBody)));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final service = ref.read(notificationServiceProvider);

    final slots = <(PrayerId, String)>[
      (PrayerId.fajr, s.prayerFajr),
      (PrayerId.sunrise, s.prayerSunrise),
      (PrayerId.dhuhr, s.prayerDhuhr),
      (PrayerId.asr, s.prayerAsr),
      (PrayerId.maghrib, s.prayerMaghrib),
      (PrayerId.isha, s.prayerIsha),
    ];

    final on = settings.notificationsEnabled;

    return KiraScaffold(
      appBar: KiraAppBar(title: s.notificationsTitle),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppInsets.xxl, AppInsets.m, AppInsets.xxl, AppInsets.xxxl),
        children: [
          // ── 1. Autorisations système ───────────────────────────────
          SectionLabel(s.notifSectionPermissions),
          SurfaceCard(
            padding: const EdgeInsets.symmetric(
                vertical: AppInsets.s, horizontal: AppInsets.s),
            child: Column(
              children: [
                _PermRow(
                  icon: KiraIcons.bell,
                  label: s.notifPermNotifications,
                  status: _permNotifications,
                  onTap: _fixNotifications,
                ),
                if (Platform.isAndroid) ...[
                  Divider(height: 1, indent: 48, color: scheme.outlineVariant),
                  _PermRow(
                    icon: KiraIcons.alarm,
                    label: s.notifPermExact,
                    status: _permExact,
                    onTap: _fixExact,
                  ),
                  Divider(height: 1, indent: 48, color: scheme.outlineVariant),
                  _PermRow(
                    icon: KiraIcons.battery,
                    label: s.notifPermBattery,
                    status: _permBattery,
                    onTap: _fixBattery,
                  ),
                ],
              ],
            ),
          ),
          if (Platform.isAndroid && _permBattery == false) ...[
            const SizedBox(height: AppInsets.m),
            Text(
              s.notifBatteryHint,
              style: AppStyles.muted(context, 12, h: 1.55),
            ),
          ],
          if (on && (_planned ?? 0) > 0) ...[
            const SizedBox(height: AppInsets.m),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                KiraIcon(KiraIcons.checkCircle, size: 17, color: kira.success),
                const SizedBox(width: 6),
                Text(s.notifPlannedCount(_planned!),
                    style: AppStyles.muted(context, 12.5, w: FontWeight.w600)),
              ],
            ),
          ],
          if (_checking)
            Padding(
              padding: const EdgeInsets.only(top: AppInsets.m),
              child: Center(
                child: SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: kira.accentGold,
                  ),
                ),
              ),
            ),
          const SizedBox(height: AppInsets.xl),

          // ── 2. Master switch ─────────────────────────────────────
          SectionLabel(s.notifMasterLabel),
          SurfaceCard(
            child: SwitchListTile(
              value: on,
              onChanged: (v) async {
                await controller.setNotificationsEnabled(v);
                if (v) {
                  await _refreshPermissions();
                  await _reschedule();
                }
              },
              title: Text(s.notifMasterLabel,
                  style: AppStyles.body(context, 14, w: FontWeight.w600)),
              subtitle: Text(s.notifMasterDesc,
                  style: AppStyles.muted(context, 11, h: 1.4)),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: AppInsets.xl),

          // ── 3. Per-prayer toggles ─────────────────────────────────
          SectionLabel(s.notifSectionPrayers),
          _disabledUnlessOn(
            on,
            SurfaceCard(
              padding: const EdgeInsets.symmetric(
                  vertical: AppInsets.s, horizontal: AppInsets.s),
              child: Column(
                children: [
                  for (final (id, label) in slots)
                    SwitchListTile(
                      value: settings.prayerNotifs.contains(id),
                      onChanged: (v) => controller.togglePrayerNotif(id, v),
                      title: Text(label,
                          style:
                              AppStyles.body(context, 13, w: FontWeight.w500)),
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppInsets.m),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppInsets.xl),

          // ── 4. Pre-reminders ──────────────────────────────────────
          SectionLabel(s.preRemindersLabel),
          _disabledUnlessOn(
            on,
            SurfaceCard(
              padding: const EdgeInsets.symmetric(
                  vertical: AppInsets.s, horizontal: AppInsets.s),
              child: Column(
                children: [
                  SwitchListTile(
                    value: settings.pre15,
                    onChanged: (v) => controller.setPre15(v),
                    title: Text(s.pre15Label,
                        style: AppStyles.body(context, 13, w: FontWeight.w600)),
                    subtitle:
                        Text(s.pre15Desc, style: AppStyles.muted(context, 11)),
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppInsets.m),
                  ),
                  SwitchListTile(
                    value: settings.pre30,
                    onChanged: (v) => controller.setPre30(v),
                    title: Text(s.pre30Label,
                        style: AppStyles.body(context, 13, w: FontWeight.w600)),
                    subtitle:
                        Text(s.pre30Desc, style: AppStyles.muted(context, 11)),
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppInsets.m),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppInsets.xl),

          // ── 5. Notification style ─────────────────────────────────
          SectionLabel(s.notifStyleLabel),
          _disabledUnlessOn(
            on,
            SurfaceCard(
              padding: const EdgeInsets.symmetric(vertical: AppInsets.s),
              child: RadioGroup<NotifStyle>(
                groupValue: settings.notifStyle,
                onChanged: (v) {
                  if (v != null) controller.setNotifStyle(v);
                },
                child: Column(
                  children: [
                    RadioListTile<NotifStyle>(
                      value: NotifStyle.soundAndVibrate,
                      title: Text(s.notifStyleSound,
                          style: AppStyles.body(context, 13, w: FontWeight.w600)),
                      subtitle: Text(s.notifStyleSoundDesc,
                          style: AppStyles.muted(context, 11)),
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppInsets.m),
                    ),
                    RadioListTile<NotifStyle>(
                      value: NotifStyle.vibrateOnly,
                      title: Text(s.notifStyleVibrate,
                          style: AppStyles.body(context, 13, w: FontWeight.w600)),
                      subtitle: Text(s.notifStyleVibrateDesc,
                          style: AppStyles.muted(context, 11)),
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppInsets.m),
                    ),
                    RadioListTile<NotifStyle>(
                      value: NotifStyle.silent,
                      title: Text(s.notifStyleSilent,
                          style: AppStyles.body(context, 13, w: FontWeight.w600)),
                      subtitle: Text(s.notifStyleSilentDesc,
                          style: AppStyles.muted(context, 11)),
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppInsets.m),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppInsets.xl),

          _disabledUnlessOn(on, const AdhanSection()),
          const SizedBox(height: AppInsets.xl),

          // ── 6. Tests ──────────────────────────────────────────────
          SectionLabel(s.notifSectionTests),
          _disabledUnlessOn(
            on,
            SurfaceCard(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppInsets.l, vertical: AppInsets.s),
              child: Column(
                children: [
                  ListTile(
                    leading: KiraIcon(KiraIcons.timer,
                        color: kira.accentGold, size: 22),
                    title: Text(s.scheduledTestLabel,
                        style: AppStyles.body(context, 13, w: FontWeight.w600)),
                    subtitle: Text(s.scheduledTestDesc,
                        style: AppStyles.muted(context, 11, h: 1.4)),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    onTap: () => _testScheduled(s, settings.notifStyle),
                  ),
                  Divider(height: 1, indent: 40, color: scheme.outlineVariant),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: KiraIcon(KiraIcons.speaker,
                        color: kira.accentGold, size: 22),
                    title: Text(s.soundTestLabel,
                        style: AppStyles.body(context, 13, w: FontWeight.w500)),
                    dense: true,
                    onTap: () => service.testSound(
                        title: s.testNotifTitle, body: s.testNotifBody),
                  ),
                  Divider(height: 1, indent: 40, color: scheme.outlineVariant),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: KiraIcon(KiraIcons.vibrate,
                        color: kira.accentGold, size: 22),
                    title: Text(s.vibrationTestLabel,
                        style: AppStyles.body(context, 13, w: FontWeight.w500)),
                    dense: true,
                    onTap: () => service.testVibration(
                        title: s.testNotifTitle, body: s.testVibrationBody),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Wraps a section so it dims and freezes while the master switch is off.
  Widget _disabledUnlessOn(bool on, Widget child) {
    return AbsorbPointer(
      absorbing: !on,
      child: Opacity(opacity: on ? 1 : 0.45, child: child),
    );
  }
}

/// One permission row: icon + label + live status chip + fix action.
class _PermRow extends StatelessWidget {
  const _PermRow({
    required this.icon,
    required this.label,
    required this.status,
    required this.onTap,
  });

  final String icon;
  final String label;
  final bool? status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;

    final granted = status == true;
    final chipColor = status == null
        ? scheme.surfaceContainerHighest
        : (granted ? kira.success.withValues(alpha: 0.16) : scheme.errorContainer);
    final chipText = status == null
        ? '…'
        : (granted ? s.notifPermGranted : s.notifPermDenied);
    final chipFg = status == null
        ? scheme.onSurfaceVariant
        : (granted ? kira.success : scheme.onErrorContainer);

    return ListTile(
      leading: KiraIcon(icon, color: kira.accentGold, size: 22),
      title: Text(label, style: AppStyles.body(context, 13, w: FontWeight.w600)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: chipColor,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(
                color: granted
                    ? kira.success.withValues(alpha: 0.4)
                    : scheme.error.withValues(alpha: 0.35),
                width: 0.8,
              ),
            ),
            child: Text(
              chipText,
              style: AppStyles.body(context, 11, w: FontWeight.w700)
                  .copyWith(color: chipFg),
            ),
          ),
          const SizedBox(width: 4),
          KiraIcon(KiraIcons.next, size: 14, color: scheme.onSurfaceVariant),
        ],
      ),
      onTap: onTap,
      dense: true,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: AppInsets.m),
    );
  }
}
