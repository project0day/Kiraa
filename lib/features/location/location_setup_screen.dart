import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/constants/cities.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/app_models.dart';
import '../../core/providers/notification_scheduler.dart';
import '../../core/providers/place_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/location_service.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';

/// Location setup: GPS detection with precise outcomes, or manual city
/// selection (searchable). Chosen location persists and drives the whole
/// prayer pipeline (P3A).
class LocationSetupScreen extends ConsumerStatefulWidget {
  const LocationSetupScreen({super.key});

  @override
  ConsumerState<LocationSetupScreen> createState() => _LocationSetupScreenState();
}

class _LocationSetupScreenState extends ConsumerState<LocationSetupScreen> {
  bool _locating = false;
  String? _error;
  LocationData? _detected;
  LocationData? _selectedCity;

  Future<void> _detect() async {
    setState(() {
      _locating = true;
      _error = null;
    });
    final result = await LocationService().resolveCurrentLocation();
    if (!mounted) return;
    switch (result.outcome) {
      case LocationOutcome.granted:
        setState(() {
          _locating = false;
          _detected = result.location;
        });
        await _apply(result.location!);
      case LocationOutcome.serviceDisabled:
        setState(() {
          _locating = false;
          _error = S.of(context).locServiceOffBody;
        });
      case LocationOutcome.permissionDenied:
        setState(() {
          _locating = false;
          _error = S.of(context).locPermissionDeniedBody;
        });
      case LocationOutcome.error:
        setState(() {
          _locating = false;
          _error = S.of(context).errorGenericTitle;
        });
    }
  }

  Future<void> _apply(LocationData loc) async {
    await ref.read(settingsProvider.notifier).setLocation(loc);
    // Ensure notifications are requested after location is known.
    await ref.read(notificationSchedulerProvider.notifier).reschedule();
    if (!mounted) return;
    // First-run flow (nothing below this page) → enter the main flow;
    // "change location" opened from Settings → return to where the
    // user came from instead of dumping them on Home.
    if (Navigator.of(context).canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  void _openCityPicker() async {
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);

    final city = await showModalBottomSheet<LocationData>(
      context: context,
      isScrollControlled: true,
      backgroundColor: scheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _CityPickerSheet(locale: locale),
    );
    if (city != null) {
      await ref.read(recentPlacesProvider.notifier).add(city.copyWith(isAuto: false));
      if (!mounted) return;
      setState(() => _selectedCity = city);
      await _apply(city);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;

    return KiraScaffold(
      appBar: KiraAppBar(title: s.locTitle, showBack: Navigator.of(context).canPop()),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppInsets.xxl, vertical: AppInsets.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.locSubtitle,
              style: AppStyles.muted(context, 14, h: 1.6),
            ),
            const SizedBox(height: AppInsets.xxl),
            if (_detected != null) ...[
              SurfaceCard(
                child: Row(
                  children: [
                    KiraIcon(KiraIcons.pin, color: kira.accentGold, size: 26),
                    const SizedBox(width: AppInsets.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.locDetected,
                            style: AppStyles.gold(context, 11, w: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_detected!.label} · ${_detected!.tzName}',
                            style: AppStyles.body(context, 14, w: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppInsets.l),
            ],
            GoldButton(
              label: _locating ? s.locLocating : s.locAutoBtn,
              icon: _locating ? null : KiraIcons.crosshair,
              expanded: true,
              enabled: !_locating,
              onTap: _locating ? null : _detect,
            ),
            const SizedBox(height: AppInsets.s),
            Text(
              s.locAutoDesc,
              textAlign: TextAlign.center,
              style: AppStyles.muted(context, 12),
            ),
            const SizedBox(height: AppInsets.xxl),
            Row(
              children: [
                Expanded(child: Divider(color: scheme.outlineVariant)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppInsets.l),
                  child: Text(s.locOr, style: AppStyles.muted(context, 13, w: FontWeight.w600)),
                ),
                Expanded(child: Divider(color: scheme.outlineVariant)),
              ],
            ),
            const SizedBox(height: AppInsets.xxl),
            OutlinedButton.icon(
              onPressed: _openCityPicker,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: kira.cardBorder),
                foregroundColor: scheme.onSurface,
                backgroundColor: scheme.surfaceContainerHighest,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                textStyle: AppStyles.body(context, 15, w: FontWeight.w600),
              ),
              icon: const KiraIcon(KiraIcons.city, size: 20),
              label: Text(_selectedCity?.label ?? s.locManualBtn),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppInsets.xxl),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.locPermissionDeniedTitle,
                      style: AppStyles.body(context, 15, w: FontWeight.w600),
                    ),
                    const SizedBox(height: AppInsets.s),
                    Text(
                      _error!,
                      style: AppStyles.muted(context, 13, h: 1.55),
                    ),
                    const SizedBox(height: AppInsets.m),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: () => openAppSettings(),
                        child: Text(s.locOpenSettings),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Search over the whole catalogue; before anything is typed, the places
/// chosen lately and the large cities.
class _CityPickerSheet extends ConsumerStatefulWidget {
  const _CityPickerSheet({required this.locale});

  final Locale locale;

  @override
  ConsumerState<_CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends ConsumerState<_CityPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final catalog = ref.watch(placeCatalogProvider);
    final typed = _query.trim().isNotEmpty;

    Widget tile(LocationData place, String where) => ListTile(
      title: Text(place.labelFor(widget.locale)),
      subtitle: where.isEmpty ? null : Text(where, style: AppStyles.muted(context, 13)),
      onTap: () => Navigator.of(context).pop(place),
    );
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Text(text, style: AppStyles.gold(context, 13, w: FontWeight.w600)),
    );

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        Widget list() {
          if (!typed) {
            final recent = ref.watch(recentPlacesProvider);
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                if (recent.isNotEmpty) ...[
                  heading(s.locRecent),
                  for (final p in recent) tile(p, p.tzName.replaceAll('_', ' ')),
                ],
                heading(s.locPopular),
                for (final p in kCities) tile(p, p.tzName.replaceAll('_', ' ')),
              ],
            );
          }
          return catalog.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(child: Text(s.errorGenericTitle)),
            data: (all) {
              final found = all.search(_query);
              if (found.isEmpty) {
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppInsets.xxl),
                    child: Column(
                      children: [
                        KiraIcon(KiraIcons.city, size: 40, color: scheme.outlineVariant),
                        const SizedBox(height: AppInsets.m),
                        Text(
                          s.locNoCities,
                          textAlign: TextAlign.center,
                          style: AppStyles.muted(context, 14, h: 1.5),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: found.length,
                itemBuilder: (_, i) =>
                    tile(found[i].location, found[i].whereabouts(widget.locale)),
              );
            },
          );
        }

        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppInsets.xxl, AppInsets.l, AppInsets.m, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.locPickCityTitle,
                        style: AppStyles.display(context, 18, w: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                      icon: const KiraIcon(KiraIcons.close, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppInsets.xl),
                child: TextField(
                  textInputAction: TextInputAction.search,
                  autocorrect: false,
                  decoration: InputDecoration(
                    hintText: s.locSearchHint,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(12),
                      child: KiraIcon(KiraIcons.search, size: 20),
                    ),
                    helperText: catalog.valueOrNull == null
                        ? null
                        : s.locCitiesCount(catalog.requireValue.length),
                    isDense: true,
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Expanded(child: list()),
            ],
          ),
        );
      },
    );
  }
}
