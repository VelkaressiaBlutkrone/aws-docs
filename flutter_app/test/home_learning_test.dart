// 홈 — 학습 중인 자격증과 막다른 카드 가드 (2026-11-30 리뷰 AG-11·AG-18).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:aws_docs/data/content_index.dart';
import 'package:aws_docs/data/learning_certs.dart';
import 'package:aws_docs/data/site_data.dart';
import 'package:aws_docs/data/study_plan_store.dart';
import 'package:aws_docs/data/viewed_docs_store.dart';
import 'package:aws_docs/models/study_plan.dart';
import 'package:aws_docs/pages/home/content_cert_card.dart';
import 'package:aws_docs/pages/home/exams_section.dart';
import 'package:aws_docs/pages/home/hero_section.dart';
import 'package:aws_docs/pages/home/home_bits.dart';
import 'package:aws_docs/pages/home/learning_section.dart';
import 'package:aws_docs/pages/home/levels_section.dart';
import 'package:aws_docs/pages/home/paths_section.dart';
import 'package:aws_docs/pages/home/roadmap_section.dart';
import 'package:aws_docs/pages/home/study_docs_section.dart';
import 'package:aws_docs/pages/home_page.dart';
import 'package:aws_docs/theme/app_theme.dart';
import 'package:aws_docs/theme/theme_scope.dart';

String? _opened;

Future<void> _pump(WidgetTester tester, Widget child,
    {double width = 1200, double height = 8000, bool page = false}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _opened = null;
  final router = GoRouter(routes: [
    GoRoute(
      path: '/',
      builder: (_, _) =>
          page ? child : Scaffold(body: SingleChildScrollView(child: child)),
      routes: [
        GoRoute(
            path: 'cert/:rest(.*)',
            builder: (_, s) {
              _opened = s.uri.path;
              return const Scaffold(body: Text('열린 화면'));
            }),
      ],
    ),
  ]);
  await tester.pumpWidget(ThemeScope(
    isDark: false,
    toggle: () {},
    child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
  ));
  await tester.pumpAndSettle();
}

StudyPlan _plan(String code, String end) => StudyPlan(
    label: 'p',
    certCode: code,
    startIso: '2026-11-01',
    endIso: end,
    mode: PlanMode.period,
    createdIso: '2026-11-01',
    items: const []);

