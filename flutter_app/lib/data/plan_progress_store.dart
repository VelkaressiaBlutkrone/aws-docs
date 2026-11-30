import 'dart:convert';

import 'local_kv.dart';

export 'local_kv.dart' show KvBackend, MemoryBackend, defaultBackend;

/// 일정별(planId) 완료 itemId 집합을 영속한다. 일정 삭제 시 해당 planId만 비워,
/// 전역 열람·응시 이력과 독립적으로 일정 진행을 초기화한다(멀티 일정 모델).
class PlanProgressStore {
  PlanProgressStore({KvBackend? backend}) : _b = backend ?? defaultBackend();

  final KvBackend _b;
  static const _key = 'awsdocs.plan.progress.v1';

  Map<String, dynamic> _read() {
    final raw = _b.read(_key);
    if (raw == null || raw.isEmpty) return {};
    try {
      return _recoverBlankPlanId(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return {};
    }
  }

  /// 재분배가 planId 를 빠뜨려 빈 키('')에 쌓인 완료 항목을 원래 일정으로 옮긴다
  /// (2026-11-30). 항목 id 가 `<planId>#...` 이라 접두사로 되찾고, 되찾을 수 없는
  /// 것은 버린다. 빈 키를 남기면 동기가 빈 문서 id 로 쓰려다 실패한다.
  Map<String, dynamic> _recoverBlankPlanId(Map<String, dynamic> m) {
    if (!m.containsKey('')) return m;
    final blank = m.remove('');
    if (blank is List) {
      for (final x in blank) {
        final id = x.toString();
        final cut = id.indexOf('#');
        if (cut <= 0) continue;
        final planId = id.substring(0, cut);
        final list = m[planId];
        m[planId] = {
          if (list is List)
            for (final y in list) y.toString(),
          id,
        }.toList();
      }
    }
    _b.write(_key, jsonEncode(m));
    return m;
  }

  /// 해당 일정의 완료 itemId 집합(없으면 빈 집합).
  Set<String> donePlan(String planId) {
    final l = _read()[planId];
    if (l is! List) return {};
    return {for (final x in l) x.toString()};
  }

  /// 항목 완료 토글. done=false면 집합에서 제거.
  void setDone(String planId, String itemId, bool done) {
    if (planId.isEmpty) return; // 어느 일정에도 속하지 않는 진행은 남기지 않는다
    final m = _read();
    final set = donePlan(planId);
    if (done) {
      set.add(itemId);
    } else {
      set.remove(itemId);
    }
    if (set.isEmpty) {
      m.remove(planId);
    } else {
      m[planId] = set.toList();
    }
    _b.write(_key, jsonEncode(m));
  }

  /// 모든 일정의 완료 집합(동기용).
  Map<String, Set<String>> readAll() => {
        for (final e in _read().entries)
          if (e.value is List)
            e.key: {for (final x in e.value as List) x.toString()},
      };

  /// 한 일정의 완료 집합을 통째로 설정한다(동기 병합 결과 반영). 비면 항목을 지운다.
  void setPlan(String planId, Set<String> itemIds) {
    final m = _read();
    if (itemIds.isEmpty) {
      m.remove(planId);
    } else {
      m[planId] = itemIds.toList();
    }
    _b.write(_key, jsonEncode(m));
  }

  /// 한 일정의 진행만 초기화(다른 일정 보존).
  void clearPlan(String planId) {
    final m = _read()..remove(planId);
    _b.write(_key, jsonEncode(m));
  }

  void clearAll() => _b.write(_key, '');
}
