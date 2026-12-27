import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

import '../constants/assets.dart';

/// What the buttons of the notification, the lock screen and the headset do.
abstract interface class QuranAudioCommands {
  Future<void> resume();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> nextSurah();
  Future<void> previousSurah();
}

/// The Android media player in the notification shade and on the lock screen.
class QuranAudioHandler extends BaseAudioHandler with SeekHandler {
  QuranAudioHandler(this._commands);

  final QuranAudioCommands _commands;

  static Future<QuranAudioHandler?>? _starting;

  /// Null where there is no such service: playback works without it.
  static Future<QuranAudioHandler?> start(QuranAudioCommands commands) =>
      _starting ??= () async {
        try {
          return await AudioService.init(
            builder: () => QuranAudioHandler(commands),
            config: const AudioServiceConfig(
              androidNotificationChannelId: 'app.kira.audio',
              androidNotificationChannelName: 'KIRAA Quran',
              androidNotificationIcon: 'drawable/ic_stat_kiraa',
              androidNotificationOngoing: true,
              androidStopForegroundOnPause: true,
              notificationColor: Color(0xFF0D332F),
            ),
          ).timeout(const Duration(seconds: 4));
        } catch (e) {
          debugPrint('KIRAA player: no media notification ($e)');
          return null;
        }
      }();

  static Future<Uri?>? _cover;

  /// The service needs a file it can open itself.
  static Future<Uri?> _coverUri() => _cover ??= () async {
        try {
          final file = File('${(await getApplicationSupportDirectory()).path}/player_cover.jpg');
          if (!file.existsSync()) {
            final bytes = await rootBundle.load(AppAssets.playerCover);
            await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
          }
          return file.uri;
        } catch (_) {
          return null;
        }
      }();

  Future<void> show({required int surah, required String title, required String reciter}) async {
    mediaItem.add(MediaItem(
      id: 'surah-$surah',
      title: title,
      artist: reciter,
      album: 'KIRAA',
      artUri: await _coverUri(),
    ));
  }

  void showDuration(Duration duration) {
    final item = mediaItem.value;
    if (item != null && item.duration != duration) {
      mediaItem.add(item.copyWith(duration: duration));
    }
  }

  void showState(AudioPlayer p, {required bool first, required bool last}) {
    final controls = [
      if (!first) MediaControl.skipToPrevious,
      p.playing ? MediaControl.pause : MediaControl.play,
      if (!last) MediaControl.skipToNext,
    ];
    playbackState.add(PlaybackState(
      controls: controls,
      systemActions: const {MediaAction.seek, MediaAction.playPause, MediaAction.stop},
      androidCompactActionIndices: [for (var i = 0; i < controls.length; i++) i],
      processingState: switch (p.processingState) {
        ProcessingState.idle => AudioProcessingState.idle,
        ProcessingState.loading => AudioProcessingState.loading,
        ProcessingState.buffering => AudioProcessingState.buffering,
        ProcessingState.ready => AudioProcessingState.ready,
        ProcessingState.completed => AudioProcessingState.completed,
      },
      playing: p.playing,
      updatePosition: p.position,
      bufferedPosition: p.bufferedPosition,
      speed: p.speed,
    ));
  }

  @override
  Future<void> play() => _commands.resume();
  @override
  Future<void> pause() => _commands.pause();
  @override
  Future<void> seek(Duration position) => _commands.seek(position);
  @override
  Future<void> skipToNext() => _commands.nextSurah();
  @override
  Future<void> skipToPrevious() => _commands.previousSurah();

  @override
  Future<void> stop() async {
    await _commands.stop();
    await super.stop();
  }
}