void main() {
  group('learningCerts', () {
    test('기록이 없으면 비어 있다', () {
      expect(learningCerts(backend: MemoryBackend(), todayIso: '2026-11-30'),
          isEmpty);
    });

    test('열람·일정이 있는 자격증만, 최근 순으로', () {
      final b = MemoryBackend();
      ViewedDocsStore(backend: b).writeAll({
        'CLF-C02': {'clf-t1-1': 1796000000000},
        'SAA-C03': {'saa-t1-1': 1796000009000, 'saa-t1-2': 1},
      });
      StudyPlanStore(backend: b)
        ..add(_plan('SOA-C03', '2026-12-10'))
        ..add(_plan('SAA-C03', '2026-11-20')) // 지난 일정
        ..add(_plan('SAA-C03', '2026-12-16'));
      final l = learningCerts(backend: b, todayIso: '2026-11-30');
      expect([for (final x in l) x.cert.code], ['SAA-C03', 'CLF-C02', 'SOA-C03']);
      expect(l.first.viewed, 2);
      expect(l.first.daysLeft, 16, reason: '지난 일정은 세지 않는다');
      expect(l.first.next?.taskId, 'saa-t1-3');
      expect(l.last.daysLeft, 10);
    });

    test('다 열었으면 다음 문서가 없다', () {
      final b = MemoryBackend();
      ViewedDocsStore(backend: b).writeAll({
        'CLF-C02': {for (final e in contentFor('CLF-C02')) e.taskId: 1},
      });
      expect(learningCerts(backend: b, todayIso: '2026-11-30').single.next, isNull);
    });
  });

  group('학습 중인 자격증 묶음', () {
    List<LearningCert> seed(Map<String, Map<String, int>> v) {
      final b = MemoryBackend();
      ViewedDocsStore(backend: b).writeAll(v);
      return learningCerts(backend: b, todayIso: '2026-11-30');
    }

    testWidgets('다음 문서와 도구로 잇는다', (tester) async {
      final opened = <String>[];
      await _pump(
          tester,
          LearningSection(
              items: seed({
                'SAA-C03': {'saa-t1-1': 1}
              }),
              onOpen: opened.add));
      expect(find.textContaining('문서 1/24'), findsOneWidget);
      final panel = find.ancestor(
          of: find.text('학습 도구 →'), matching: find.byType(Container));
      expect(tester.getSize(panel.last).width, 1200, reason: '글자 폭으로 줄지 않는다');
      await tester.tap(find.text('이어서 학습 →'));
      await tester.tap(find.text('학습 도구 →'));
      expect(opened, ['/cert/SAA-C03/study/saa-t1-2', '/cert/SAA-C03']);
    });

    testWidgets('없으면 아무것도 그리지 않고, 많으면 셋까지만', (tester) async {
      await _pump(tester, LearningSection(items: const [], onOpen: (_) {}));
      expect(find.text('학습 중인 자격증'), findsNothing);
      await _pump(
          tester,
          LearningSection(
              items: seed({
                'CLF-C02': {'clf-t1-1': 4},
                'SAA-C03': {'saa-t1-1': 3},
                'SOA-C03': {'soa-t1-1': 2},
                'DEA-C01': {'dea-t1-1': 1},
              }),
              onOpen: (_) {}));
      expect(find.text('학습 도구 →'), findsNWidgets(3));
      expect(find.text('DEA-C01'), findsNothing, reason: '가장 오래된 것이 빠진다');
    });

    testWidgets('홈: 기록이 있으면 보이고, 문서를 보고 돌아오면 갱신된다', (tester) async {
      final b = MemoryBackend();
      ViewedDocsStore(backend: b).writeAll({
        'SAA-C03': {'saa-t1-1': 1}
      });
      await _pump(tester, HomePage(backend: b), page: true);
      expect(find.textContaining('문서 1/24'), findsOneWidget);
      await tester.tap(find.text('이어서 학습 →'));
      await tester.pumpAndSettle();
      expect(_opened, '/cert/SAA-C03/study/saa-t1-2');
      ViewedDocsStore(backend: b).writeAll({
        'SAA-C03': {'saa-t1-1': 1, 'saa-t1-2': 2}
      });
      GoRouter.of(tester.element(find.text('열린 화면'))).pop();
      await tester.pumpAndSettle();
      expect(find.textContaining('문서 2/24'), findsOneWidget);
    });

    testWidgets('홈: 첫 방문이면 없다', (tester) async {
      await _pump(tester, HomePage(backend: MemoryBackend()), page: true);
      expect(find.text('학습 중인 자격증'), findsNothing);
    });
  });

  group('막다른 카드', () {
    test('추천 순서의 모든 단계가 실제 자격증으로 이어진다', () {
      final steps = [for (final p in recommendedPaths) ...p.steps];
      expect(steps, isNotEmpty);
      for (final s in steps) {
        expect(certForPathStep(s), isNotNull, reason: s);
      }
    });

    testWidgets('추천 순서의 단계를 누르면 그 자격증이 열린다', (tester) async {
      await _pump(tester, const PathsSection());
      await tester.tap(find.text('Cloud Practitioner'));
      await tester.pumpAndSettle();
      expect(_opened, '/cert/CLF-C02');
    });

    testWidgets('로드맵 카드에서 그 자격증으로 간다', (tester) async {
      await _pump(tester, const RoadmapSection());
      expect(find.text('자격증 보기 →'), findsNWidgets(certifications.length));
      await tester.tap(find.text('자격증 보기 →').first);
      await tester.pumpAndSettle();
      expect(_opened, '/cert/${certifications.first.code}');
    });

    testWidgets('단계 카드는 앱 안으로 간다는 것을 문구로 알린다', (tester) async {
      await _pump(tester, const LevelsSection());
      expect(find.text('공식 가이드 보기 →'), findsNothing);
      final ready = certifications.where((c) => certHasContent(c.code)).length;
      expect(find.text('학습 시작 →'), findsNWidgets(ready));
      expect(find.text('시험 가이드 보기 →'),
          findsNWidgets(certifications.length - ready));
    });

    testWidgets('잠긴 약점 모의고사는 한 줄로 줄인다', (tester) async {
      await _pump(tester, const ExamsSection());
      expect(find.textContaining('응시 기록 0/3'), findsNothing);
      expect(find.textContaining('약점 집중 모의고사는 자격증마다'), findsOneWidget);
    });
  });

  group('폭', () {
    testWidgets('히어로 버튼은 글자 폭만큼이고 나란히 선다', (tester) async {
      await _pump(tester, const HeroSection());
      final a = tester.getRect(find.byType(HomeButton).first);
      final b = tester.getRect(find.byType(HomeButton).last);
      expect(a.width, lessThan(400));
      expect(b.top, a.top);
    });

    for (final (name, w, per) in const [
      ('데스크톱 3열', 1132.0, 3),
      ('태블릿 2열', 772.0, 2),
      ('폰 1열', 342.0, 1),
    ]) {
      testWidgets('카드 격자 — $name, 같은 폭·같은 높이로 오른쪽 끝까지', (tester) async {
        await _pump(tester, const StudyDocsSection(), width: w, height: 12000);
        final rects = [
          for (final e in find.byType(ContentCertCard).evaluate())
            tester.getRect(find.byWidget(e.widget))
        ];
        expect(rects.length, greaterThan(3));
        final row = rects.where((r) => r.top == rects.first.top).toList();
        expect(row, hasLength(per));
        expect(row.map((r) => r.height).toSet(), hasLength(1));
        expect(row.map((r) => r.width.round()).toSet(), hasLength(1));
        expect(row.last.right, closeTo(w, 1));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
