// 모바일 가독성 가드 (2026-11-30 UI/UX 리뷰 AG-06·AG-09a·AG-12a·AG-21).
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aws_docs/content/markdown_parser.dart';
import 'package:aws_docs/content/study_markdown_view.dart';
import 'package:aws_docs/data/cert_lookup.dart';
import 'package:aws_docs/data/study_plan_store.dart';
import 'package:aws_docs/models/study_plan.dart';
import 'package:aws_docs/pages/plan/plan_agenda.dart';
import 'package:aws_docs/pages/quiz_page.dart';
import 'package:aws_docs/theme/app_theme.dart';
import 'package:aws_docs/theme/theme_scope.dart';

const _front = '---\ntitle: T\n---\n';

Future<void> _pumpMd(WidgetTester tester, String md, double width) async {
  tester.view.physicalSize = Size(width, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: StudyMarkdownView(blocks: parseStudyDoc('$_front$md').blocks),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

const _short = '''
| 가 | 나 | 다 |
|---|---|---|
| 갑 | 을 | 짧은 낱말 여럿 으로 된 긴 설명 문장 이 여기 들어 갑니다 |
''';

const _wide = '''
| 하나 | 둘 | 셋 | 넷 |
|---|---|---|---|
| AAAAAAAAAAAA | BBBBBBBBBBBB | CCCCCCCCCCCC | DDDDDDDDDDDD |
''';

void main() {
  group('표', () {
    testWidgets('낱말이 들어가면 좁은 화면 폭에 맞춘다(가로 스크롤 없음)', (tester) async {
      await _pumpMd(tester, _short, 390);
      expect(tester.getSize(find.byType(Table)).width, lessThanOrEqualTo(342));
      expect(find.text('표를 좌우로 밀어 볼 수 있습니다.'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('긴 열이 짧은 열보다 넓다', (tester) async {
      await _pumpMd(tester, _short, 390);
      final first = tester.getTopLeft(find.text('가')).dx;
      final second = tester.getTopLeft(find.text('나')).dx;
      final third = tester.getTopLeft(find.text('다')).dx;
      final right = tester.getTopRight(find.byType(Table)).dx;
      expect(right - third, greaterThan((second - first) * 1.5));
    });

    testWidgets('낱말이 안 들어가면 가로 스크롤하고 안내와 스크롤바를 보인다', (tester) async {
      await _pumpMd(tester, _wide, 390);
      expect(tester.getSize(find.byType(Table)).width, greaterThan(342));
      expect(find.text('표를 좌우로 밀어 볼 수 있습니다.'), findsOneWidget);
      expect(
          tester.widget<Scrollbar>(find.byType(Scrollbar)).thumbVisibility, isTrue);
    });

    testWidgets('넓은 화면은 지금처럼 균등 폭이다', (tester) async {
      await _pumpMd(tester, _short, 1100);
      final a = tester.getTopLeft(find.text('가')).dx;
      final b = tester.getTopLeft(find.text('나')).dx;
      final c = tester.getTopLeft(find.text('다')).dx;
      expect(b - a, closeTo(c - b, 1));
    });

    testWidgets('실제 학습문서를 좁은 폭에 그려도 표가 넘치지 않는다', (tester) async {
      final raw = File('assets/content/saa/saa-t1-1.md').readAsStringSync();
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
              child: StudyMarkdownView(blocks: parseStudyDoc(raw).blocks)),
        ),
      ));
      expect(find.byType(Table), findsWidgets, reason: '대조군: 표가 있다');
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('출처 URL 은 밑줄이 있고 누를 수 있다', (tester) async {
    await _pumpMd(tester, '1. 문서 — https://docs.aws.amazon.com/iam/ (확인)', 800);
    TextSpan? link;
    for (final rt in tester.widgetList<RichText>(find.byType(RichText))) {
      rt.text.visitChildren((s) {
        if (s is TextSpan && (s.text ?? '').startsWith('https://')) link = s;
        return true;
      });
    }
    expect(link, isNotNull, reason: '대조군: URL 조각이 그려졌다');
    expect(link!.recognizer, isA<TapGestureRecognizer>());
    expect(link!.style?.decoration, TextDecoration.underline);
  });

  group('일정 머리글', () {
    Future<void> pump(WidgetTester tester, double w,
        {VoidCallback? onEdit, VoidCallback? onDelete}) async {
      tester.view.physicalSize = Size(w, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ThemeScope(
        isDark: false,
        toggle: () {},
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: PlanAgenda(
              cert: certByCode('CLF-C02')!,
              plan: const StudyPlan(
                id: 'p',
                certCode: 'CLF-C02',
                startIso: '2026-11-30',
                endIso: '2026-12-16',
                mode: PlanMode.examDate,
                createdIso: '2026-11-30',
                items: [
                  PlanItem(
                      id: 'i',
                      dateIso: '2026-11-30',
                      type: PlanItemType.doc,
                      phase: PlanPhase.learn,
                      refId: 'clf-t1-1')
                ],
              ),
              today: '2026-11-30',
              onEdit: onEdit ?? () {},
              onChanged: (_) {},
              onDelete: onDelete ?? () {},
              backend: MemoryBackend(),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('좁은 화면에서도 진행 문구가 잘리지 않는다', (tester) async {
      await pump(tester, 412);
      final p = tester.renderObject<RenderBox>(find.text('진행 0/1 (0%)'));
      final text = tester.widget<RichText>(find.descendant(
          of: find.text('진행 0/1 (0%)'), matching: find.byType(RichText)));
      final need = (TextPainter(
              text: text.text, textDirection: TextDirection.ltr, maxLines: 1)
            ..layout())
          .width;
      expect(p.size.width, greaterThanOrEqualTo(need - 0.5));
      expect(tester.takeException(), isNull);
    });

    testWidgets('좁은 화면의 나머지 동작은 더보기 메뉴에 있다', (tester) async {
      var edited = 0, deleted = 0;
      await pump(tester, 412,
          onEdit: () => edited++, onDelete: () => deleted++);
      expect(find.text('재분배'), findsNothing);
      Future<void> pick(String label) async {
        await tester.tap(find.byTooltip('일정 더보기'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      await pick('다시 만들기');
      await pick('일정 삭제');
      expect((edited, deleted), (1, 1));
      await tester.tap(find.byTooltip('일정 더보기'));
      await tester.pumpAndSettle();
      expect(find.text('재분배'), findsOneWidget);
    });

    testWidgets('넓은 화면은 버튼을 그대로 펼친다', (tester) async {
      await pump(tester, 900);
      expect(find.text('재분배'), findsOneWidget);
      expect(find.byTooltip('일정 더보기'), findsNothing);
    });
  });

  test('풀이 화면은 위에서 시작한다 — 해설이 열려도 지문이 튀지 않는다', () {
    expect(QuizView, isNotNull);
    for (final (f, anchor) in const [
      ('lib/pages/quiz_page.dart', 'child: QuizView('),
      ('lib/pages/exam_page.dart', 'child: ExamView('),
      ('lib/pages/cert_exam_page.dart', 'child: ExamView('),
      ('lib/pages/review_page.dart', 'child: QuizView('),
    ]) {
      final s = File(f).readAsStringSync();
      final i = s.indexOf(anchor);
      expect(i, greaterThan(0), reason: '대조군: $f');
      final before = s.substring(i - 220, i);
      expect(before, contains('Alignment.topCenter'), reason: f);
    }
  });
}
