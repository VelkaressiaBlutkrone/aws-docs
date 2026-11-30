// 약점 리포트 정렬·처방과 오답노트 전체 복습 가드 (2026-11-30 리뷰 AG-10·AG-22).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:aws_docs/data/cert_lookup.dart';
import 'package:aws_docs/data/history_store.dart';
import 'package:aws_docs/data/task_score_report.dart';
import 'package:aws_docs/models/attempt_record.dart';
import 'package:aws_docs/pages/quiz_page.dart';
import 'package:aws_docs/pages/report_page.dart';
import 'package:aws_docs/pages/review_page.dart';
import 'package:aws_docs/theme/app_theme.dart';
import 'package:aws_docs/theme/theme_scope.dart';

AttemptRecord _a(String task, int n, int wrong, {int day = 1}) {
  final ids = [for (var i = 1; i <= n; i++) '$task-q$i'];
  return AttemptRecord(
    certId: 'CLF-C02',
    examId: 'practice:$task',
    mode: 'practice',
    date: '2026-11-${day.toString().padLeft(2, '0')}T00:00:00.000Z',
    correct: n - wrong,
    total: n,
    presentedQuestionIds: ids,
    wrongQuestionIds: ids.take(wrong).toList(),
    flaggedQuestionIds: const [],
    durationSpentSec: 10,
  );
}

String? _opened;

Future<void> _pump(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(900, 6000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _opened = null;
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => page),
    GoRoute(
        path: '/cert/:code/:rest(.*)',
        builder: (_, s) {
          _opened = s.uri.path;
          return const Scaffold();
        }),
  ]);
  await tester.pumpWidget(ThemeScope(
    isDark: false,
    toggle: () {},
    child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
  ));
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
}

KvBackend _seed(List<AttemptRecord> rs) {
  final b = MemoryBackend();
  final h = HistoryStore(backend: b);
  for (final r in rs) {
    h.add(r);
  }
  return b;
}

TaskScore _s(String id, int attempted, int correct) => TaskScore(
      taskId: id,
      total: 15,
      attempted: attempted,
      correct: correct,
      rate: attempted == 0 ? null : correct / attempted,
      status: attempted == 0
          ? TaskStatus.unattempted
          : correct / attempted < kWeakThreshold
              ? TaskStatus.weak
              : TaskStatus.ok,
    );

