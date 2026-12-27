import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../providers/quran_providers.dart';
import 'quran_audio_handler.dart';
import 'quran_downloads.dart';

/// Reciters with verified, freely-streamable sources (quranicaudio.com CDN).
enum Reciter {
  alafasy('Mishary Rashid Alafasy', 'mishaari_raashid_al_3afaasee', 'Alafasy_128kbps'),
  sudais('Abdurrahman As-Sudais', 'abdurrahmaan_as-sudays', 'Abdurrahmaan_As-Sudais_192kbps'),
  shaatri('Abu Bakr Ash-Shaatri', 'abu_bakr_ash-shaatree', 'Abu_Bakr_Ash-Shaatree_128kbps');

  const Reciter(this.displayName, this.slug, this.verses);
  final String displayName;
  final String slug;

  /// Folder of the single verses at everyayah.com.
  final String verses;

  String verseUrl(int surah, int verse) =>
      'https://everyayah.com/data/$verses/${surah.toString().padLeft(3, '0')}${verse.toString().padLeft(3, '0')}.mp3';

  /// Direct MP3 URL for a surah (1..114).
  String urlFor(int surah) =>
      'https://download.quranicaudio.com/quran/$slug/${surah.toString().padLeft(3, '0')}.mp3';
}

/// What comes after a surah.
enum PlayMode { stop, next, repeat }

enum AudioStatus { idle, loading, buffering, playing, paused, completed, error }

/// Why playback failed — each maps to a distinct, actionable UI message.
enum AudioErrorKind { network, server, format, notFound, unknown }

@immutable
class AudioState {
  const AudioState({
    this.reciter = Reciter.alafasy,
    this.surah = 1,
    this.status = AudioStatus.idle,
    this.position = Duration.zero,
    this.duration,
    this.speed = 1.0,
    this.mode = PlayMode.stop,
    this.sleepAt,
    this.error,
  });

  final Reciter reciter;
  final int surah;
  final AudioStatus status;
  final Duration position;
  final Duration? duration;
  final double speed;
  final PlayMode mode;

  /// When the sleep timer pauses the recitation.
  final DateTime? sleepAt;
  final AudioErrorKind? error;

  AudioState copyWith({
    Reciter? reciter,
    int? surah,
    AudioStatus? status,
    Duration? position,
    Duration? duration,
    bool clearDuration = false,
    double? speed,
    PlayMode? mode,
    DateTime? sleepAt,
    bool clearSleep = false,
    AudioErrorKind? error,
  }) {
    return AudioState(
      reciter: reciter ?? this.reciter,
      surah: surah ?? this.surah,
      status: status ?? this.status,
      position: position ?? this.position,
      duration: clearDuration ? null : (duration ?? this.duration),
      speed: speed ?? this.speed,
      mode: mode ?? this.mode,
      sleepAt: clearSleep ? null : (sleepAt ?? this.sleepAt),
      error: error,
    );
  }
}

/// Riverpod controller owning the single [AudioPlayer].
/// Handles: loading, buffering, playing/paused/completed/error states,
/// seek, speed, next/previous surah, retry with error classification.
class AudioController extends Notifier<AudioState> implements QuranAudioCommands {
  AudioPlayer? _player;
  QuranAudioHandler? _shade;
  bool _sessionConfigured = false;

  AudioPlayer get player {
    final existing = _player;
    if (existing != null) return existing;
    final p = AudioPlayer();
    _player = p;

    p.playerStateStream.listen((s) {
      if (state.status == AudioStatus.error) return;
      final processing = s.processingState;
      switch (processing) {
        case ProcessingState.loading:
          state = state.copyWith(status: AudioStatus.loading);
        case ProcessingState.buffering:
          state = state.copyWith(status: AudioStatus.buffering);
        case ProcessingState.ready:
          state = state.copyWith(status: s.playing ? AudioStatus.playing : AudioStatus.paused);
        case ProcessingState.completed:
          if (state.status == AudioStatus.completed) return;
          state = state.copyWith(status: AudioStatus.completed, position: state.duration ?? state.position);
          if (s.playing) unawaited(_afterSurah());
        case ProcessingState.idle:
          state = state.copyWith(status: AudioStatus.idle);
      }
    });

    p.positionStream.listen((pos) {
      if (state.status == AudioStatus.playing ||
          state.status == AudioStatus.buffering ||
          state.status == AudioStatus.paused) {
        state = state.copyWith(position: pos);
      }
    });

    p.durationStream.listen((d) {
      if (d == null) return;
      state = state.copyWith(duration: d);
      _shade?.showDuration(d);
    });

    p.errorStream.listen((error) {
      state = state.copyWith(status: AudioStatus.error, error: _classify(error));
    });

    // What the media notification shows. It moves the position by itself.
    p.playbackEventStream.listen((_) => _publish(), onError: (Object _) => _publish());
    p.playingStream.listen((_) => _publish());

    ref.onDispose(p.dispose);
    return p;
  }

  Future<void> _afterSurah() async {
    if (state.mode == PlayMode.stop) return;
    final surah = state.surah + (state.mode == PlayMode.next ? 1 : 0);
    if (surah <= 114) await playSurah(surah: surah);
  }

  void setMode(PlayMode mode) => state = state.copyWith(mode: mode);

  Timer? _sleep;

