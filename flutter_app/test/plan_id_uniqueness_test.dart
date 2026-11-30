// 일정 id 재사용 가드 (2026-11-30).
//
// 순번이 `list.length` 라 같은 날 A·B 를 만들고 A 를 지운 뒤 C 를 만들면 B 와 C 의
// id 가 같아졌다 — C 를 지우면 B 도 사라지고 완료 체크를 나눠 썼다. 동기를 켠 기기에서는
// 지운 id 를 다시 쓴 새 일정이 삭제 표식에 걸려 사라졌다.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:aws_docs/data/cloud/cloud_store.dart';
import 'package:aws_docs/data/cloud/sync_service.dart';
import 'package:aws_docs/data/plan_progress_store.dart';
import 'package:aws_docs/data/study_plan_store.dart';
import 'package:aws_docs/models/study_plan.dart';

StudyPlan _plan(String label) => StudyPlan(
      label: label,
      certCode: 'CLF-C02',
      startIso: '2026-11-30',
      endIso: '2026-12-07',
      mode: PlanMode.period,
      createdIso: '2026-11-30',
      items: const [
        PlanItem(
            id: 'x',
            dateIso: '2026-11-30',
            type: PlanItemType.doc,
            phase: PlanPhase.learn,
            refId: 'clf-t1-1'),
      ],
    );

void main() {
  test('지우고 다시 만들어도 남은 일정과 id 가 겹치지 않는다', () {
    final s = StudyPlanStore(backend: MemoryBackend());
    s.add(_plan('A'));
    s.add(_plan('B'));
    s.removePlan('CLF-C02', s.plansFor('CLF-C02').first.id);
    s.add(_plan('C'));
    final plans = s.plansFor('CLF-C02');
    expect(plans.map((p) => p.id).toSet(), hasLength(2));
    s.removePlan('CLF-C02', plans.last.id);
    expect(s.plansFor('CLF-C02').single.label, 'B');
  });

  test('시계가 같은 값을 돌려줘도 겹치지 않고, 접두사 형식은 그대로다', () {
    final s = StudyPlanStore(backend: MemoryBackend(), nowUs: () => 1000);
    for (final l in ['A', 'B', 'C']) {
      s.add(_plan(l));
    }
    expect(s.plansFor('CLF-C02').map((p) => p.id), [
      'CLF-C02:2026-11-30:1000',
      'CLF-C02:2026-11-30:1001',
      'CLF-C02:2026-11-30:1002',
    ]);
  });

  test('동기: 지운 뒤 같은 날 새로 만든 일정이 삭제 표식에 걸리지 않는다', () async {
    final b = MemoryBackend();
    final sync = SyncService(local: b, cloud: FakeCloudStore());
    final s = StudyPlanStore(backend: b);
    s.add(_plan('A'));
    await sync.reconcileAll('u');
    s.removePlan('CLF-C02', s.plansFor('CLF-C02').single.id);
    await sync.reconcileAll('u');
    s.add(_plan('새 일정'));
    await sync.reconcileAll('u');
    await sync.reconcileAll('u');
    expect(s.plansFor('CLF-C02').map((p) => p.label), ['새 일정']);
  });

  test('동기: 두 기기가 같은 날 따로 만든 일정이 둘 다 남는다', () async {
    final cloud = FakeCloudStore();
    final a = MemoryBackend(), c = MemoryBackend();
    StudyPlanStore(backend: a, nowUs: () => 1).add(_plan('집'));
    StudyPlanStore(backend: c, nowUs: () => 2).add(_plan('회사'));
    for (var i = 0; i < 2; i++) {
      await SyncService(local: a, cloud: cloud).reconcileAll('u');
      await SyncService(local: c, cloud: cloud).reconcileAll('u');
    }
    for (final b in [a, c]) {
      expect(
          StudyPlanStore(backend: b).plansFor('CLF-C02').map((p) => p.label).toSet(),
          {'집', '회사'});
    }
  });

  group('이미 겹친 id 의 복구', () {
    const id = 'CLF-C02:2026-11-30:1';
    MemoryBackend broken() {
      Map<String, dynamic> j(String label) => {
            ..._plan(label).toJson(),
            'id': id,
            'items': [
              const PlanItem(
                      id: '$id#doc:clf-t1-1:0',
                      dateIso: '2026-11-30',
                      type: PlanItemType.doc,
                      phase: PlanPhase.learn,
                      refId: 'clf-t1-1')
                  .toJson()
            ],
          };
      return MemoryBackend()
        ..write('awsdocs.plan.v2', jsonEncode({'CLF-C02': [j('B'), j('C')]}));
    }

    test('뒤엣것에 새 id 를 주고 완료 체크를 함께 옮긴다', () {
      final b = broken();
      PlanProgressStore(backend: b).setDone(id, '$id#doc:clf-t1-1:0', true);
      final plans = StudyPlanStore(backend: b).plansFor('CLF-C02');
      expect(plans.map((p) => p.label), ['B', 'C']);
      expect(plans.first.id, id);
      expect(plans.last.id, isNot(id));
      expect(plans.last.items.single.id, startsWith('${plans.last.id}#'));
      final done = PlanProgressStore(backend: b).readAll();
      expect(done[id], {'$id#doc:clf-t1-1:0'});
      expect(done[plans.last.id], {plans.last.items.single.id});
    });

    test('한 번만 고친다 — 다시 열어도 id 가 바뀌지 않는다', () {
      final b = broken();
      final first = StudyPlanStore(backend: b).plansFor('CLF-C02').last.id;
      expect(StudyPlanStore(backend: b).plansFor('CLF-C02').last.id, first);
    });

    test('정상 데이터는 다시 쓰지 않는다', () {
      final b = MemoryBackend();
      StudyPlanStore(backend: b).add(_plan('A'));
      final raw = b.read('awsdocs.plan.v2');
      StudyPlanStore(backend: b);
      expect(b.read('awsdocs.plan.v2'), raw);
    });
  });
}
