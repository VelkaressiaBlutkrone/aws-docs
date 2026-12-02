import 'dart:convert';
import 'dart:io';

import 'package:aws_docs/content/question_text.dart';
import 'package:aws_docs/content/quiz_widgets.dart';
import 'package:aws_docs/models/question.dart';
import 'package:aws_docs/pages/exam_page.dart';
import 'package:aws_docs/pages/quiz_page.dart';
import 'package:aws_docs/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 문항의 백틱을 코드 글꼴로 그린다(2026-11-30, 공개 문항 77개).
/// 문항 JSON 은 그대로 두고 화면에서만 가른다.
void main() {
  group('questionSpans', () {
    test('코드 조각을 가르고 백틱을 뺀다', () {
      expect(_parts('쓴다 `a:B` 와 `c`.'),
          [('쓴다 ', false), ('a:B', true), (' 와 ', false), ('c', true), ('.', false)]);
    });
    test('백틱이 없으면 한 조각', () => expect(_parts('평문'), [('평문', false)]));
    test('짝이 없는 백틱과 빈 쌍은 글자로 둔다', () {
      expect(_parts('a ` b'), [('a ` b', false)]);
      expect(_parts('a `` b'), [('a `` b', false)]);
    });
    test('굵게·URL 은 해석하지 않는다', () {
      const s = '**굵게** https://aws.amazon.com';
      expect(_parts(s), [(s, false)]);
    });
  });

  test('실제 문항: 모든 백틱이 짝을 이뤄 화면에 남지 않는다', () {
    var hit = 0;
    for (final f in Directory('assets/content')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.questions.json'))) {
      final qs = (jsonDecode(f.readAsStringSync()) as Map)['questions'] as List;
      for (final q in qs) {
        final all = <String>[
          q['stem'],
          q['explanation'],
          ...(q['options'] as List).cast<String>(),
          ...((q['wrongExplanations'] as Map?) ?? {}).values.cast<String>(),
        ];
        for (final s in all.where((s) => s.contains('`'))) {
          hit++;
          expect(stripInlineCode(s), isNot(contains('`')), reason: '${q['id']}');
        }
      }
    }
    expect(hit, greaterThan(100), reason: '대조군: 백틱 문항을 실제로 읽었다');
  });

  testWidgets('보기: 백틱이 안 보이고 코드 조각은 고정폭, 라벨은 평문', (tester) async {
    final h = tester.ensureSemantics();
    await tester.pumpWidget(_app(const OptionTile(
        text: '`s3:GetObject` 허용',
        selected: false,
        state: OptState.idle,
        onTap: null)));
    _expectCode(tester, 's3:GetObject');
    expect(find.bySemanticsLabel('s3:GetObject 허용'), findsOneWidget);
    h.dispose();
  });

  testWidgets('해설 상자', (tester) async {
    await tester.pumpWidget(_app(const ExplainBox(
        bg: Colors.white, bar: Colors.black, label: '해설', text: '`kms:Decrypt` 필요')));
    _expectCode(tester, 'kms:Decrypt');
  });

  testWidgets('연습 러너: 지문·보기·해설', (tester) async {
    await tester.pumpWidget(
        _app(QuizView(bank: _bank, certId: 'CLF-C02'), scroll: false));
    await tester.pump();
    for (final code in ['stem:Code', 'opt:Right']) {
      _expectCode(tester, code);
    }
    await tester.tap(find.byType(OptionTile).last);
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pump();
    _expectCode(tester, 'exp:Code');
    _expectCode(tester, 'wrong:Code');
  });

  testWidgets('시험 러너: 지문·보기', (tester) async {
    final at = DateTime(2026, 6, 6);
    await tester.pumpWidget(_app(
        ExamView(
            bank: _bank,
            certId: 'CLF-C02',
            taskId: 't',
            startedAt: at,
            durationSec: 600,
            now: () => at.add(const Duration(seconds: 5)),
            onFinished: (_) {}),
        scroll: false));
    await tester.pump();
    _expectCode(tester, 'stem:Code');
    _expectCode(tester, 'opt:Right');
  });

  testWidgets('결과 카드: 지문·답·해설·오답 근거', (tester) async {
    await tester.pumpWidget(_app(ResultsView(bank: _bank, picked: const {0: 1})));
    for (final code in [
      'stem:Code', 'opt:Right', 'opt:Wrong', 'exp:Code', 'wrong:Code'
    ]) {
      _expectCode(tester, code);
    }
  });
}

List<(String, bool)> _parts(String s) =>
    [for (final p in questionSpans(s)) (p.text, p.code)];

Widget _app(Widget w, {bool scroll = true}) => MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: scroll ? SingleChildScrollView(child: w) : w));

void _expectCode(WidgetTester tester, String code) {
  var found = false;
  for (final r in tester.widgetList<RichText>(find.byType(RichText))) {
    expect(r.text.toPlainText(), isNot(contains('`')));
    r.text.visitChildren((s) {
      if (s is TextSpan && s.text == code) {
        expect(s.style?.fontFamily, AppTheme.monoFamily);
        found = true;
      }
      return true;
    });
  }
  expect(found, isTrue, reason: '$code 조각이 없다');
}

const _bank = QuestionBank(
  examGuideTaskId: 't',
  taskTitle: 't',
  certCode: 'CLF-C02',
  domain: 1,
  questions: [
    Question(
        id: 'q1',
        examGuideTaskId: 't',
        stem: '지문 `stem:Code` 는?',
        options: ['`opt:Right` 정답', '`opt:Wrong` 오답'],
        correct: 0,
        explanation: '해설 `exp:Code`.',
        wrongExplanations: {1: '근거 `wrong:Code`.'},
        sources: [],
        verified: true),
  ],
);
