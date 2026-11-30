// 자격증 상세의 학습 도구 모음 가드 (2026-11-30 UI/UX 리뷰 AG-05).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:aws_docs/data/content_index.dart';
import 'package:aws_docs/pages/cert_detail/cert_tools_section.dart';
import 'package:aws_docs/pages/cert_detail/learning_content_section.dart';
import 'package:aws_docs/theme/app_theme.dart';
import 'package:aws_docs/widgets/app_icon.dart';

String? _opened;

Future<void> _pump(WidgetTester tester,
    {int wrong = 3,
    int attempts = 3,
    int audio = 19,
    double width = 900,
    List<ContentEntry>? entries}) async {
  tester.view.physicalSize = Size(width, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _opened = null;
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          body: CertToolsSection(
            entries: entries ?? contentFor('CLF-C02'),
            wrongCount: wrong,
            attemptCount: attempts,
            audioCount: audio,
          ),
        ),
      ),
      GoRoute(
        path: '/cert/:code/:rest(.*)',
        builder: (_, s) {
          _opened = s.uri.path;
          return const Scaffold();
        },
      ),
    ],
  );
  await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router));
  await tester.pumpAndSettle();
}

void main() {
  for (final (title, route) in const [
    ('통합 모의고사', '/cert/CLF-C02/exam'),
    ('약점 집중 모의고사', '/cert/CLF-C02/exam/weak'),
    ('오답노트', '/cert/CLF-C02/review'),
    ('약점 리포트', '/cert/CLF-C02/report'),
    ('학습 일정', '/cert/CLF-C02/plan'),
    ('오디오 강의', '/cert/CLF-C02/audio'),
  ]) {
    testWidgets('$title → $route', (tester) async {
      await _pump(tester);
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(_opened, route);
    });
  }

  testWidgets('응시가 모자라면 약점 모의고사를 잠그고 이유를 말한다', (tester) async {
    await _pump(tester, attempts: 1);
    expect(find.textContaining('응시 기록이 3회 쌓이면 열립니다 (1/3)'), findsOneWidget);
    await tester.tap(find.text('약점 집중 모의고사'));
    await tester.pumpAndSettle();
    expect(_opened, isNull);
  });

  testWidgets('문항 비중이 모자라면 두 모의고사를 잠근다', (tester) async {
    const entries = [
      ContentEntry(
        certCode: 'CLF-C02',
        taskId: 'clf-t1-1',
        title: '합성',
        domain: 1,
        mdAsset: 'a',
        questionsAsset: 'b',
        questionCount: 15,
      ),
    ];
    debugContentIndexOverride = const {'CLF-C02': entries};
    addTearDown(() => debugContentIndexOverride = null);
    expect(certExamHasWeightedCapacity('CLF-C02'), isFalse, reason: '주입 확인');
    await _pump(tester, entries: entries);
    expect(find.textContaining('검증 문항이 더 필요합니다'), findsNWidgets(2));
    await tester.tap(find.text('통합 모의고사'));
    await tester.pumpAndSettle();
    expect(_opened, isNull);
  });

  testWidgets('오답이 없으면 오답노트를 잠근다', (tester) async {
    await _pump(tester, wrong: 0);
    expect(find.text('틀린 문항이 없습니다'), findsOneWidget);
    await tester.tap(find.text('오답노트'));
    await tester.pumpAndSettle();
    expect(_opened, isNull);
  });

  testWidgets('들을 강의가 없으면 오디오 줄을 그리지 않는다', (tester) async {
    await _pump(tester, audio: 0);
    expect(find.text('오디오 강의'), findsNothing);
    expect(find.byType(AppIcon), findsNWidgets(5));
  });

  testWidgets('폰 폭은 한 줄에 하나, 넓은 화면은 둘이고 넘치지 않는다', (tester) async {
    await _pump(tester, width: 360);
    final a = tester.getTopLeft(find.text('통합 모의고사'));
    final b = tester.getTopLeft(find.text('약점 집중 모의고사'));
    expect(b.dy, greaterThan(a.dy));
    expect(b.dx, a.dx);
    expect(tester.takeException(), isNull);
    await _pump(tester, width: 900);
    expect(tester.getTopLeft(find.text('약점 집중 모의고사')).dy,
        tester.getTopLeft(find.text('통합 모의고사')).dy);
  });

  testWidgets('문서 목록 아래에는 같은 도구를 다시 두지 않는다', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: SingleChildScrollView(
          child: LearningContentSection(
            entries: contentFor('CLF-C02').take(2).toList(),
            weakByTask: const {'clf-t1-1': 2},
          ),
        ),
      ),
    ));
    for (final t in const ['학습 일정', '약점 리포트', '약점 집중', '오답노트']) {
      expect(find.textContaining(t), findsNothing, reason: t);
    }
  });

  test('상세 화면은 도구를 요약본보다 먼저 보여 준다', () {
    final s = File('lib/pages/cert_detail_page.dart').readAsStringSync();
    final tools = s.indexOf('CertToolsSection(');
    expect(tools, greaterThan(0));
    expect(tools, lessThan(s.indexOf('SummaryBlock(')));
    expect(s, contains('audioLectureEnabled'),
        reason: '재생할 수 없는 빌드에서 오디오로 안내하지 않는다');
  });

  test('아이콘 경로가 넘겨받은 SVG 원본과 같다', () {
    for (final (name, data) in [
      ('tool-exam', AppIcons.toolExam),
      ('tool-weak', AppIcons.toolWeak),
      ('tool-review', AppIcons.toolReview),
      ('tool-report', AppIcons.toolReport),
      ('tool-plan', AppIcons.toolPlan),
      ('tool-audio', AppIcons.toolAudio),
    ]) {
      final svg = File('../docs/designs/icons-2026-11-30/$name.svg')
          .readAsStringSync();
      final paths = RegExp(r' d="([^"]+)"')
          .allMatches(svg)
          .map((m) => m.group(1))
          .toList();
      expect(paths, isNotEmpty, reason: name);
      expect(data, paths, reason: name);
    }
  });
}
