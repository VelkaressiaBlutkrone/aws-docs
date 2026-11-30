import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aws_docs/data/cert_lookup.dart';
import 'package:aws_docs/data/plan_progress_store.dart';
import 'package:aws_docs/data/study_plan_store.dart';
import 'package:aws_docs/models/study_plan.dart';
import 'package:aws_docs/pages/plan_page.dart';
import 'package:aws_docs/pages/plan/plan_agenda.dart';
import 'package:aws_docs/theme/app_theme.dart';
import 'package:aws_docs/theme/theme_scope.dart';

Widget _host(KvBackend backend, String code) => ThemeScope(
      isDark: false,
      toggle: () {},
      child: MaterialApp(
        theme: AppTheme.light,
        home: PlanPage(cert: certByCode(code)!, backend: backend),
      ),
    );

Widget _agendaHost(KvBackend backend, StudyPlan plan) => ThemeScope(
      isDark: false,
      toggle: () {},
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: PlanAgenda(
            cert: certByCode('CLF-C02')!,
            plan: plan,
            today: '2026-06-10',
            onEdit: () {},
            onChanged: (_) {},
            backend: backend,
          ),
        ),
      ),
    );

StudyPlan _plan({String label = '1주차', List<PlanItem> items = const []}) =>
    StudyPlan(
      id: '',
      label: label,
      certCode: 'CLF-C02',
      startIso: '2026-06-10',
      endIso: '2026-06-24',
      mode: PlanMode.period,
      createdIso: '2026-06-10',
      items: items,
    );