void main() {
  setUp(rootBundle.clear);

  test('묶음: 약점(낮은 순) → 잠정 → 양호 → 미응시, 같은 묶음 안은 원래 순서', () {
    final g = groupTaskScores([
      _s('none1', 0, 0),
      _s('ok1', 10, 9),
      _s('weak60', 10, 6),
      _s('prov', 2, 0),
      _s('none2', 0, 0),
      _s('weak20', 10, 2),
      _s('ok2', 10, 8),
    ]);
    List<String> ids(List<TaskScore> l) => [for (final s in l) s.taskId];
    expect(ids(g.weak), ['weak20', 'weak60']);
    expect(ids(g.provisional), ['prov']);
    expect(ids(g.ok), ['ok1', 'ok2']);
    expect(ids(g.unattempted), ['none1', 'none2']);
  });

  group('약점 리포트', () {
    testWidgets('약점이 양호보다 먼저 나오고 미응시는 접혀 있다', (tester) async {
      await _pump(
          tester,
          ReportPage(
              cert: certByCode('CLF-C02')!,
              backend: _seed([_a('clf-t1-1', 10, 0), _a('clf-t2-1', 10, 8)])));
      final weak = tester.getTopLeft(find.text('정답률 20%')).dy;
      final ok = tester.getTopLeft(find.text('정답률 100%')).dy;
      expect(weak, lessThan(ok));
      expect(find.text('미응시'), findsNothing);
      await tester.tap(find.text('미응시 Task 17개'));
      await tester.pumpAndSettle();
      expect(find.text('미응시'), findsNWidgets(17));
    });

    testWidgets('모든 Task 에서 학습문서로 갈 수 있다', (tester) async {
      await _pump(
          tester,
          ReportPage(
              cert: certByCode('CLF-C02')!,
              backend: _seed([_a('clf-t1-1', 10, 0)])));
      await tester.tap(find.text('학습문서 →'));
      await tester.pumpAndSettle();
      expect(_opened, '/cert/CLF-C02/study/clf-t1-1');
    });

    testWidgets('응시 3회면 약점 모의고사로, 오답이 있으면 오답노트로 처방한다', (tester) async {
      final b = _seed([
        for (var d = 1; d <= 3; d++) _a('clf-t1-1', 10, 8, day: d),
      ]);
      await _pump(tester, ReportPage(cert: certByCode('CLF-C02')!, backend: b));
      expect(find.text('오답노트 8문항 →'), findsOneWidget);
      await tester.tap(find.text('약점 집중 모의고사 →'));
      await tester.pumpAndSettle();
      expect(_opened, '/cert/CLF-C02/exam/weak');
    });

    testWidgets('열리지 않은 처방은 보이지 않는다', (tester) async {
      await _pump(
          tester,
          ReportPage(
              cert: certByCode('CLF-C02')!,
              backend: _seed([_a('clf-t1-1', 10, 0)])));
      expect(find.text('약점 집중 모의고사 →'), findsNothing);
      expect(find.textContaining('오답노트'), findsNothing);
    });
  });

  group('오답노트', () {
    Future<void> open(WidgetTester tester, List<AttemptRecord> rs) => _pump(
        tester, ReviewListPage(cert: certByCode('CLF-C02')!, backend: _seed(rs)));

    testWidgets('여러 Task 의 오답을 한 번에 복습한다', (tester) async {
      await open(tester, [_a('clf-t1-1', 5, 3), _a('clf-t2-1', 5, 2)]);
      await tester.tap(find.text('오답 5문항 모두 복습'));
      await tester.pumpAndSettle();
      final quiz = tester.widget<QuizView>(find.byType(QuizView));
      expect(quiz.mode, 'review');
      expect(quiz.bank.questions.map((q) => q.examGuideTaskId).toSet(),
          {'clf-t1-1', 'clf-t2-1'});
      expect(quiz.bank.questions, hasLength(5));
    });

    testWidgets('많으면 오래된 오답부터 20문항으로 끊고 그렇게 적는다', (tester) async {
      await open(tester, [
        _a('clf-t1-1', 15, 15, day: 5),
        _a('clf-t2-1', 12, 12, day: 1),
      ]);
      await tester.tap(find.text('오답 27문항 중 20문항 복습'));
      await tester.pumpAndSettle();
      final qs = tester.widget<QuizView>(find.byType(QuizView)).bank.questions;
      expect(qs, hasLength(20));
      expect(qs.where((q) => q.examGuideTaskId == 'clf-t2-1'), hasLength(12),
          reason: '오래된 쪽이 모두 들어간다');
    });

    testWidgets('주 버튼은 하나이고 Task 별 복습은 보조다', (tester) async {
      await open(tester, [_a('clf-t1-1', 5, 3), _a('clf-t2-1', 5, 2)]);
      expect(find.text('복습 시작'), findsNothing);
      expect(find.text('복습 →'), findsNWidgets(2));
      await tester.tap(find.text('복습 →').first);
      await tester.pumpAndSettle();
      expect(tester.widget<QuizView>(find.byType(QuizView)).examId,
          'review:clf-t1-1');
    });

    testWidgets('Task 가 하나뿐이면 전체 복습 버튼을 두지 않고 그 Task 가 주 버튼이다',
        (tester) async {
      await open(tester, [_a('clf-t1-1', 5, 3)]);
      expect(find.textContaining('모두 복습'), findsNothing);
      expect(find.text('복습 시작'), findsOneWidget);
    });
  });
}
