// 사실과 다른 표기 가드 (2026-11-30 UI/UX 리뷰 AG-08·AG-10·AG-15b·AG-19·AG-29).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:aws_docs/data/cert_lookup.dart';
import 'package:aws_docs/data/content_index.dart';
import 'package:aws_docs/data/history_store.dart';
import 'package:aws_docs/data/mock_exam.dart';
import 'package:aws_docs/models/attempt_record.dart';
import 'package:aws_docs/pages/report_page.dart';
import 'package:aws_docs/theme/app_theme.dart';
import 'package:aws_docs/theme/theme_scope.dart';

Widget _wrap(Widget child) => ThemeScope(
      isDark: false,
      toggle: () {},
      child: MaterialApp(theme: AppTheme.light, home: child),
    );

void main() {
  setUp(rootBundle.clear);

  group('Task 연습·시험의 문항 수 표기', () {
    test('풀이 차출 수보다 크면 실제 출제 수를 앞세운다', () {
      expect(taskSampleLabel(15), '15문항 중 $taskSampleCount문항');
    });

    test('풀이 차출 수 이하면 전부 출제하므로 그 수만 적는다', () {
      expect(taskSampleLabel(taskSampleCount), '$taskSampleCount문항');
      expect(taskSampleLabel(3), '3문항');
    });

    test('학습문서 버튼이 전체 문항 수나 CLF 시간을 약속하지 않는다', () {
      final s = File('lib/pages/study_doc_page.dart').readAsStringSync();
      expect(s, contains('taskSampleLabel(entry.questionCount)'));
      expect(s, isNot(contains(r'(${entry.questionCount}문항')));
      expect(s, isNot(contains('examDurationSec')),
          reason: '자격증 시간을 모르는 화면이 분을 어림하지 않는다');
    });
  });

  group('Task 번호', () {
    test('대조군: 등재된 자격증이 여럿이다', () {
      expect(kContentIndex.length, greaterThan(5));
    });

    test('모든 자격증에서 자격증 접두사 없이 번호만 남는다', () {
      for (final e in kContentIndex.values.expand((l) => l)) {
        expect(taskNumberLabel(e.taskId), matches(RegExp(r'^\d+\.\d+$')),
            reason: e.taskId);
      }
      expect(taskNumberLabel('saa-t3-5'), '3.5');
      expect(taskNumberLabel('clf-t1-1'), '1.1');
    });

    test('자격증 상세가 그 라벨을 쓴다', () {
      final s = File('lib/pages/cert_detail/learning_content_section.dart')
          .readAsStringSync();
      expect(s, contains('taskNumberLabel(e.taskId)'));
      expect(s, isNot(contains("replaceAll('clf-t'")));
    });
  });

  testWidgets('약점 리포트 요약은 정답 수와 응시 수를 구분해 적는다', (tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final ids = [for (var i = 1; i <= 6; i++) 'clf-t1-1-q$i'];
    final b = MemoryBackend();
    HistoryStore(backend: b).add(AttemptRecord(
      certId: 'CLF-C02',
      examId: 'practice:clf-t1-1',
      mode: 'practice',
      date: '2026-11-30T00:00:00.000Z',
      correct: 4,
      total: 6,
      presentedQuestionIds: ids,
      wrongQuestionIds: ids.take(2).toList(),
      flaggedQuestionIds: const [],
      durationSpentSec: 10,
    ));
    await tester.pumpWidget(
        _wrap(ReportPage(cert: certByCode('CLF-C02')!, backend: b)));
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    expect(find.text('정답 4 / 응시 6문항'), findsOneWidget);
    expect(find.textContaining('응시 4/6'), findsNothing);
  });

  group('초기화 문구가 지워지는 것을 빠뜨리지 않는다', () {
    for (final f in const ['review_page', 'report_page', 'home_page']) {
      test('$f — 학습 일정과 열람 기록', () {
        final s = File('lib/pages/$f.dart').readAsStringSync();
        final at = s.indexOf('학습 기록 초기화');
        expect(at, greaterThan(0), reason: '대조군: 초기화 창을 찾았다');
        final message = s.substring(at, at + 400);
        expect(message, contains('학습 일정'));
        expect(message, contains('열람 기록'));
      });
    }
  });

  test('Android 에서도 재생되므로 「웹에서만」이라고 적지 않는다', () {
    final s = File('lib/pages/cert_audio_page.dart').readAsStringSync();
    expect(s, isNot(contains('웹에서만')));
    expect(s, contains('이 환경에서는 오디오를 재생할 수 없습니다.'));
  });
}
