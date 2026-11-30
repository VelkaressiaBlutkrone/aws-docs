// 오답 복습 결과 화면 가드 (2026-11-30). 예전에는 마지막 문항 뒤에 곧바로 목록으로
// 돌아가 몇 문항을 맞혔고 무엇이 졸업했는지 볼 수 없었다.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:aws_docs/data/cert_lookup.dart';
import 'package:aws_docs/data/history_store.dart';
import 'package:aws_docs/data/wrong_answer_index.dart';
import 'package:aws_docs/models/attempt_record.dart';
import 'package:aws_docs/pages/quiz_page.dart';
import 'package:aws_docs/pages/review_page.dart';
import 'package:aws_docs/theme/app_theme.dart';
import 'package:aws_docs/theme/theme_scope.dart';

AttemptRecord _a(int day, List<String> wrong, List<String> all) => AttemptRecord(
      certId: 'CLF-C02',
      examId: 'practice:clf-t1-1',
      mode: 'practice',
      date: '2026-11-${day.toString().padLeft(2, '0')}T00:00:00.000Z',
      correct: all.length - wrong.length,
      total: all.length,
      presentedQuestionIds: all,
      wrongQuestionIds: wrong,
      flaggedQuestionIds: const [],
      durationSpentSec: 10,
    );

const _q1 = 'clf-t1-1-q1', _q2 = 'clf-t1-1-q2';

