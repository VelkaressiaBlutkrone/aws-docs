// 화면 세부 — 2026-11-30 리뷰 AG-24a·25·26·27·29·31·32·33.
import 'dart:io';

import 'package:aws_docs/content/quiz_widgets.dart';
import 'package:aws_docs/data/cert_lookup.dart';
import 'package:aws_docs/data/cloud/auth_service.dart';
import 'package:aws_docs/data/cloud/cloud_store.dart';
import 'package:aws_docs/data/cloud/feedback_service.dart';
import 'package:aws_docs/models/notice.dart';
import 'package:aws_docs/models/question.dart';
import 'package:aws_docs/pages/cert_detail_page.dart';
import 'package:aws_docs/pages/cert_exam_page.dart';
import 'package:aws_docs/pages/exam/exam_bits.dart';
import 'package:aws_docs/pages/exam_page.dart';
import 'package:aws_docs/pages/feedback_page.dart';
import 'package:aws_docs/pages/home/home_header.dart';
import 'package:aws_docs/pages/home_page.dart';
import 'package:aws_docs/pages/notices_page.dart';
import 'package:aws_docs/theme/app_theme.dart';
import 'package:aws_docs/theme/theme_scope.dart';
import 'package:aws_docs/widgets/badges.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget w) => ThemeScope(
    isDark: false,
    toggle: () {},
    child: MaterialApp(theme: AppTheme.light, home: w));

Question _q(String id) => Question(
    id: id,
    examGuideTaskId: 't',
    skill: '개념',
    stem: '지문 $id',
    options: const ['가', '나'],
    correct: 0,
    explanation: '해설',
    wrongExplanations: const {},
    sources: const [],
    verified: true);

QuestionBank _bank(int n) => QuestionBank(
    examGuideTaskId: 't',
    taskTitle: 't',
    certCode: 'CLF-C02',
    domain: 1,
    questions: [for (var k = 0; k < n; k++) _q('q$k')]);

