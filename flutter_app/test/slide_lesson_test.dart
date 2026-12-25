import 'dart:convert';
import 'dart:io';

import 'package:aws_docs/app_router.dart';
import 'package:aws_docs/content/markdown_parser.dart';
import 'package:aws_docs/data/cert_lookup.dart';
import 'package:aws_docs/data/content_index.dart';
import 'package:aws_docs/data/slide_lesson.dart';
import 'package:aws_docs/models/study_content.dart';
import 'package:aws_docs/pages/slide_lesson_page.dart';
import 'package:aws_docs/pages/study_doc_page.dart';
import 'package:aws_docs/theme/app_theme.dart';
import 'package:aws_docs/theme/theme_scope.dart';
import 'package:aws_docs/widgets/slide_board.dart';
import 'package:aws_docs/widgets/slide_controls.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

ContentEntry entry(SlideLesson l) => entryByTask(l.code, l.task)!;
Finder key(String s) => find.byKey(ValueKey(s));

void viewport(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> tap(WidgetTester tester, Finder target) async {
  await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

// 원문뿐 아니라 일부 MLA 문항도 50 KiB 이상이라 별도 isolate에서
// 디코딩된다. 가상 시계로 위젯을 그리기 전에 실제 에셋 로딩을 마친다.
Future<void> loadAssets(
  WidgetTester t,
  SlideLesson lesson, {
  bool document = false,
}) async {
  final e = entry(lesson);
  await t.runAsync(() async {
    if (document) await rootBundle.loadString(e.mdAsset);
    if (lesson.questionId != null &&
        e.hasQuestions &&
        (!document || slideLectureEnabled)) {
      await rootBundle.loadString(e.questionsAsset);
    }
  });
}

// 문서에서 강의를 새로 열 때도 캐시된 Future의 구독자가 실제 이벤트
// 루프에서 실행된다. 위젯이 구독한 뒤 한 차례 처리하고 렌더링을 기다린다.
Future<void> settleAssets(WidgetTester t) async {
  await t.pumpAndSettle();
  await t.runAsync(() => Future<void>.delayed(Duration.zero));
  await t.pumpAndSettle();
}

Future<GoRouter> open(WidgetTester t, SlideLesson lesson, String url) async {
  await loadAssets(t, lesson, document: true);
  final router = createRouter(initialLocation: url);
  addTearDown(router.dispose);
  await t.pumpWidget(
    ThemeScope(
      isDark: false,
      toggle: () {},
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  await settleAssets(t);
  return router;
}

Future<void> show(WidgetTester t, SlideLesson l, {double scale = 1}) async {
  await loadAssets(t, l);
  await t.pumpWidget(
    ThemeScope(
      isDark: false,
      toggle: () {},
      child: MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: SlideLessonPage(
              entry: entry(l),
              lesson: l,
              key: ValueKey(l.task),
            ),
          ),
        ),
      ),
    ),
  );
  await settleAssets(t);
}

void main() {
  setUp(rootBundle.clear);
  test('학습 문서가 있는 시험은 모든 도메인과 문서마다 한 절을 다룬다', () {
    const pilots = {
      'SAA-C03': 'saa-t3-7-q2',
      'CLF-C02': 'clf-t1-1-q3',
      'DVA-C03': null,
      'MLA-C01': 'mla-t1-1-q2',
      'SOA-C03': 'soa-t1-1-q4',
      'DEA-C01': 'dea-t1-1-q1',
      'AIF-C01': 'aif-t1-1-q11',
      'SCS-C03': 'scs-t1-1-q2',
      'AIP-C01': 'aip-t1-1-q5',
    };
    expect(slideLessons.map((l) => l.code).toSet(), pilots.keys.toSet());
    expect(
      slideLessons.map((l) => entry(l)),
      unorderedEquals(kContentIndex.values.expand((docs) => docs)),
    );
    for (final MapEntry(key: code, value: question) in pilots.entries) {
      final guide = jsonDecode(
        File('assets/exam_guides/$code.json').readAsStringSync(),
      );
      final domains = (guide['domains'] as List).map((d) => d['no']);
      final lessons = slideLessons.where((l) => l.code == code).toList();
      expect(
        lessons.map((l) => l.task),
        unorderedEquals(contentFor(code).map((e) => e.taskId)),
        reason: code,
      );
      expect(
        lessons.map((l) => entry(l).domain).toSet(),
        unorderedEquals(domains),
        reason: code,
      );
      expect(lessons.map((l) => l.questionId), contains(question));
      expect(lessons.map((l) => l.title).toSet(), hasLength(lessons.length));
      for (final l in lessons) {
        expect(l.questionId != null, entry(l).hasQuestions, reason: l.task);
        if (entry(l).hasQuestions) {
          expect(l.questionId, startsWith('${l.task}-q'));
        }
        expect(l.cases.map((c) => c.situation).toSet(), hasLength(3));
        expect(l.cases.map((c) => c.reason).toSet(), hasLength(3));
        if (code != 'SAA-C03' && code != 'CLF-C02') {
          expect(entry(l).audioApproved, isFalse);
        }
        // 최초 세 강의는 독립된 장면과 표를 사용한다.
        if (const {'saa-t3-7', 'clf-t1-1', 'dva-t1-1'}.contains(l.task)) {
          continue;
        }
        expect(l.review, 12);
        expect(
          l.cases.map((c) => c.result),
          l.comparison.skip(1).map((row) => row.last),
        );
        expect(l.cases.map((c) => c.reason), l.scenes[3].notes);
      }
    }
    expect(slideFor('SOA-C03', 'soa-t1-1')!.cases.map((c) => c.result), [
      'OK',
      'ALARM',
      'OK',
    ]);
  });

  test('강의는 해당 문서와 절 및 검증 문항에만 연결된다', () async {
    expect(
      slideLessons.map((l) => l.location).toSet(),
      hasLength(slideLessons.length),
    );
    expect(slideFor('SAA-C03', 'clf-t1-1'), isNull);
    expect(slideFor('SAA-C03', 'saa-t99-99'), isNull);
    expect(slideFor('MLA-C02', 'mla-t1-1'), isNull);
    for (final l in slideLessons) {
      final e = entry(l);
      expect(slideFor(l.code, l.task), same(l));
      expect(l.path, hasLength(3));
      expect(l.scenes, hasLength(5));
      expect(l.cases, hasLength(3));
      expect(l.comparison.every((row) => row.length == 3), isTrue);
      expect(l.questionId == null, l.code == 'DVA-C03');
      final doc = parseStudyDoc(File(e.mdAsset).readAsStringSync());
      expect(
        doc.blocks.whereType<MdHeading>().where((h) => h.anchor == l.anchor),
        hasLength(1),
      );
      expect(l.comparison, hasLength(l.scenes[2].notes.length + 1));
      expect(l.concepts, hasLength(l.scenes[1].notes.length));
      expect(l.cases, hasLength(l.scenes[3].notes.length));
      var calls = 0;
      final q = await l.question(
        e,
        loadString: (path) async {
          calls++;
          return File(path).readAsStringSync();
        },
      );
      expect(calls, l.code == 'DVA-C03' ? 0 : 1);
      expect(q?.id, l.questionId, reason: l.location);
      if (q != null) {
        expect(q.verified, isTrue);
        expect(q.section, l.anchor);
      }
    }
  });

  test('비검증·다른 절·불완전한 선택지 및 파일 누락은 채점하지 않는다', () async {
    final l = slideLessons.first;
    final e = entry(l);
    for (final mutation in [
      {'verified': false},
      {'section': 'elsewhere'},
      {'correct': 99},
    ]) {
      final bank = jsonDecode(File(e.questionsAsset).readAsStringSync());
      final q = (bank['questions'] as List).firstWhere(
        (q) => q['id'] == l.questionId,
      );
      q.addAll(mutation);
      expect(
        await l.question(e, loadString: (_) async => jsonEncode(bank)),
        isNull,
      );
    }
    expect(
      await l.question(e, loadString: (_) async => throw StateError('missing')),
      isNull,
    );
  });

  testWidgets('잘못된 판본과 절은 문서로 복귀한다', (t) async {
    final l = slideLessons.first;
    final router = await open(t, l, l.location.replaceFirst('v=1', 'v=2'));
    expect(find.byType(StudyDocPage), findsOneWidget);
    router.go(l.location.replaceFirst('/slides/${l.anchor}', '/slides/wrong'));
    await t.pumpAndSettle();
    expect(find.byType(StudyDocPage), findsOneWidget);
    expect(find.byType(SlideLessonPage), findsNothing);
  });

  testWidgets('문서 상단에서 진입하고 도구를 닫은 뒤 문서로 돌아간다', (t) async {
    viewport(t, const Size(320, 568));
    final l = slideLessons.first;
    final router = await open(t, l, l.document.split('?').first);
    if (!slideLectureEnabled) {
      expect(key('open-slides'), findsNothing);
      expect(find.byTooltip('이 절의 슬라이드 강의'), findsNothing);
      return;
    }
    final launch = key('open-slides');
    await Scrollable.ensureVisible(t.element(launch), alignment: 0.5);
    await t.pumpAndSettle();
    final initialOffset = Scrollable.of(t.element(launch)).position.pixels;
    await t.tap(launch);
    await settleAssets(t);
    expect(find.byType(SlideBoard), findsOneWidget);
    await tap(t, find.byTooltip('문장 탐색'));
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(SlideSearch), findsNothing);
    expect(
      router.routeInformationProvider.value.uri.path,
      contains('/slides/'),
    );
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(StudyDocPage), findsOneWidget);
    final docScroll = t
        .widget<SingleChildScrollView>(
          find
              .descendant(
                of: find.byType(StudyDocPage),
                matching: find.byType(SingleChildScrollView),
              )
              .first,
        )
        .controller!;
    expect(docScroll.offset, closeTo(initialOffset, 1));
  });

  testWidgets('DVA가 기기 크기 확정 전 0 폭으로 시작해도 첫 화면을 표시한다', (t) async {
    viewport(t, Size.zero);
    await show(t, slideFor('DVA-C03', 'dva-t1-1')!);
    expect(t.takeException(), isNull);
    t.view.physicalSize = const Size(411, 914);
    await t.pumpAndSettle();
    expect(find.byType(SlideChapters), findsOneWidget);
    expect(t.getSize(key('scene-0')).width, greaterThanOrEqualTo(48));
  });

  testWidgets('키보드와 검색 필드의 방향키를 분리하고 Esc로 복귀한다', (t) async {
    viewport(t, const Size(1366, 820));
    await show(t, slideLessons.first);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    expect(t.widget<SlideBoard>(find.byType(SlideBoard)).part, 1);
    await tap(t, find.byTooltip('문장 탐색'));
    await t.enterText(find.byType(TextField), '비용');
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    expect(t.widget<SlideBoard>(find.byType(SlideBoard)).part, 1);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.byType(SlideSearch), findsNothing);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await t.pumpAndSettle();
    expect(t.widget<SlideBoard>(find.byType(SlideBoard)).part, 0);
  });

  for (final l in slideLessons) {
    testWidgets('${l.code} ${l.task} 직접 주소에서 돌아가면 제목이 헤더 아래에 보인다', (t) async {
      viewport(t, const Size(390, 844));
      final router = await open(t, l, l.location.split('&at=').first);
      if (!slideLectureEnabled) {
        expect(find.byType(SlideLessonPage), findsNothing);
        return;
      }
      expect(find.byType(SlideLessonPage), findsOneWidget);
      expect(
        router.routeInformationProvider.value.uri.queryParameters['at'],
        l.anchor,
      );
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      final action = find.byTooltip('이 절의 슬라이드 강의');
      expect(action.hitTestable(), findsOneWidget);
      expect(t.getTopLeft(action).dy, inInclusiveRange(56, 200));
    });

    testWidgets('${l.code} ${l.task} 320px 글자 150%로 모든 단계 순회 후 확인·복습에서 자동 정지', (
      t,
    ) async {
      viewport(t, const Size(320, 568));
      await show(t, l, scale: 1.5);
      await tap(t, key('auto-step'));
      for (var i = 1; i <= l.review; i++) {
        await t.pump(const Duration(seconds: 6));
        if (i < l.review) {
          expect(
            t.widget<SlideBoard>(find.byType(SlideBoard)).scene,
            l.sceneAt(i),
          );
        }
      }
      await t.pump(const Duration(seconds: 12));
      expect(key('auto-step'), findsNothing);
      if (l.questionId != null) {
        expect(t.widget<SlideCheck>(find.byType(SlideCheck)).checked, isFalse);
      } else {
        expect(find.textContaining('검증 문항이 없어'), findsOneWidget);
      }
      expect(t.takeException(), isNull);
    });
    testWidgets('${l.code} ${l.task} 절에서 진입하고 돌아갈 때 같은 스크롤 위치를 유지한다', (
      t,
    ) async {
      viewport(t, const Size(1024, 768));
      final router = await open(t, l, l.document);
      if (!slideLectureEnabled) {
        expect(key('open-slides'), findsNothing);
        router.go(l.location);
        await t.pumpAndSettle();
        expect(find.byType(StudyDocPage), findsOneWidget);
        return;
      }
      final launch = find.byTooltip('이 절의 슬라이드 강의');
      await Scrollable.ensureVisible(t.element(launch), alignment: 0.5);
      await t.pumpAndSettle();
      final doc = t.state(find.byType(StudyDocPage));
      final scroll = t
          .widget<SingleChildScrollView>(
            find
                .descendant(
                  of: find.byType(StudyDocPage),
                  matching: find.byType(SingleChildScrollView),
                )
                .first,
          )
          .controller!;
      final at = scroll.offset;
      expect(at, greaterThan(0));
      await t.tap(launch);
      await settleAssets(t);
      expect(find.byType(SlideLessonPage), findsOneWidget);
      expect(find.byType(SlideBoard), findsOneWidget);
      expect(
        router.routeInformationProvider.value.uri.path,
        endsWith('/slides/${l.anchor}'),
      );
      router.pop();
      await t.pumpAndSettle();
      expect(t.state(find.byType(StudyDocPage)), same(doc));
      expect(scroll.offset, closeTo(at, 1));
    });

    for (final size in const [
      Size(1366, 820),
      Size(390, 844),
      Size(320, 568),
      Size(844, 390),
    ]) {
      testWidgets('${l.code} ${l.task} $size 탐색·실험·채점·복습', (t) async {
        viewport(t, size);
        await show(t, l);
        final wide = size.width > 960;
        expect(find.byTooltip('문서 오디오'), findsNothing);
        expect(find.byType(SlideBoard), findsOneWidget);
        await tap(t, key('auto-step'));
        await t.pump(const Duration(seconds: 6));
        expect(t.widget<SlideBoard>(find.byType(SlideBoard)).part, 1);
        await tap(t, find.byTooltip('문장 탐색'));
        await t.pump(const Duration(seconds: 7));
        expect(t.widget<SlideBoard>(find.byType(SlideBoard)).part, 1);
        await t.enterText(find.byType(TextField), l.comparison[1][0]);
        await t.pumpAndSettle();
        await tap(t, key('sentence-${l.start(2)}'));
        if (wide) await tap(t, find.byTooltip('강의로 돌아가기'));
        expect(t.widget<SlideBoard>(find.byType(SlideBoard)).scene, 2);
        await tap(t, key('mark-sentence'));
        await tap(t, find.byTooltip('문장 탐색'));
        await tap(t, find.text('표시한 문장 1'));
        expect(key('sentence-${l.start(2)}'), findsOneWidget);
        expect(key('sentence-0'), findsNothing);
        await tap(t, find.text('현재 문장으로'));
        expect(key('sentence-0'), findsOneWidget);
        expect(key('sentence-${l.start(2)}').hitTestable(), findsOneWidget);
        await tap(t, find.byTooltip('강의로 돌아가기'));
        await tap(t, key('experiment'));
        expect(
          find.text('이 이름에 CNAME을 추가할 수 있을까요?'),
          l.task == 'saa-t3-7' ? findsOneWidget : findsNothing,
        );
        for (var i = 0; i < 3; i++) {
          await tap(t, key('case-$i'));
          expect(
            t.widget<SlideExperiment>(find.byType(SlideExperiment)).revealed,
            isFalse,
          );
          await tap(t, key('reveal-case'));
          expect(
            t.widget<SlideExperiment>(find.byType(SlideExperiment)).revealed,
            isTrue,
          );
        }
        await tap(t, find.byTooltip('강의로 돌아가기'));
        expect(t.widget<SlideBoard>(find.byType(SlideBoard)).scene, 2);
        await tap(t, key('scene-5'));
        if (l.questionId != null) {
          expect(t.widget<SlideAction>(key('next-step')).onTap, isNull);
          final q = t.widget<SlideCheck>(find.byType(SlideCheck)).question;
          expect(q.id, l.questionId);
          await tap(t, key('answer-${(q.correct + 1) % q.options.length}'));
          await tap(t, key('next-step'));
          expect(t.widget<SlideCheck>(find.byType(SlideCheck)).checked, isTrue);
          await tap(t, key('previous-step'));
          await tap(t, key('answer-${q.correct}'));
          await tap(t, key('next-step'));
          expect(find.text('정답입니다.'), findsOneWidget);
          await tap(t, key('next-step'));
        } else {
          expect(find.byType(SlideCheck), findsNothing);
          expect(find.textContaining('검증 문항이 없어'), findsOneWidget);
        }
        await tap(t, key('next-step'));
        expect(t.widget<SlideBoard>(find.byType(SlideBoard)).scene, 0);
        expect(t.takeException(), isNull);
      });
    }
  }
}
