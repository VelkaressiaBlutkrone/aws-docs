import 'dart:convert';
import 'dart:io';

import 'package:aws_docs/data/audio_chapters.dart';
import 'package:aws_docs/data/audio_controller.dart';
import 'package:aws_docs/data/cert_lookup.dart';
import 'package:aws_docs/data/lecture_playlist.dart';
import 'package:aws_docs/data/slide_lesson.dart';
import 'package:aws_docs/pages/slide_lesson_page.dart';
import 'package:aws_docs/theme/app_theme.dart';
import 'package:aws_docs/theme/theme_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_audio_backend.dart';

void main() {
  late FakeAudioBackend fake;
  late LecturePlaylist pl;
  setUp(() {
    rootBundle.clear();
    fake = FakeAudioBackend();
    final ctrl = AudioController(backend: fake);
    pl = LecturePlaylist(controller: ctrl)..cycleMode();
    addTearDown(fake.dispose);
    addTearDown(ctrl.dispose);
    addTearDown(pl.dispose);
  });

  Future<void> show(
    WidgetTester t,
    SlideLesson l, {
    bool mobile = false,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = mobile ? const Size(320, 568) : const Size(1366, 820);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      ThemeScope(
        isDark: false,
        toggle: () {},
        child: MaterialApp(
          theme: AppTheme.light,
          home: SlideLessonPage(
            key: ValueKey(l.task),
            lesson: l,
            entry: entryByTask(l.code, l.task)!,
            playlist: pl,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await Scrollable.ensureVisible(t.element(f), alignment: 0.5);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  bool approved(SlideLesson l) => entryByTask(l.code, l.task)!.audioApproved;
  for (final l in slideLessons.where(approved)) {
    for (final playing in [true, false]) {
      testWidgets('${l.task} 재생 중=$playing · 장면 이동은 독립적이고 절 이동은 승인 메타와 일치한다', (
        t,
      ) async {
        final entry = entryByTask(l.code, l.task)!;
        final meta = jsonDecode(
          File(entry.lectureAudioMetaSrc).readAsStringSync(),
        );
        final ch = parseChapters(meta).singleWhere((c) => c.anchor == l.anchor);
        const duration = Duration(minutes: 10);
        pl.openDoc(l.code, l.task);
        if (playing) pl.playPause();
        fake.emit(playing ? AudioEvent.playing : AudioEvent.paused);
        final queue = pl.queue;
        await show(t, l, mobile: !playing);
        await tap(t, find.byKey(const Key('next-step')));
        await tap(t, find.byTooltip('문서 오디오'));
        expect(
          find.textContaining('기존 음성의 비교표를 보완합니다'),
          l.task == 'saa-t3-7' ? findsOneWidget : findsNothing,
        );
        expect(find.text('이 절부터 듣기'), findsNothing);
        fake.dur = duration;
        fake.emitPos(const Duration(seconds: 23));
        await t.pumpAndSettle();
        expect(fake.seekedTo, isNull);
        expect(fake.playCalls, playing ? 1 : 0);
        expect(pl.position.value, const Duration(seconds: 23));
        await tap(t, find.text('이 절부터 듣기'));
        final ms = chapterSeekMs(ch.fraction, duration);
        expect(ms, greaterThan(0));
        expect(fake.seekedTo, ms / 1000);
        expect(pl.position.value.inMilliseconds, ms);
        expect(fake.src, entry.lectureAudioSrc);
        expect(fake.loads, 1);
        expect(fake.playCalls, 1);
        expect(fake.pauseCalls, 0);
        expect(pl.queue, same(queue));
        expect(pl.mode, PlayMode.repeatOne);
        fake.emit(AudioEvent.error);
        await t.pumpAndSettle();
        expect(find.text('이 절부터 듣기'), findsNothing);
        await tap(t, find.byTooltip('강의로 돌아가기'));
        await tap(t, find.byKey(const Key('next-step')));
        expect(pl.position.value.inMilliseconds, ms);
      });
    }
  }

  testWidgets('다른 시험의 재생은 명시적으로 바꿀 때만 교체한다', (t) async {
    final a = slideLessons.first;
    final b = slideLessons[1];
    pl.openDoc(a.code, a.task);
    pl.playPause();
    fake.emit(AudioEvent.playing);
    fake.emitPos(const Duration(seconds: 31));
    await show(t, b, mobile: true);
    await tap(t, find.byTooltip('문서 오디오'));
    expect(pl.current!.taskId, a.task);
    expect(pl.position.value.inSeconds, 31);
    expect(fake.loads, 1);
    expect(fake.pauseCalls, 0);
    expect(find.text('이 절부터 듣기'), findsNothing);
    await tap(t, find.text('이 문서 처음부터 재생'));
    expect(pl.current!.taskId, b.task);
    expect(fake.loads, 2);
    expect(fake.playCalls, 2);
    expect(fake.src, entryByTask(b.code, b.task)!.lectureAudioSrc);
    expect(pl.mode, PlayMode.repeatOne);
  });

  testWidgets('미승인 강의는 다른 강의를 듣고 있어도 오디오 도구와 큐 변경이 없다', (t) async {
    final a = slideLessons.first;
    pl.openDoc(a.code, a.task);
    pl.playPause();
    fake.emit(AudioEvent.playing);
    for (final lesson in slideLessons.where((l) => !approved(l))) {
      await show(t, lesson);
      expect(find.byTooltip('문서 오디오'), findsNothing, reason: lesson.task);
      expect(pl.current!.taskId, a.task);
    }
    expect(fake.loads, 1);
    expect(fake.pauseCalls, 0);
  });
}