  /// Pauses the recitation after [time]; null switches the timer off.
  void setSleep(Duration? time) {
    _sleep?.cancel();
    _sleep = null;
    if (time == null) {
      state = state.copyWith(clearSleep: true);
      return;
    }
    state = state.copyWith(sleepAt: DateTime.now().add(time));
    _sleep = Timer(time, () async {
      final p = _player;
      // Fades out instead of breaking off.
      for (var v = 9; v >= 0 && p != null && p.playing; v--) {
        await p.setVolume(v / 10);
        await Future<void>.delayed(const Duration(milliseconds: 400));
      }
      await pause();
      await p?.setVolume(1);
      state = state.copyWith(clearSleep: true);
    });
  }

  void _publish() {
    final p = _player;
    if (p != null) _shade?.showState(p, first: state.surah <= 1, last: state.surah >= 114);
  }

  Future<void> _showInShade(int surah, Reciter reciter) async {
    _shade ??= await QuranAudioHandler.start(this);
    var title = '$surah';
    try {
      final su = (await ref.read(surahsProvider.future))[surah - 1];
      title = '${su.nameTranslit} · ${su.nameAr}';
    } catch (_) {}
    if (state.surah != surah) return; // skipped on meanwhile
    await _shade?.show(surah: surah, title: title, reciter: reciter.displayName);
  }

  @override
  AudioState build() {
    ref.keepAlive();
    ref.onDispose(() => _sleep?.cancel());
    return const AudioState();
  }

  AudioErrorKind _classify(PlayerException e) {
    final msg = (e.message ?? '').toLowerCase();
    if (msg.contains('404') || msg.contains('not found')) return AudioErrorKind.notFound;
    if (msg.contains('decoder') || msg.contains('format') || e.code == 2) return AudioErrorKind.format;
    if (msg.contains('connect') ||
        msg.contains('network') ||
        msg.contains('timeout') ||
        msg.contains('timed out') ||
        msg.contains('unreachable') ||
        msg.contains('resolve')) {
      return AudioErrorKind.network;
    }
    if (msg.contains('http') && e.code == 1) return AudioErrorKind.server;
    return AudioErrorKind.unknown;
  }

  Future<void> _configureSession() async {
    if (_sessionConfigured) return;
    _sessionConfigured = true;
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    } catch (_) {
      // audio focus is best-effort; playback still works without it
    }
  }

  /// Loads [surah] for [reciter] and starts playback from the beginning.
  Future<void> playSurah({required int surah, Reciter? reciter}) async {
    final r = reciter ?? state.reciter;
    state = AudioState(
      reciter: r,
      surah: surah,
      status: AudioStatus.loading,
      speed: state.speed,
      mode: state.mode,
      sleepAt: state.sleepAt,
    );
    await _configureSession();
    await _showInShade(surah, r);
    if (state.surah != surah || state.reciter != r) return; // skipped on meanwhile
    try {
      final length = await _open(r, surah);
      if (length != null) _shade?.showDuration(length);
      await player.play();
    } on PlayerInterruptedException {
      // Another surah was asked for before this one had loaded.
    } on PlayerException catch (e) {
      state = state.copyWith(status: AudioStatus.error, error: _classify(e));
    } catch (e) {
      state = state.copyWith(status: AudioStatus.error, error: AudioErrorKind.unknown);
    }
  }

  /// The downloaded surah, else the one on the internet.
  Future<Duration?> _open(Reciter r, int surah) async {
    try {
      final file = await QuranDownloads.fileOf(r, surah);
      if (await file.exists()) return await player.setFilePath(file.path);
    } on PlayerInterruptedException {
      rethrow;
    } catch (_) {} // unreadable: the internet still has it
    return player.setUrl(r.urlFor(surah));
  }

  /// The notification was swiped away.
  @override
  Future<void> stop() async {
    try {
      await player.stop();
    } catch (_) {}
  }

  @override
  Future<void> pause() async {
    try {
      await player.pause();
    } catch (_) {}
  }

  @override
  Future<void> resume() async {
    if (_player == null || player.processingState == ProcessingState.idle) {
      return playSurah(surah: state.surah, reciter: state.reciter);
    }
    await _configureSession();
    try {
      await player.play();
    } on PlayerException catch (e) {
      state = state.copyWith(status: AudioStatus.error, error: _classify(e));
    }
  }

  @override
  Future<void> seek(Duration position) async {
    try {
      await player.seek(position);
      state = state.copyWith(position: position);
    } catch (_) {}
  }

  Future<void> setSpeed(double speed) async {
    try {
      await player.setSpeed(speed);
      state = state.copyWith(speed: speed);
    } catch (_) {}
  }

  /// Retry the current (failed) track.
  Future<void> retry() async {
    await playSurah(surah: state.surah, reciter: state.reciter);
  }

  @override
  Future<void> nextSurah() async {
    if (state.surah >= 114) return;
    await playSurah(surah: state.surah + 1, reciter: state.reciter);
  }

  @override
  Future<void> previousSurah() async {
    if (state.surah <= 1) return;
    await playSurah(surah: state.surah - 1, reciter: state.reciter);
  }

  /// Switch reciter, restarting the current surah with the new source.
  Future<void> changeReciter(Reciter r) async {
    if (r == state.reciter) return;
    await playSurah(surah: state.surah, reciter: r);
  }
}
