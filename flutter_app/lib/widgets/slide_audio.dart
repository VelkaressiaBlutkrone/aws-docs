import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart' show rootBundle;

import '../data/audio_chapters.dart';
import '../data/audio_controller.dart';
import '../data/content_index.dart';
import '../data/lecture_playlist.dart';
import '../data/slide_lesson.dart';
import '../theme/app_theme.dart';
import 'slide_controls.dart';
import 'study_audio_player.dart';
import 'text.dart';

/// 문서 강의와 슬라이드의 재생 시계는 독립적이다. 장면 이동은 seek하지 않는다.
class SlideAudio extends StatefulWidget {
  const SlideAudio({
    super.key,
    required this.entry,
    required this.lesson,
    required this.playlist,
  });
  final ContentEntry entry;
  final SlideLesson lesson;
  final LecturePlaylist playlist;

  @override
  State<SlideAudio> createState() => _SlideAudioState();
}

class _SlideAudioState extends State<SlideAudio> {
  late final Future<double?> _fraction = _readChapter();

  Future<double?> _readChapter() async {
    final entry = widget.entry;
    try {
      final raw = await rootBundle.loadString(entry.lectureAudioMetaSrc);
      final meta = jsonDecode(raw) as Map<String, dynamic>;
      if (meta['docId'] != entry.taskId ||
          meta['reviewStatus'] != 'approved' ||
          entry.audioSha8 == null ||
          !(meta['audio']['sha256'] as String).startsWith(entry.audioSha8!)) {
        return null;
      }
      for (final ch in parseChapters(meta)) {
        if (ch.anchor == widget.lesson.anchor &&
            ch.fraction >= 0 &&
            ch.fraction < 1) {
          return ch.fraction;
        }
      }
    } catch (_) {
      // 메타를 확인할 수 없는 경우 문서 플레이어만 유지한다.
    }
    return null;
  }

  void _switch() {
    final entry = widget.entry;
    final tracks = approvedAudioEntries(entry.certCode);
    final i = tracks.indexWhere(widget.lesson.matches);
    if (i < 0) return;
    widget.playlist.setQueue(entry.certCode, tracks, startIndex: i);
    widget.playlist.select(i);
  }

  @override
  Widget build(BuildContext context) {
    final pl = widget.playlist;
    return ListenableBuilder(
      listenable: pl,
      builder: (context, _) {
        final track = pl.current;
        final same = track != null && widget.lesson.matches(track);
        return ListView(
          padding: const EdgeInsets.all(Gap.lg),
          children: [
            Text(
              widget.entry.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: Gap.sm),
            const Text('문서 전체를 재생합니다. 절 시작 위치는 추정치이며 슬라이드와 따로 움직입니다.'),
            if (widget.lesson.isAliasExample) ...[
              const SizedBox(height: Gap.sm),
              const Text(
                '기존 음성의 비교표를 보완합니다. 대상 이름이 같으면 IP가 바뀌어도 CNAME은 그대로 둡니다. 무료 쿼리는 ALB를 직접 가리키는 Alias 예시입니다.',
              ),
            ],
            const SizedBox(height: Gap.lg),
            if (track != null) StudyAudioPlayer(playlist: pl),
            const SizedBox(height: Gap.md),
            if (!same) ...[
              if (track != null) const Text('이 문서를 재생하면 듣던 강의가 바뀝니다.'),
              SlideAction(
                '이 문서 처음부터 재생',
                icon: Icons.play_arrow,
                onTap: _switch,
              ),
            ] else
              FutureBuilder<double?>(
                future: _fraction,
                builder: (context, snapshot) {
                  final fraction = snapshot.data;
                  if (fraction == null) return const SizedBox.shrink();
                  return ValueListenableBuilder(
                    valueListenable: pl.duration,
                    builder: (context, duration, _) {
                      if (duration == null ||
                          duration.inMilliseconds <= 0 ||
                          pl.state == PlaybackState.ended ||
                          pl.state == PlaybackState.error) {
                        return const Text(
                          '문서 재생을 시작해 길이가 확인되면 이 절로 이동할 수 있습니다.',
                        );
                      }
                      return SlideAction(
                        '이 절부터 듣기',
                        icon: Icons.headphones,
                        primary: true,
                        onTap: () {
                          if (pl.current != track ||
                              pl.duration.value != duration) {
                            return;
                          }
                          pl.seek(
                            Duration(
                              milliseconds: chapterSeekMs(fraction, duration),
                            ),
                          );
                          if (pl.state != PlaybackState.playing) pl.playPause();
                        },
                      );
                    },
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
