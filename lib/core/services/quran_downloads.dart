import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'audio_service.dart';

/// Downloaded surahs of one reciter and what is being downloaded.
@immutable
class DownloadsState {
  const DownloadsState({
    this.sizes = const {},
    this.waiting = const [],
    this.progress = 0,
    this.failed = false,
  });

  /// Surah → bytes on the phone.
  final Map<int, int> sizes;

  /// The first one is on its way.
  final List<int> waiting;
  final double progress;
  final bool failed;

  int get bytes => sizes.values.fold(0, (a, b) => a + b);

  DownloadsState copyWith(
          {Map<int, int>? sizes, List<int>? waiting, double? progress, bool? failed}) =>
      DownloadsState(
        sizes: sizes ?? this.sizes,
        waiting: waiting ?? this.waiting,
        progress: progress ?? this.progress,
        failed: failed ?? this.failed,
      );
}

/// Surahs kept on the phone: played without internet.
class QuranDownloads extends FamilyNotifier<DownloadsState, Reciter> {
  bool _running = false;

  static Future<File> fileOf(Reciter r, int surah) async => File(
      '${(await getApplicationSupportDirectory()).path}/quran/${r.slug}/${surah.toString().padLeft(3, '0')}.mp3');

  @override
  DownloadsState build(Reciter arg) {
    ref.keepAlive();
    unawaited(_scan());
    return const DownloadsState();
  }

  Future<void> _scan() async {
    try {
      final dir = (await fileOf(arg, 1)).parent;
      final sizes = <int, int>{};
      if (await dir.exists()) {
        await for (final f in dir.list()) {
          final n = int.tryParse(f.uri.pathSegments.last.replaceAll('.mp3', ''));
          if (f is File && n != null) sizes[n] = await f.length();
        }
      }
      state = state.copyWith(sizes: {...sizes, ...state.sizes});
    } catch (_) {} // no such folder in tests
  }

  void add(Iterable<int> surahs) {
    final more = surahs.where((n) => !state.sizes.containsKey(n) && !state.waiting.contains(n));
    state = state.copyWith(waiting: [...state.waiting, ...more], failed: false);
    if (!_running) unawaited(_run());
  }

  void stop() => state = state.copyWith(waiting: const [], progress: 0);

  Future<void> deleteAll() async {
    stop();
    try {
      final dir = (await fileOf(arg, 1)).parent;
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {}
    state = state.copyWith(sizes: const {});
  }

  Future<void> _run() async {
    _running = true;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      while (state.waiting.isNotEmpty) {
        final surah = state.waiting.first;
        final size = await _get(client, surah);
        if (size == null) continue; // stopped by the user
        state = state.copyWith(
          sizes: {...state.sizes, surah: size},
          waiting: [for (final n in state.waiting) if (n != surah) n],
          progress: 0,
        );
      }
    } catch (e) {
      debugPrint('KIRAA downloads: $e');
      state = state.copyWith(waiting: const [], progress: 0, failed: true);
    } finally {
      client.close(force: true);
      _running = false;
    }
  }

  /// Null when it was stopped. A half file never gets the real name.
  Future<int?> _get(HttpClient client, int surah) async {
    final file = await fileOf(arg, surah);
    await file.parent.create(recursive: true);
    final part = File('${file.path}.part');
    final response = await (await client.getUrl(Uri.parse(arg.urlFor(surah)))).close();
    if (response.statusCode != 200) throw HttpException('status ${response.statusCode}');
    final out = part.openWrite();
    var got = 0, shown = 0.0;
    try {
      await for (final bytes in response.timeout(const Duration(seconds: 30))) {
        if (!state.waiting.contains(surah)) return null;
        out.add(bytes);
        got += bytes.length;
        final p = response.contentLength > 0 ? got / response.contentLength : 0.0;
        if (p - shown >= 0.01) {
          shown = p;
          await out.flush();
          state = state.copyWith(progress: p);
        }
      }
    } finally {
      await out.close();
    }
    if (response.contentLength > 0 && got != response.contentLength) {
      throw const HttpException('incomplete');
    }
    await part.rename(file.path);
    return got;
  }
}

final downloadsProvider =
    NotifierProvider.family<QuranDownloads, DownloadsState, Reciter>(QuranDownloads.new);
