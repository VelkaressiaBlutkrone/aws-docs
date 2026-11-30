import 'package:aws_docs/data/plan_progress_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('setDone/donePlan/clearPlan — planId 격리', () {
    final s = PlanProgressStore(backend: MemoryBackend());
    s.setDone('p1', 'p1#doc:clf-t1-1:0', true);
    s.setDone('p2', 'p2#doc:clf-t1-1:0', true);
    expect(s.donePlan('p1'), {'p1#doc:clf-t1-1:0'});
    expect(s.donePlan('p2'), {'p2#doc:clf-t1-1:0'});

    s.clearPlan('p1'); // p1만 초기화
    expect(s.donePlan('p1'), isEmpty);
    expect(s.donePlan('p2'), {'p2#doc:clf-t1-1:0'}); // p2 보존
  });

  test('setDone false는 항목 제거', () {
    final s = PlanProgressStore(backend: MemoryBackend());
    s.setDone('p1', 'x', true);
    s.setDone('p1', 'x', false);
    expect(s.donePlan('p1'), isEmpty);
  });

  test('빈 planId는 빈 집합', () {
    final s = PlanProgressStore(backend: MemoryBackend());
    expect(s.donePlan('nope'), isEmpty);
  });

  // 2026-11-30: 재분배가 planId 를 빠뜨려 체크가 빈 키에 저장되던 결함의 복구.
  // 빈 키를 남기면 동기가 doc('') 로 쓰려다 실패한다.
  group("빈 planId('') 진행 복구", () {
    const key = 'awsdocs.plan.progress.v1';
    const id = 'CLF-C02:2026-06-10:0';

    test('항목 id 의 접두사로 원래 일정에 합친다', () {
      final b = MemoryBackend()
        ..write(key,
            '{"":["$id#doc:clf-t1-1:0"],"$id":["$id#quiz:clf-t1-1:1"]}');
      final s = PlanProgressStore(backend: b);
      expect(s.readAll(), {
        id: {'$id#quiz:clf-t1-1:1', '$id#doc:clf-t1-1:0'}
      });
    });

    test('복구 결과를 저장해 두 번째 읽기에서도 빈 키가 없다', () {
      final b = MemoryBackend()..write(key, '{"":["$id#doc:clf-t1-1:0"]}');
      PlanProgressStore(backend: b).donePlan(id);
      expect(b.read(key), isNot(contains('"":')));
      PlanProgressStore(backend: b).setDone(id, '$id#doc:clf-t1-1:0', false);
      expect(PlanProgressStore(backend: b).readAll(), isEmpty,
          reason: '해제한 체크가 되살아나지 않는다');
    });

    test('원래 일정을 알 수 없는 항목은 버린다', () {
      final b = MemoryBackend()..write(key, '{"":["i0","#x"]}');
      expect(PlanProgressStore(backend: b).readAll(), isEmpty);
    });

    test('빈 planId 로는 더 이상 쓰지 않는다', () {
      final b = MemoryBackend();
      PlanProgressStore(backend: b).setDone('', '$id#doc:clf-t1-1:0', true);
      expect(PlanProgressStore(backend: b).readAll(), isEmpty);
    });
  });

  group('동기용 접근자', () {
    test('readAll: 일정별 완료 집합을 돌려준다', () {
      final b = MemoryBackend();
      PlanProgressStore(backend: b)
        ..setDone('p1', 'i1', true)
        ..setDone('p1', 'i2', true)
        ..setDone('p2', 'i3', true);
      expect(PlanProgressStore(backend: b).readAll(), {
        'p1': {'i1', 'i2'},
        'p2': {'i3'}
      });
    });

    test('setPlan: 집합을 통째로 바꾸고, 비면 항목을 지운다', () {
      final b = MemoryBackend();
      PlanProgressStore(backend: b).setDone('p1', 'i1', true);

      PlanProgressStore(backend: b).setPlan('p1', {'i2', 'i3'});
      expect(PlanProgressStore(backend: b).donePlan('p1'), {'i2', 'i3'});

      PlanProgressStore(backend: b).setPlan('p1', {});
      expect(PlanProgressStore(backend: b).readAll(), isEmpty);
    });
  });
}
