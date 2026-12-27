import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../core/providers/settings_provider.dart';
import '../../shared/widgets/dark_tiles.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

typedef Mosque = ({String? name, String? address, LatLng at, double meters});

/// Mosques of OpenStreetMap around the place of the user, the nearest first.
/// Only the place rounded to about a kilometre leaves the phone.
final mosquesProvider = FutureProvider.autoDispose<List<Mosque>>((ref) async {
  final loc = ref.watch(settingsProvider.select((s) => s.location));
  if (loc == null) return const [];
  final here = LatLng(loc.lat, loc.lng);
  final around = '${loc.lat.toStringAsFixed(2)},${loc.lng.toStringAsFixed(2)}';
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  ref.onDispose(() => client.close(force: true));
  for (final radius in [7000, 30000]) {
    final request = await client.postUrl(Uri.https('overpass-api.de', '/api/interpreter'));
    request.headers.contentType = ContentType('application', 'x-www-form-urlencoded');
    request.headers.set(HttpHeaders.userAgentHeader, 'app.kira');
    request.write('data=${Uri.encodeQueryComponent('[out:json][timeout:25];'
        'nwr["amenity"="place_of_worship"]["religion"="muslim"](around:$radius,$around);'
        'out center tags 150;')}');
    final response = await request.close().timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) throw HttpException('status ${response.statusCode}');
    final body = await utf8.decodeStream(response).timeout(const Duration(seconds: 30));
    final found = <Mosque>[];
    for (final e in ((jsonDecode(body) as Map)['elements'] as List).cast<Map<String, dynamic>>()) {
      final p = (e['center'] ?? e) as Map<String, dynamic>;
      if (p['lat'] == null) continue;
      final tags = (e['tags'] as Map?) ?? const {};
      final at = LatLng((p['lat'] as num).toDouble(), (p['lon'] as num).toDouble());
      final street = [tags['addr:housenumber'], tags['addr:street']].nonNulls.join(' ');
      found.add((
        name: tags['name'] as String?,
        address: [street, tags['addr:city']].nonNulls.where((x) => '$x'.isNotEmpty).join(', '),
        at: at,
        meters: const Distance().as(LengthUnit.Meter, here, at),
      ));
    }
    if (found.isNotEmpty || radius > 7000) {
      return found..sort((a, b) => a.meters.compareTo(b.meters));
    }
  }
  return const [];
});

class MosquesScreen extends ConsumerStatefulWidget {
  const MosquesScreen({super.key});

  @override
  ConsumerState<MosquesScreen> createState() => _MosquesScreenState();
}

class _MosquesScreenState extends ConsumerState<MosquesScreen> {
  final _map = MapController();
  LatLng? _picked;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  void _show(LatLng at) {
    setState(() => _picked = at);
    _map.move(at, 16);
  }

  Future<void> _route(Mosque m) => launchUrl(
        Uri.https('www.google.com', '/maps/dir/',
            {'api': '1', 'destination': '${m.at.latitude},${m.at.longitude}'}),
        mode: LaunchMode.externalApplication,
      );

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final kira = context.kira;
    final loc = ref.watch(settingsProvider.select((x) => x.location));
    final found = ref.watch(mosquesProvider);
    if (loc == null) {
      return KiraScaffold(
        appBar: KiraAppBar(title: s.mosquesTitle),
        body: Center(child: Text(s.mosquesNone, style: AppStyles.muted(context, 14))),
      );
    }
    final here = LatLng(loc.lat, loc.lng);
    final list = found.valueOrNull ?? const <Mosque>[];
    // Frames the nearest ones when they arrive.
    ref.listen(mosquesProvider, (_, next) {
      final near = next.valueOrNull;
      if (near == null || near.isEmpty) return;
      _map.fitCamera(CameraFit.coordinates(
        coordinates: [here, for (final m in near.take(4)) m.at],
        padding: const EdgeInsets.all(44),
        maxZoom: 15.5,
      ));
    });

    Widget pin(LatLng at) {
      final on = at == _picked;
      return GestureDetector(
        onTap: () => _show(at),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on ? kira.accentGold : const Color(0xFF0D332F),
            border: Border.all(color: on ? Colors.white : const Color(0xFFD9B77A), width: 2),
          ),
          padding: const EdgeInsets.all(6),
          child: KiraIcon(KiraIcons.mosque,
              color: on ? const Color(0xFF0A2622) : const Color(0xFFD9B77A)),
        ),
      );
    }

    return KiraScaffold(
      appBar: KiraAppBar(title: s.mosquesTitle),
      body: Column(children: [
        Expanded(
          flex: 5,
          child: FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: here,
              initialZoom: 13,
              minZoom: 3,
              maxZoom: 18,
              interactionOptions:
                  const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'app.kira',
                tileBuilder: Theme.of(context).brightness == Brightness.dark ? darkTiles : null,
              ),
              MarkerLayer(markers: [
                Marker(
                  point: here,
                  width: 22,
                  height: 22,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF3B82F6),
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                  ),
                ),
                for (final m in list.reversed) // the nearest on top
                  Marker(point: m.at, width: 38, height: 38, child: pin(m.at)),
              ]),
            ],
          ),
        ),
        Expanded(
          flex: 6,
          child: found.when(
            loading: () => Center(child: CircularProgressIndicator(color: kira.accentGold)),
            error: (_, _) => ErrorPanel(
              title: s.errorGenericTitle,
              body: s.mosquesError,
              retryLabel: s.retry,
              onRetry: () => ref.invalidate(mosquesProvider),
            ),
            data: (list) => ListView(
              padding: const EdgeInsets.fromLTRB(
                  AppInsets.l, AppInsets.l, AppInsets.l, AppInsets.xxxl),
              children: [
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppInsets.xxl),
                    child: Text(s.mosquesNone,
                        textAlign: TextAlign.center, style: AppStyles.muted(context, 14)),
                  ),
                for (final m in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SurfaceCard(
                      onTap: () => _show(m.at),
                      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(m.name ?? s.mosqueUnnamed,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppStyles.body(context, 14.5,
                                    w: FontWeight.w700,
                                    color: m.at == _picked ? kira.accentGold : null)),
                            const SizedBox(height: 3),
                            Text(
                                [
                                  m.meters < 1000
                                      ? s.mShort((m.meters / 10).round() * 10)
                                      : s.kmShort((m.meters / 1000).toStringAsFixed(1)),
                                  if (m.address?.isNotEmpty ?? false) m.address!,
                                ].join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppStyles.muted(context, 12.5)),
                          ]),
                        ),
                        TextButton.icon(
                          onPressed: () => _route(m),
                          icon: KiraIcon(KiraIcons.route, size: 18, color: kira.accentGold),
                          label: Text(s.mosqueRoute, style: AppStyles.gold(context, 13)),
                        ),
                      ]),
                    ),
                  ),
                const SizedBox(height: 6),
                Text(s.mosquesPrivacy,
                    textAlign: TextAlign.center, style: AppStyles.muted(context, 11, h: 1.4)),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}