void _size(WidgetTester tester, double w) {
  tester.view.physicalSize = Size(w, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(rootBundle.clear);

  testWidgets('AG-31 첫 문항의 플래그는 왼쪽에 붙고 둘째부터 간격을 둔다', (tester) async {
    _size(tester, 900);
    final at = DateTime(2026, 6, 6);
    await tester.pumpWidget(_app(Scaffold(
        body: ExamView(
            bank: _bank(2),
            certId: 'CLF-C02',
            taskId: 't',
            startedAt: at,
            durationSec: 600,
            now: () => at,
            onFinished: (_) {}))));
    await tester.pump();
    Finder btn(String l) => find.widgetWithText(SecondaryButton, l);
    expect(tester.getTopLeft(btn('플래그')).dx, Gap.xl);
    await tester.tap(find.text('다음'));
    await tester.pump();
    expect(tester.getTopLeft(btn('플래그')).dx - tester.getTopRight(btn('이전')).dx,
        Gap.sm);
  });

  testWidgets('AG-26 총점은 본문색·고정폭 숫자다', (tester) async {
    await tester.pumpWidget(_app(Scaffold(
        body: SingleChildScrollView(
            child: ResultsView(bank: _bank(2), picked: const {0: 1})))));
    final s = tester.widget<Text>(find.textContaining('0 / 2')).style!;
    expect(s.color, AppColors.light.text);
    expect(s.fontFeatures, contains(const FontFeature.tabularFigures()));
  });

  testWidgets('AG-26 신고는 개념 줄과 같은 줄에 놓인다', (tester) async {
    await tester.pumpWidget(_app(Scaffold(
        body: SingleChildScrollView(
            child: ResultsView(
                bank: _bank(1),
                picked: const {0: 1},
                onOpenStudy: (_, _) {},
                onReport: (_, _) {})))));
    final y = tester.getCenter(find.text('→ 학습문서')).dy;
    expect(tester.getCenter(find.text('신고')).dy, closeTo(y, 8));
  });

  testWidgets('AG-26 대조군: 정답 카드에서도 신고할 수 있다', (tester) async {
    await tester.pumpWidget(_app(Scaffold(
        body: SingleChildScrollView(
            child: ResultsView(
                bank: _bank(1), picked: const {0: 0}, onReport: (_, _) {})))));
    expect(find.text('신고'), findsOneWidget);
    expect(find.text('→ 학습문서'), findsNothing);
  });

  group('AG-27 시작 화면', () {
    Future<void> open(WidgetTester tester, double w) async {
      _size(tester, w);
      await tester.pumpWidget(_app(CertExamPage(cert: certByCode('CLF-C02')!)));
      for (var i = 0; i < 60 && find.text('시작').evaluate().isEmpty; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    testWidgets('도메인 이름과 비중을 적는다', (tester) async {
      await open(tester, 390);
      expect(find.textContaining('클라우드 개념 24%'), findsOneWidget);
      expect(find.textContaining('D1 24'), findsNothing);
    });

    for (final (w, want) in [(390.0, 390 - Gap.xl * 2), (1200.0, 220.0)]) {
      testWidgets('폭 $w 의 시작 버튼은 $want', (tester) async {
        await open(tester, w);
        expect(tester.getSize(find.widgetWithText(PrimaryButton, '시작')).width,
            want);
      });
    }
  });

  test('AG-27 약점 근거: 기본 가중보다 높은 Task 만 높은 순으로 셋', () {
    expect(topWeakTaskIds({'a': 1, 'b': 9, 'c': 5, 'd': 3, 'e': 4}, floor: 1),
        ['b', 'c', 'e']);
    expect(topWeakTaskIds({'a': 1}, floor: 1), isEmpty);
  });

  group('AG-25 의견', () {
    Future<void> open(WidgetTester tester, {String? qid}) async {
      await tester.pumpWidget(_app(FeedbackPage(
          service: FeedbackService(FakeCloudStore(), FakeAuthService()),
          initialContext:
              qid == null ? null : FeedbackContext(questionId: qid))));
      await tester.pump();
    }

    testWidgets('로그인 전에도 신고 대상을 알린다', (tester) async {
      await open(tester, qid: 'clf-t1-1-q1');
      expect(find.textContaining('clf-t1-1-q1'), findsOneWidget);
    });
    testWidgets('대조군: 대상이 없으면 적지 않는다', (tester) async {
      await open(tester);
      expect(find.textContaining('대상 문항'), findsNothing);
      expect(find.byType(FilledButton), findsOneWidget);
    });
    testWidgets('버튼은 작은 반경이고 탭 영역이 48 이상이다', (tester) async {
      await open(tester);
      final b = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(b.style?.shape?.resolve({}),
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.sm)));
      expect(tester.getSize(find.byType(FilledButton)).height,
          greaterThanOrEqualTo(48));
    });
  });

  testWidgets('AG-33 새 공지 배지는 공용 배지(full)다', (tester) async {
    await tester.pumpWidget(_app(const Scaffold(
        body: NoticeCard(
            isNew: true,
            notice:
                Notice(id: 'a', date: '2026-11-30', title: 't', body: 'b')))));
    expect(find.widgetWithText(AppBadge, '새 공지'), findsOneWidget);
  });

  test('AG-33 할 일 배너 문구가 짧다', () {
    expect(dueBannerToday(2), '오늘 2개');
    expect(dueBannerOverdue(1), '밀림 1개');
  });

  group('AG-24a 메뉴', () {
    for (final (w, tip) in [(390.0, '메뉴'), (1280.0, '설정')]) {
      testWidgets('$tip — 헤더를 덮지 않고 초기화 아이콘이 빨강이 아니다', (tester) async {
        _size(tester, w);
        await tester.pumpWidget(_app(Scaffold(
            appBar: HomeHeader(onNav: {'자격증': () {}}, onResetAll: () {}))));
        final menu = tester.widget<PopupMenuButton<String>>(
            find.byWidgetPredicate(
                (x) => x is PopupMenuButton<String> && x.tooltip == tip));
        expect(menu.position, PopupMenuPosition.under);
        expect(menu.color, AppColors.light.surface);
        expect(menu.surfaceTintColor, Colors.transparent);
        await tester.tap(find.byTooltip(tip));
        await tester.pumpAndSettle();
        expect(tester.widget<Icon>(find.byIcon(Icons.delete_outline)).color,
            AppColors.light.textMuted);
      });
    }
  });

  test('AG-32 좁은 폭의 상세 제목은 접두사를 뺀다', () {
    const full = 'AWS Certified Solutions Architect – Associate';
    expect(certHeaderTitle(full, 390), 'Solutions Architect – Associate');
    expect(certHeaderTitle(full, 900), full);
  });

  test('AG-29 요약 문구는 합니다체다', () {
    final s =
        File('lib/pages/cert_detail/summary_section.dart').readAsStringSync();
    expect(s, contains('비공식 학습 요약본'), reason: '대조군');
    expect(s, isNot(contains('확인하세요')));
  });
}
