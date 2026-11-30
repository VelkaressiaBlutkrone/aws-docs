// 풀이 화면의 스크롤 위치 가드 (2026-11-30 실제 빌드에서 발견).
//
// 문항과 결과가 같은 자리의 같은 스크롤 뷰라 위치가 이어졌다 — 긴 해설을 끝까지 내려
// 「다음」을 누르면 다음 지문의 위쪽이, 「결과 보기」를 누르면 점수가 화면 밖이었다.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aws_docs/content/quiz_widgets.dart';
import 'package:aws_docs/models/question.dart';
import 'package:aws_docs/pages/exam_page.dart';
import 'package:aws_docs/pages/quiz_page.dart';
import 'package:aws_docs/theme/app_theme.dart';

final _long = '긴 해설 ' * 400;

QuestionBank _bank() => QuestionBank(
      examGuideTaskId: 'clf-t1-1',
      taskTitle: 'T',
      certCode: 'CLF-C02',
      domain: 1,
      questions: [
        for (var i = 1; i <= 2; i++)
          Question(
              id: 'q$i',
              examGuideTaskId: 'clf-t1-1',
              stem: '문항 $i 지문 ${'길다 ' * 200}',
              options: ['보기 $i 가', '보기 $i 나'],
              correct: 0,
              explanation: _long,
              wrongExplanations: {1: _long},
              sources: const [],
              verified: true),
      ],
    );

Future<void> _pump(WidgetTester tester, Widget w) async {
  tester.view.physicalSize = const Size(500, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: Scaffold(body: w)));
  await tester.pump();
}

double _offset(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump();
}

void main() {
  testWidgets('연습: 다음 문항과 결과는 위에서 시작한다', (tester) async {
    await _pump(tester, QuizView(bank: _bank(), certId: 'CLF-C02'));
    await _tap(tester, find.text('보기 1 나'));
    await _tap(tester, find.text('확인'));
    await tester.ensureVisible(find.text('다음'));
    await tester.pump();
    expect(_offset(tester), greaterThan(100), reason: '대조군: 아래로 내려와 있다');
    await _tap(tester, find.text('다음'));
    expect(_offset(tester), 0, reason: '다음 지문은 처음부터 읽는다');

    await _tap(tester, find.text('보기 2 나'));
    await _tap(tester, find.text('확인'));
    await _tap(tester, find.text('결과 보기'));
    expect(_offset(tester), 0, reason: '점수가 먼저 보인다');
    expect(tester.getTopLeft(find.text('결과')).dy, inInclusiveRange(0, 700));
  });

  testWidgets('연습: 「확인」은 자리를 옮기지 않는다', (tester) async {
    await _pump(tester, QuizView(bank: _bank(), certId: 'CLF-C02'));
    await _tap(tester, find.text('보기 1 나'));
    await tester.ensureVisible(find.text('확인'));
    await tester.pump();
    final before = _offset(tester);
    expect(before, greaterThan(0), reason: '대조군');
    await tester.tap(find.text('확인'));
    await tester.pump();
    expect(_offset(tester), before, reason: '해설은 보던 자리 아래에 열린다');
  });

  testWidgets('시험: 문항 이동과 결과는 위에서 시작하고 선택은 자리를 지킨다', (tester) async {
    final start = DateTime(2026, 11, 30);
    await _pump(
        tester,
        ExamView(
          bank: _bank(),
          certId: 'CLF-C02',
          taskId: 'clf-t1-1',
          startedAt: start,
          durationSec: 600,
          now: () => start,
        ));
    await tester.ensureVisible(find.text('보기 1 나'));
    await tester.pump();
    final before = _offset(tester);
    expect(before, greaterThan(0), reason: '대조군');
    await tester.tap(find.byType(OptionTile).last);
    await tester.pump();
    expect(_offset(tester), before);
    await _tap(tester, find.text('다음'));
    expect(_offset(tester), 0);
    await _tap(tester, find.text('보기 2 나'));
    await _tap(tester, find.text('제출'));
    await tester.pumpAndSettle();
    expect(find.text('결과'), findsOneWidget);
    expect(_offset(tester), 0);
    await tester.pumpWidget(const SizedBox());
  });
}
