// 일정 화면 세부 — 2026-11-30 리뷰 AG-23·AG-29·AG-30.
import 'package:aws_docs/data/cert_lookup.dart';
import 'package:aws_docs/data/content_index.dart';
import 'package:aws_docs/data/plan_progress_store.dart';
import 'package:aws_docs/data/plan_scheduler.dart';
import 'package:aws_docs/models/study_plan.dart';
import 'package:aws_docs/pages/plan/plan_agenda.dart';
import 'package:aws_docs/pages/plan/plan_create_form.dart';
import 'package:aws_docs/pages/plan/plan_list_view.dart';
import 'package:aws_docs/theme/app_theme.dart';
import 'package:aws_docs/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget w) =>
    MaterialApp(theme: AppTheme.light, home: Scaffold(body: w));

PlanItem _item(String id, PlanItemType type, {String date = '2026-06-10'}) =>
    PlanItem(id: id, dateIso: date, type: type, phase: PlanPhase.learn);

StudyPlan _plan() => StudyPlan(
      id: 'p',
      certCode: 'CLF-C02',
      startIso: '2026-06-10',
      endIso: '2026-06-11',
      mode: PlanMode.period,
      createdIso: '2026-06-10',
      items: [_item('late', PlanItemType.mockExam)],
    );

Widget _agenda(String today) => _app(PlanAgenda(
    cert: certByCode('CLF-C02')!,
    plan: _plan(),
    today: today,
    onEdit: () {},
    onChanged: (_) {},
    backend: MemoryBackend()));

void main() {
  testWidgets('밀린 항목은 주의색이다(빨강이 아니다)', (tester) async {
    await tester.pumpWidget(_agenda('2026-06-11'));
    await tester.pumpAndSettle();
    final label = tester.widget<Text>(find.text('밀림'));
    expect(label.style?.color, AppColors.light.warningText);
    final colors = tester
        .widgetList<Container>(find.ancestor(
            of: find.text('밀림'), matching: find.byType(Container)))
        .map((w) => (w.decoration as BoxDecoration?)?.color);
    expect(colors, contains(AppColors.light.warningWeak));
    expect(colors, isNot(contains(AppColors.light.wrongWeak)));
  });

  testWidgets('대조군: 밀리지 않은 항목에는 표시가 없다', (tester) async {
    await tester.pumpWidget(_agenda('2026-06-10'));
    await tester.pumpAndSettle();
    expect(find.text('밀림'), findsNothing);
    expect(find.text('모의고사'), findsWidgets);
  });

  test('유형별 개수 문구는 있는 유형만 정해진 순서로 적는다', () {
    expect(
        planTypeCounts([
          _item('a', PlanItemType.mockExam),
          _item('b', PlanItemType.doc),
          _item('c', PlanItemType.doc),
        ]),
        '문서 학습 2 · 모의고사 1');
    expect(planTypeCounts(const []), '');
  });

  testWidgets('만들기 미리보기에 유형별 개수가 있고 합이 총계와 같다', (tester) async {
    await tester.pumpWidget(_app(PlanCreateForm(
        cert: certByCode('CLF-C02')!, today: '2026-06-10', onSaved: (_) {})));
    final total = buildPlan(
            planId: 'x',
            content: contentFor('CLF-C02'),
            startIso: '2026-06-10',
            endIso: addDays('2026-06-10', 14),
            mode: PlanMode.examDate)
        .items;
    expect(find.text('미리보기 · 총 ${total.length}개 항목'), findsOneWidget);
    expect(find.text(planTypeCounts(total)), findsOneWidget);
  });

  testWidgets('빈 목록은 EmptyView 로 알리고 추가 버튼은 하나다', (tester) async {
    final b = MemoryBackend();
    await tester.pumpWidget(_app(PlanListView(
        plans: const [],
        progress: PlanProgressStore(backend: b),
        history: const [],
        today: '2026-06-10',
        onOpen: (_) {},
        onCreate: () {})));
    expect(find.byType(EmptyView), findsOneWidget);
    expect(find.text('아직 일정이 없습니다'), findsOneWidget);
    expect(find.text('+ 일정 추가'), findsOneWidget);
  });

  testWidgets('기간이 끝난 안내는 합니다체다', (tester) async {
    await tester.pumpWidget(_agenda('2026-07-01'));
    await tester.pumpAndSettle();
    expect(find.textContaining('학습 기간이 종료됐습니다'), findsOneWidget);
    expect(find.textContaining('하세요'), findsNothing);
  });

  test('빡빡한 일정 경고는 합니다체다', () {
    final w = buildPlan(
            planId: 'x',
            content: contentFor('CLF-C02'),
            startIso: '2026-06-10',
            endIso: '2026-06-11',
            mode: PlanMode.examDate)
        .warnings;
    expect(w.join(), contains('빡빡합니다'));
    expect(w.join(), isNot(contains('세요')));
  });
}
