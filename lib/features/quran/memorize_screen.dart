import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../core/providers/audio_providers.dart';
import '../../core/providers/quran_providers.dart';
import '../../shared/widgets/ayah.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

/// Learning by heart: every verse is repeated, with a pause to say it aloud.
class MemorizeScreen extends ConsumerStatefulWidget {
  const MemorizeScreen({super.key, required this.surah, this.from = 1});
  final int surah;
  final int from;

  @override
  ConsumerState<MemorizeScreen> createState() => _MemorizeScreenState();
}

class _MemorizeScreenState extends ConsumerState<MemorizeScreen> {
  AudioPlayer? _player;
  late var _surah = widget.surah;
  late var _from = widget.from;
  late var _to = widget.from + 4;
  var _times = 3;
  var _pause = true;
  var _loop = false;

  /// Grows with every start and stop: an older run sees that it is over.
  var _run = 0;
  var _playing = false;
  var _verse = 0;
  var _repeat = 0;
  var _failed = false;

  @override
  void dispose() {
    _run++;
    _player?.dispose();
    super.dispose();
  }

  void _stop() {
    _run++;
    _player?.stop();
    if (mounted) setState(() => _playing = false);
  }

  Future<File> _file(HttpClient client, Reciter r, int surah, int verse) async {
    final dir = '${(await getApplicationSupportDirectory()).path}/quran/verses/${r.verses}';
    final file = File('$dir/${surah}_$verse.mp3');
    if (await file.exists()) return file;
    await file.parent.create(recursive: true);
    final response = await (await client.getUrl(Uri.parse(r.verseUrl(surah, verse)))).close();
    if (response.statusCode != 200) throw HttpException('status ${response.statusCode}');
    final part = File('${file.path}.part');
    await response.timeout(const Duration(seconds: 20)).pipe(part.openWrite());
    return part.rename(file.path);
  }

  Future<void> _start(int first, int last) async {
    final run = ++_run;
    unawaited(ref.read(audioProvider.notifier).pause());
    setState(() {
      _playing = true;
      _failed = false;
      _verse = first;
      _repeat = 1;
    });
    final reciter = ref.read(audioProvider).reciter;
    final surah = _surah;
    final player = _player ??= AudioPlayer();
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    bool over() => !mounted || run != _run;
    try {
      do {
        for (var v = first; v <= last; v++) {
          final file = await _file(client, reciter, surah, v);
          for (var i = 1; i <= _times; i++) {
            if (over()) return;
            setState(() {
              _verse = v;
              _repeat = i;
            });
            final length = await player.setFilePath(file.path) ?? Duration.zero;
            if (over()) return;
            await player.play(); // until the end of the verse
            await player.pause();
            if (over()) return;
            await Future<void>.delayed(
                _pause ? length + const Duration(seconds: 1) : const Duration(milliseconds: 500));
          }
        }
      } while (_loop && !over());
      if (!over()) setState(() => _playing = false);
    } catch (e) {
      debugPrint('KIRAA memorize: $e');
      if (!over()) {
        setState(() {
          _playing = false;
          _failed = true;
        });
      }
    } finally {
      client.close(force: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final kira = context.kira;
    final surahs = ref.watch(surahsProvider).valueOrNull;
    if (surahs == null) return KiraScaffold(appBar: KiraAppBar(title: s.memorizeTitle));
    final su = surahs[_surah - 1];
    final from = _from.clamp(1, su.verseCount);
    final to = _to.clamp(from, su.verseCount);

    Widget number(String label, int value, int min, int max, ValueChanged<int> set) => Expanded(
          child: Column(children: [
            Text(label, style: AppStyles.muted(context, 12.5)),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconButton(
                onPressed: value > min ? () => set(value - 1) : null,
                icon: KiraIcon(KiraIcons.minus, size: 20, color: kira.accentGold),
              ),
              Flexible(

                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('$value', style: AppStyles.display(context, 22))),
              ),
              IconButton(
                onPressed: value < max ? () => set(value + 1) : null,
                icon: KiraIcon(KiraIcons.plus, size: 20, color: kira.accentGold),
              ),
            ]),
          ]),
        );
    void change(VoidCallback f) {
      if (_playing) _stop();
      setState(f);
    }

    return KiraScaffold(
      appBar: KiraAppBar(title: s.memorizeTitle),
      body: Column(children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
                AppInsets.xxl, AppInsets.m, AppInsets.xxl, AppInsets.l),
            children: [
              SurfaceCard(
                padding: const EdgeInsets.all(AppInsets.m),
                child: Column(children: [
                  DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      isExpanded: true,
                      value: _surah,
                      menuMaxHeight: 440,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      style: AppStyles.body(context, 16, w: FontWeight.w700),
                      items: [
                        for (final x in surahs)
                          DropdownMenuItem(
                              value: x.number, child: Text('${x.number}. ${x.title(s.localeName)}')),
                      ],
                      onChanged: (v) => change(() {
                        _surah = v ?? _surah;
                        _from = 1;
                        _to = 5;
                      }),
                    ),
                  ),
                  const Divider(height: 18),
                  Row(children: [
                    number(s.memorizeFrom, from, 1, su.verseCount,
                        (v) => change(() {
                              _from = v;
                              if (_to < v) _to = v;
                            })),
                    number(s.memorizeTo, to, from, su.verseCount, (v) => change(() => _to = v)),
                  ]),
                  const Divider(height: 18),
                  Text(s.memorizeTimes, style: AppStyles.muted(context, 12.5)),
                  const SizedBox(height: 8),
                  ChoiceBar<int>(
                    values: const {1: '1', 3: '3', 5: '5', 10: '10', 20: '20'},
                    selected: _times,
                    onChanged: (v) => setState(() => _times = v),
                  ),
                  SwitchListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    title: Text(s.memorizePause, style: AppStyles.body(context, 13.5)),
                    value: _pause,
                    onChanged: (v) => setState(() => _pause = v),
                  ),
                  SwitchListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    title: Text(s.memorizeLoop, style: AppStyles.body(context, 13.5)),
                    value: _loop,
                    onChanged: (v) => setState(() => _loop = v),
                  ),
                ]),
              ),
              const SizedBox(height: AppInsets.l),
              if (_playing)
                SurfaceCard(
                  color: kira.accentGold.withValues(alpha: .14),
                  padding: const EdgeInsets.all(AppInsets.l),
                  child: AyahText(surah: su, verse: _verse, size: 28, centered: true),
                )
              else
                for (var v = from; v <= to && v < from + 30; v++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SurfaceCard(
                      onTap: () => _start(v, v),
                      padding: const EdgeInsets.all(AppInsets.l),
                      child: AyahText(surah: su, verse: v, size: 25, verseMark: ' ﴿$v﴾'),
                    ),
                  ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppInsets.xxl, 6, AppInsets.xxl, AppInsets.m),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (_playing || _failed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                      _failed ? s.downloadFailed : s.memorizeProgress(_repeat, _times, _verse),
                      textAlign: TextAlign.center,
                      style: AppStyles.gold(context, 14)),
                ),
              GoldButton(
                expanded: true,
                label: _playing ? s.downloadStop : s.memorizeTitle,
                icon: _playing ? KiraIcons.stop : KiraIcons.play,
                onTap: _playing ? _stop : () => _start(from, to),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