void main() {
  testWidgets('일정 없으면 목록에 "일정 추가"', (tester) async {
    await tester.pumpWidget(_host(MemoryBackend(), 'CLF-C02'));
    await tester.pump();
    expect(find.text('+ 일정 추가'), findsOneWidget);
  });

  testWidgets('"일정 추가" 탭 → 생성 폼', (tester) async {
    await tester.pumpWidget(_host(MemoryBackend(), 'CLF-C02'));
    await tester.pump();
    await tester.tap(find.text('+ 일정 추가'));
    await tester.pump();
    expect(find.text('학습 일정 만들기'), findsOneWidget);
  });

  testWidgets('일정 추가 후 카드 노출 + 탭하면 어젠다', (tester) async {
    final b = MemoryBackend();
    StudyPlanStore(backend: b).add(_plan(label: '1주차'));
    await tester.pumpWidget(_host(b, 'CLF-C02'));
    await tester.pump();
    expect(find.text('1주차'), findsOneWidget);
    await tester.tap(find.text('1주차'));
    await tester.pump();
    expect(find.text('다시 만들기'), findsOneWidget);
  });

  testWidgets('어젠다 체크박스 → PlanProgressStore 영속 + 진행률', (tester) async {
    final b = MemoryBackend();
    StudyPlanStore(backend: b).add(_plan(label: '1주차', items: const [
      PlanItem(
          id: 'i0',
          dateIso: '2026-06-15',
          type: PlanItemType.doc,
          phase: PlanPhase.learn),
    ]));
    await tester.pumpWidget(_host(b, 'CLF-C02'));
    await tester.pump();
    await tester.tap(find.text('1주차'));
    await tester.pump();
    expect(find.text('진행 0/1 (0%)'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();

    final saved = StudyPlanStore(backend: b).plansFor('CLF-C02').first;
    expect(PlanProgressStore(backend: b).donePlan(saved.id),
        contains(saved.items.first.id));
    expect(find.text('진행 1/1 (100%)'), findsOneWidget);
  });

  testWidgets('일정 삭제 → 목록 제거 + 진행 초기화', (tester) async {
    final b = MemoryBackend();
    StudyPlanStore(backend: b).add(_plan(label: '삭제대상', items: const [
      PlanItem(
          id: 'i0',
          dateIso: '2026-06-15',
          type: PlanItemType.doc,
          phase: PlanPhase.learn),
    ]));
    final planId = StudyPlanStore(backend: b).plansFor('CLF-C02').first.id;
    PlanProgressStore(backend: b).setDone(planId, 'i0', true);
    await tester.pumpWidget(_host(b, 'CLF-C02'));
    await tester.pump();
    await tester.tap(find.text('삭제대상'));
    await tester.pump();
    await tester.tap(find.byTooltip('일정 삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '삭제'));
    await tester.pumpAndSettle();
    expect(find.text('삭제대상'), findsNothing);
    expect(StudyPlanStore(backend: b).plansFor('CLF-C02'), isEmpty);
    expect(PlanProgressStore(backend: b).donePlan(planId), isEmpty);
  });

  testWidgets('일정 삭제는 확인을 받고, 취소하면 일정과 진행이 남는다', (tester) async {
    final b = MemoryBackend();
    StudyPlanStore(backend: b).add(_plan(label: '남길 일정', items: const [
      PlanItem(
          id: 'i0',
          dateIso: '2026-06-15',
          type: PlanItemType.doc,
          phase: PlanPhase.learn),
    ]));
    final plan = StudyPlanStore(backend: b).plansFor('CLF-C02').first;
    PlanProgressStore(backend: b).setDone(plan.id, plan.items.first.id, true);
    await tester.pumpWidget(_host(b, 'CLF-C02'));
    await tester.pump();
    await tester.tap(find.text('남길 일정'));
    await tester.pump();
    await tester.tap(find.byTooltip('일정 삭제'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.textContaining('남길 일정'), findsWidgets,
        reason: '무엇을 지우는지 확인 창에 적는다');
    await tester.tap(find.widgetWithText(TextButton, '취소'));
    await tester.pumpAndSettle();
    expect(StudyPlanStore(backend: b).plansFor('CLF-C02'), hasLength(1));
    expect(PlanProgressStore(backend: b).donePlan(plan.id),
        contains(plan.items.first.id));
  });

  testWidgets('재분배는 일정의 정체를 보존하고 날짜를 저장하며 이후 체크·삭제가 그 일정에 닿는다',
      (tester) async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    String day(int n) =>
        DateTime.parse(today).add(Duration(days: n)).toIso8601String().substring(0, 10);
    final b = MemoryBackend();
    StudyPlanStore(backend: b).add(StudyPlan(
      label: '수동 일정',
      certCode: 'CLF-C02',
      startIso: day(-10),
      endIso: day(10),
      mode: PlanMode.period,
      createdIso: day(-10),
      source: PlanSource.manual,
      planType: PlanItemType.doc,
      taskIds: const ['clf-t1-1'],
      items: [
        PlanItem(
            id: 'i0',
            dateIso: day(-5),
            type: PlanItemType.doc,
            phase: PlanPhase.learn,
            refId: 'clf-t1-1'),
      ],
    ));
    StudyPlan cur() => StudyPlanStore(backend: b).plansFor('CLF-C02').single;
    final before = cur();
    await tester.pumpWidget(_host(b, 'CLF-C02'));
    await tester.pump();
    await tester.tap(find.text('수동 일정'));
    await tester.pump();
    await tester.tap(find.text('재분배'));
    await tester.pump();

    final after = cur();
    expect(after.items.single.dateIso, today, reason: '재분배한 날짜가 저장돼야 한다');
    expect(after.toJson()..remove('items'), before.toJson()..remove('items'),
        reason: '항목 외의 모든 필드는 그대로다');

    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    final done = PlanProgressStore(backend: b).readAll();
    expect(done.keys, [before.id], reason: '빈 planId 로 새지 않는다');

    await tester.tap(find.byTooltip('일정 삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '삭제'));
    await tester.pumpAndSettle();
    expect(StudyPlanStore(backend: b).plansFor('CLF-C02'), isEmpty);
    expect(PlanProgressStore(backend: b).readAll(), isEmpty);
  });

  testWidgets('생성 폼·어젠다에서 뒤로 가면 목록으로 돌아온다(화면을 벗어나지 않는다)',
      (tester) async {
    final b = MemoryBackend();
    StudyPlanStore(backend: b).add(_plan(label: '1주차'));
    await tester.pumpWidget(_host(b, 'CLF-C02'));
    await tester.pump();

    Future<void> back() async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('+ 일정 추가'));
    await tester.pumpAndSettle();
    await back();
    expect(find.text('+ 일정 추가'), findsOneWidget);

    await tester.tap(find.text('1주차'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다시 만들기'));
    await tester.pumpAndSettle();
    expect(find.text('학습 일정 다시 만들기'), findsOneWidget);
    await back();
    expect(find.text('재분배'), findsOneWidget, reason: '폼 → 원래 어젠다');
    await back();
    expect(find.text('+ 일정 추가'), findsOneWidget, reason: '어젠다 → 목록');
  });

  testWidgets('「다시 만들기」는 일정을 늘리지 않고 교체하며 같은 항목의 완료를 잇는다',
      (tester) async {
    tester.view.physicalSize = const Size(900, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final b = MemoryBackend();
    StudyPlanStore(backend: b).add(_plan(label: '1주차', items: const [
      PlanItem(
          id: 'i0',
          dateIso: '2026-06-15',
          type: PlanItemType.doc,
          phase: PlanPhase.learn,
          refId: 'clf-t1-1'),
    ]));
    final old = StudyPlanStore(backend: b).plansFor('CLF-C02').single;
    PlanProgressStore(backend: b).setDone(old.id, old.items.single.id, true);
    await tester.pumpWidget(_host(b, 'CLF-C02'));
    await tester.pump();
    await tester.tap(find.text('1주차'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다시 만들기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('일정 저장'));
    await tester.pumpAndSettle();

    final now = StudyPlanStore(backend: b).plansFor('CLF-C02').single;
    expect(now.id, old.id);
    expect(now.items.length, greaterThan(1), reason: '새로 만든 항목으로 바뀌었다');
    expect(now.items.map((i) => i.id).toSet().length, now.items.length);
    final kept = now.items
        .where((i) => i.type == PlanItemType.doc && i.refId == 'clf-t1-1')
        .single;
    expect(PlanProgressStore(backend: b).readAll(), {
      old.id: {kept.id}
    });
    expect(find.text('재분배'), findsOneWidget, reason: '새 일정의 어젠다를 연다');
  });

  testWidgets('월 셀 탭 → 해당 날짜로 스크롤 (PlanAgenda 회귀 가드)',
      (tester) async {
    final backend = MemoryBackend();
    final items = <PlanItem>[
      for (var d = 10; d <= 24; d++)
        PlanItem(
            id: 'i$d',
            dateIso: '2026-06-${d.toString().padLeft(2, '0')}',
            type: PlanItemType.doc,
            phase: PlanPhase.learn),
    ];
    await tester.pumpWidget(_agendaHost(backend, _plan(items: items)));
    await tester.pumpAndSettle();

    ScrollableState bodyScrollable() => tester.state<ScrollableState>(
          find.descendant(
            of: find.byKey(const Key('plan-agenda-scroll')),
            matching: find.byType(Scrollable),
          ),
        );
    expect(bodyScrollable().position.pixels, 0);

    await tester.tap(find.byTooltip('월 보기'));
    await tester.pumpAndSettle();
    await tester.tap(find
        .ancestor(of: find.text('24'), matching: find.byType(InkWell))
        .first);
    await tester.pumpAndSettle();

    expect(bodyScrollable().position.pixels, greaterThan(0),
        reason: '24일 셀 탭 → 본문이 늦은 날짜로 스크롤');
    expect(find.textContaining('2026-06-24'), findsOneWidget);
  });
}