class _FailingWrites implements KvBackend {
  final _inner = MemoryBackend();
  bool armed = false;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
  @override
  String? read(String key) => _inner.read(key);
  @override
  void write(String key, String value) {
    if (armed && key.contains('history')) throw StateError('쿼터');
    _inner.write(key, value);
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
}

Future<void> _open(WidgetTester tester, KvBackend b) async {
  tester.view.physicalSize = const Size(900, 5000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ThemeScope(
    isDark: false,
    toggle: () {},
    child: MaterialApp(
      theme: AppTheme.light,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => ReviewListPage(
                    cert: certByCode('CLF-C02')!, backend: b))),
            child: const Text('열기'),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('열기'));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await _settle(tester);
}

/// 화면의 복습을 끝까지 푼다. [right]가 고르는 문항만 맞힌다.
Future<void> _solve(WidgetTester tester, bool Function(String id) right) async {
  final qs = tester.widget<QuizView>(find.byType(QuizView)).bank.questions;
  for (final (i, q) in qs.indexed) {
    final k = right(q.id) ? q.correct : (q.correct + 1) % q.options.length;
    await tester.tap(find.text(q.options[k]).first);
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pump();
    await tester.tap(find.text(i < qs.length - 1 ? '다음' : '결과 보기'));
    await tester.pump();
  }
  await _settle(tester);
}

KvBackend _seed() {
  final b = MemoryBackend();
  HistoryStore(backend: b)
    ..add(_a(1, [_q1, _q2], [_q1, _q2]))
    ..add(_a(2, const [], [_q1])); // q1 은 한 번 맞혀 졸업 직전
  return b;
}

void main() {
  setUp(rootBundle.clear);

  group('ReviewOutcome', () {
    WrongAnswerIndex index(List<AttemptRecord> h) => WrongAnswerIndex.build(
        certId: 'CLF-C02',
        history: h,
        taskByQuestionId: const {_q1: 'clf-t1-1', _q2: 'clf-t1-1'});

    test('졸업·졸업 직전·남은 문항을 가른다', () {
      final o = ReviewOutcome.of(
        index([
          _a(1, [_q1, _q2], [_q1, _q2]),
          _a(2, const [], [_q1]),
          _a(3, const [], [_q1, _q2]),
        ]),
        {_q1, _q2},
      );
      expect((o.graduated, o.oneMore, o.remaining), (1, 1, 1));
    });

    test('틀리면 졸업이 다시 멀어진다', () {
      final o = ReviewOutcome.of(
          index([
            _a(1, [_q1], [_q1]),
            _a(2, const [], [_q1]),
            _a(3, [_q1], [_q1]),
          ]),
          {_q1});
      expect((o.graduated, o.oneMore, o.remaining), (0, 0, 1));
    });

    test('남은 문항은 이번에 풀지 않은 것도 센다', () {
      final o = ReviewOutcome.of(
          index([
            _a(1, [_q1, _q2], [_q1, _q2])
          ]),
          {_q1});
      expect(o.remaining, 2);
    });
  });

  testWidgets('복습을 마치면 맞힌 수와 졸업한 문항을 보여 준다', (tester) async {
    await _open(tester, _seed());
    await tester.tap(find.text('복습 시작'));
    await tester.pump();
    await _solve(tester, (id) => id == _q1);

    expect(find.text('결과'), findsOneWidget);
    expect(find.textContaining('1 / 2'), findsOneWidget);
    expect(find.text('졸업 1문항 · 남은 오답 1문항'), findsOneWidget);
    // 필터 칩은 글자 폭만 쓰고 나란히 선다(홈 버튼과 같은 전폭 결함이 있었다).
    final all = tester.getRect(find.text('전체 2'));
    final wrong = tester.getRect(find.text('오답 1'));
    expect(wrong.center.dy, all.center.dy);
  });

  testWidgets('졸업 직전 문항을 알려 준다', (tester) async {
    await _open(tester, _seed());
    await tester.tap(find.text('복습 시작'));
    await tester.pump();
    await _solve(tester, (_) => true);
    expect(find.text('졸업 1문항 · 남은 오답 1문항'), findsOneWidget);
    expect(find.text('1문항은 다음 회차에 한 번 더 맞히면 졸업합니다.'), findsOneWidget);
  });

  testWidgets('「오답노트로」는 졸업을 반영한 목록으로 돌아간다', (tester) async {
    await _open(tester, _seed());
    expect(find.text('오답 2'), findsOneWidget, reason: '대조군');
    await tester.tap(find.text('복습 시작'));
    await tester.pump();
    await _solve(tester, (id) => id == _q1);
    await tester.tap(find.text('오답노트로'));
    await _settle(tester);
    expect(find.text('오답 1'), findsOneWidget);
    expect(find.byType(QuizView), findsNothing);
  });

  testWidgets('기록은 한 번만 남는다', (tester) async {
    final b = _seed();
    await _open(tester, b);
    await tester.tap(find.text('복습 시작'));
    await tester.pump();
    await _solve(tester, (_) => true);
    await tester.tap(find.text('오답노트로'));
    await _settle(tester);
    final reviews =
        HistoryStore(backend: b).all().where((r) => r.mode == 'review');
    expect(reviews, hasLength(1));
  });

  testWidgets('뒤로가기도 화면을 벗어나지 않고 목록으로 돌아간다', (tester) async {
    await _open(tester, _seed());
    await tester.tap(find.text('복습 시작'));
    await tester.pump();
    expect(find.byType(QuizView), findsOneWidget);
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.byType(QuizView), findsNothing);
    expect(find.byType(ReviewListPage), findsOneWidget);
    expect(find.text('오답 2'), findsOneWidget);
  });

  testWidgets('저장에 실패하면 졸업을 지어내지 않는다', (tester) async {
    final b = _FailingWrites();
    HistoryStore(backend: b).add(_a(1, [_q1, _q2], [_q1, _q2]));
    b.armed = true;
    await _open(tester, b);
    await tester.tap(find.text('복습 시작'));
    await tester.pump();
    await _solve(tester, (_) => true);
    expect(tester.takeException(), isStateError);
    expect(find.text('결과'), findsOneWidget);
    expect(find.textContaining('졸업 '), findsNothing);
    expect(find.text('기록을 저장하지 못해 졸업을 반영하지 못했습니다.'), findsOneWidget);
    expect(find.text('오답노트로'), findsOneWidget);
  });
}
