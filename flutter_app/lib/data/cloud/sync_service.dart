import 'dart:convert';

import '../viewed_docs_store.dart'; // KvBackend도 함께 re-export 한다
import '../history_store.dart';
import '../../models/study_plan.dart';
import '../plan_progress_store.dart';
import '../study_plan_store.dart';
import 'cloud_store.dart';
import 'sync_merge.dart';
import 'sync_meta.dart';
import 'sync_three_way.dart';

/// 로컬 KvBackend 블롭 ↔ CloudStore 엔티티 화해. 시각은 주입(테스트 결정적).
class SyncService {
  SyncService({
    required KvBackend local,
    required CloudStore cloud,
    int Function()? nowMs,
  })  : _local = local,
        _cloud = cloud,
        _now = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  final KvBackend _local;
  final CloudStore _cloud;
  final int Function() _now;

  // 계정 전환 시 응답 대기 중인 읽기는 버린다. 이미 서버로 보낸 쓰기는
  // 취소할 수 없으므로 삭제가 컬렉션을 열거하기 전에 완료를 기다린다.
  bool _cancelled = false;
  Future<void>? _writing;

  Future<void> cancel() async {
    _cancelled = true;
    // 전송 오류는 reconcileAll을 호출한 쪽에서 받는다. 여기서는 종료만 기다린다.
    await _writing?.catchError((Object _) {});
  }

  void _checkActive() {
    if (_cancelled) throw StateError('종료된 동기화 회차입니다.');
  }

  Future<void> _writeCloud(Future<void> Function() send) async {
    _checkActive();
    _mutations++;
    try {
      _writing = send();
      await _writing;
    } finally {
      _writing = null;
    }
  }

  static const _kViewed = 'awsdocs.viewed.v1';

  /// 이 회차에서 실제로 쓴 횟수(로컬 + 클라우드). `reconcileAll`이 "변경이 있었는가"로
  /// 돌려주고, 컨트롤러가 유휴 간격 백오프의 리셋 신호로 쓴다(리뷰 M-8).
  int _mutations = 0;

  /// 값이 달라졌을 때만 쓴다 — 무변경 reconcile(주기 틱)이 로컬을 매번 재기록하지 않게.
  void _writeIfChanged(String key, String value) {
    if (_local.read(key) != value) {
      _local.write(key, value);
      _mutations++;
    }
  }

  /// 클라우드 쓰기 두 경로를 한 곳으로 모아 변경을 센다. ⚠️ `_cloud.setDoc`·
  /// `_cloud.deleteDoc`를 직접 부르면 그 회차가 "무변경"으로 보여 백오프가 잘못 늘어난다.
  Future<void> _putDoc(String uid, String collection, String docId,
      Map<String, dynamic> data) {
    return _writeCloud(() => _cloud.setDoc(uid, collection, docId, data));
  }

  Future<void> _dropDoc(String uid, String collection, String docId) {
    return _writeCloud(() => _cloud.deleteDoc(uid, collection, docId));
  }

  /// 한 회차에서 지우는 클라우드 문서 수 상한(초기화 직후 동기가 길어지지 않게).
  static const maxDeletesPerRound = 50;

  /// 로그인 직후·트리거 시 양방향 화해. 삭제 표식을 먼저 화해해 이번 회차 기준으로 쓴다.
  /// 돌려주는 값: **이 회차에 실제로 쓴 것이 있었는가**(로컬 또는 클라우드).
  /// 컨트롤러가 유휴 간격 백오프를 리셋할지 정하는 데 쓴다(리뷰 M-8). `await`만 하는
  /// 호출부는 그대로 두면 된다.
  Future<bool> reconcileAll(String uid) async {
    _checkActive();
    _mutations = 0;
    var marks = await _reconcileDeletions(uid);
    _checkActive();
    await _reconcileAttempts(uid, marks.resetAt);
    _checkActive();
    await _reconcileViewed(uid, marks.resetAt);
    _checkActive();
    final newlyDeleted = await _reconcilePlans(uid, marks);
    _checkActive();
    if (newlyDeleted.isNotEmpty) {
      // 이번 회차에 생긴 삭제를 표식으로 올리고, 뒤따르는 화해가 그 표식을 보게 한다.
      marks = await _reconcileDeletions(uid, newPlanMarks: newlyDeleted);
      _checkActive();
    }
    await _reconcileProgress(uid, marks);
    _checkActive();
    await _purgeChecksOnce(uid);
    _checkActive();
    // 이 기기에 "동기한 적 있음" 흔적을 한 번만 남긴다(비로그인 초기화 안내 근거).
    final meta = SyncMeta(_local);
    if (meta.syncedAtMs == 0) {
      meta.syncedAtMs = _now();
      _mutations++;
    }
    return _mutations > 0;
  }

  /// 수동 체크 오버라이드(`checks`)는 앱에서 읽는 화면이 없어 동기 대상에서 뺀다.
  /// 이미 올라간 클라우드 사본만 한 번 지운다(로컬 값은 그대로 둔다 — 초기화가 지운다).
  Future<void> _purgeChecksOnce(String uid) async {
    // 레거시 LWW가 쓰던 사이드카. 이제 읽는 곳이 없다(파생 부기라 복구 불필요).
    if ((_local.read('awsdocs.sync.v1') ?? '').isNotEmpty) {
      _local.write('awsdocs.sync.v1', '');
      _mutations++;
    }
    final meta = SyncMeta(_local);
    if (meta.checksPurged) return;
    final cloud = await _cloud.loadCollection(uid, 'checks');
    await _deleteUpTo(uid, 'checks', cloud.keys.toList());
    _checkActive();
    // 상한에 걸려 남은 게 있으면 다음 회차에 마저 지운다.
    if (cloud.length <= maxDeletesPerRound) meta.checksPurged = true;
  }

  /// meta/deletions 화해: 자격증 초기화 표식과 일정 삭제 표식을 필드별 늦은 시각으로
  /// 합쳐 양쪽에 반영하고, 이번 회차에 적용할 표식을 돌려준다.
  /// [newPlanMarks]는 이번 회차에 로컬에서 새로 지운 일정.
  Future<({Map<String, int> resetAt, Map<String, int> plans})>
      _reconcileDeletions(String uid,
          {Map<String, int> newPlanMarks = const {}}) async {
    final doc = (await _cloud.loadCollection(uid, 'meta'))['deletions'] ??
        const <String, dynamic>{};
    _checkActive();
    final cloudReset = _intMapOf(doc['resetAt']);
    final cloudPlans = _intMapOf(doc['plans']);
    final meta = SyncMeta(_local);

    final mergedReset = mergeResetMarks(meta.resetAt, cloudReset);
    final mergedPlans = prunedPlanMarks(
        mergeResetMarks(
            mergeResetMarks(meta.deletedPlans, cloudPlans), newPlanMarks),
        mergedReset);

    if (!_sameMarks(mergedReset, meta.resetAt)) meta.resetAt = mergedReset;
    if (!_sameMarks(mergedPlans, meta.deletedPlans)) {
      meta.deletedPlans = mergedPlans;
    }
    if (!_sameMarks(mergedReset, cloudReset) ||
        !_sameMarks(mergedPlans, cloudPlans)) {
      await _putDoc(uid, 'meta', 'deletions', {
        ...doc,
        'resetAt': mergedReset,
        'plans': mergedPlans,
      });
    }
    return (resetAt: mergedReset, plans: mergedPlans);
  }

  static Map<String, int> _intMapOf(Object? v) {
    if (v is! Map) return {};
    return {
      for (final e in v.entries)
        if (e.value is num) e.key.toString(): (e.value as num).toInt(),
    };
  }

  bool _sameMarks(Map<String, int> a, Map<String, int> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

  Future<void> _deleteUpTo(
      String uid, String collection, List<String> ids) async {
    for (final id in ids.take(maxDeletesPerRound)) {
      await _dropDoc(uid, collection, id);
    }
  }

  // 각 화해는 클라우드 로드(await)를 먼저 끝낸 뒤 로컬을 읽고, 병합·로컬 쓰기까지
  // await 없이 잇는다. 로컬 읽기와 쓰기 사이에 await가 끼면 그 사이의 사용자 쓰기
  // (응시 제출·열람·수동 체크)를 stale 스냅샷이 덮어 유실된다(CODE-D-004).
  // 로컬 쓰기 뒤의 setDoc await는 무해하다 — 이후 로컬을 다시 쓰지 않는다.

  Future<void> _reconcileAttempts(String uid, Map<String, int> marks) async {
    final cloud = await _cloud.loadCollection(uid, 'attempts');
    _checkActive();
    // 스토어를 통해 읽는다 — 관용 파싱·손상 보존을 한 곳에 둔다(열람·일정과 동일).
    final store = HistoryStore(backend: _local);
    final local = store.all();
    final r = mergeAttempts(local, cloud, resetAt: marks);
    store.replaceAll(r.merged);
    for (final e in r.toCloud.entries) {
      await _putDoc(uid, 'attempts', e.key, e.value);
    }
    await _deleteUpTo(uid, 'attempts', r.toDelete);
  }

  Future<void> _reconcileViewed(String uid, Map<String, int> marks) async {
    final cloud = await _cloud.loadCollection(uid, 'viewed');
    _checkActive();
    // 스토어를 통해 읽는다 — 값 형태(맵/레거시 배열) 해석을 한 곳에 둔다.
    final local = ViewedDocsStore(backend: _local).readAll();
    final r = mergeViewed(local, cloud, resetAt: marks);
    _writeIfChanged(_kViewed, jsonEncode(r.merged));
    for (final e in r.toCloud.entries) {
      await _putDoc(uid, 'viewed', e.key, e.value);
    }
    await _deleteUpTo(uid, 'viewed', r.toDelete);
  }

  /// 일정(v2) 화해. 문서마다 base(마지막 동기 내용)와 비교해 3-way로 판정한다.
  /// 클라우드 쓰기는 로컬 쓰기를 모두 끝낸 뒤에 모아서 한다(위 CODE-D-004 규칙).
  /// 이번 회차에 로컬에서 새로 지운 일정(planId → 시각)을 돌려준다.
  Future<Map<String, int>> _reconcilePlans(String uid,
      ({Map<String, int> resetAt, Map<String, int> plans}) marks) async {
    final cloud = {...await _cloud.loadCollection(uid, 'plans')};

    // 레거시 문서(id 없음, 문서 id가 자격증 코드 — 옛 LWW 경로가 올린 것)를
    // planId 문서로 옮긴다. 클라우드만 건드리므로 로컬 구간보다 앞이다.
    for (final e in cloud.entries.toList()) {
      if (e.value['id'] != null) continue;
      final cert = (e.value['certCode'] ?? e.key).toString();
      final created = (e.value['createdIso'] ?? '').toString();
      final id = planIdOf(cert, created, 0);
      final moved = {
        ...e.value,
        'id': id,
        'label': '기존 일정',
        'source': PlanSource.auto.name,
        'updatedAtMs': (e.value['updatedAtMs'] as num?)?.toInt() ??
            (e.value['updatedAt'] as num?)?.toInt() ??
            0,
      }..remove('updatedAt');
      await _putDoc(uid, 'plans', id, moved);
      await _dropDoc(uid, 'plans', e.key);
      cloud.remove(e.key);
      cloud[id] = moved;
    }

    _checkActive();
    final store = StudyPlanStore(backend: _local);
    final meta = SyncMeta(_local);
    final em = meta.entity('plans');
    final local = store.byId();

    final base = {...em.base};
    final updatedAt = {...em.updatedAt};
    final dirtyAt = {...em.dirtyAt};
    final toPush = <String, Map<String, dynamic>>{};
    final toDelete = <String>[];
    final newlyDeleted = <String, int>{};
    final now = _now();

    for (final id in {...local.keys, ...cloud.keys}) {
      final localDoc = local[id]?.toJson();
      final cloudRaw = cloud[id];
      final cloudDoc = cloudRaw == null
          ? null
          : (Map<String, dynamic>.from(cloudRaw)..remove('updatedAtMs'));
      final cloudMs = (cloudRaw?['updatedAtMs'] as num?)?.toInt() ?? 0;
      final cert = (localDoc ?? cloudDoc)?['certCode']?.toString() ?? '';
      final cut = mergedEffectiveResetAt(marks.resetAt, cert);
      // 마지막으로 아는 로컬 시각. 한 번도 동기된 적 없는 일정(base에 없음)은
      // 시각을 알 수 없어 표식으로 지우지 않는다 — 미동기 로컬 작업을 잃지 않는 쪽.
      final localTime = dirtyAt[id] ?? updatedAt[id] ?? 0;
      final localStale =
          localDoc != null && base.containsKey(id) && localTime < cut;

      if ((cloudRaw != null && cloudMs < cut) || localStale) {
        if (cloudRaw != null) toDelete.add(id);
        if (localStale) store.removeById(id);
        base.remove(id);
        updatedAt.remove(id);
        dirtyAt.remove(id);
        continue;
      }

      // 일정 삭제 표식: 클라우드 문서도 함께 정리한다(로컬은 판정이 지운다).
      if (marks.plans.containsKey(id) && cloudRaw != null) toDelete.add(id);

      // 로컬 변경을 처음 본 시각을 기록한다(둘 다 바뀐 경우의 비교 기준).
      if (localDoc != null &&
          base.containsKey(id) &&
          jsonEncode(localDoc) != jsonEncode(base[id]) &&
          dirtyAt[id] == null) {
        dirtyAt[id] = now;
      }

      switch (decideDoc(
        base: base[id],
        local: localDoc,
        cloud: cloudDoc,
        cloudUpdatedAtMs: cloudMs,
        localDirtyAtMs: dirtyAt[id] ?? 0,
        cloudDeleted: marks.plans.containsKey(id),
      )) {
        case DocAction.none:
          break;
        case DocAction.adoptCloud:
          store.upsert(StudyPlan.fromJson(cloudDoc!));
          base[id] = cloudDoc;
          updatedAt[id] = cloudMs;
          dirtyAt.remove(id);
          break;
        case DocAction.pushLocal:
          toPush[id] = {...localDoc!, 'updatedAtMs': now};
          base[id] = localDoc;
          updatedAt[id] = now;
          dirtyAt.remove(id);
          break;
        case DocAction.deleteLocal:
          store.removeById(id);
          base.remove(id);
          updatedAt.remove(id);
          dirtyAt.remove(id);
          break;
        case DocAction.deleteCloud:
          toDelete.add(id);
          newlyDeleted[id] = now;
          base.remove(id);
          updatedAt.remove(id);
          dirtyAt.remove(id);
          break;
      }
    }

    meta.setEntity('plans',
        EntityMeta(base: base, updatedAt: updatedAt, dirtyAt: dirtyAt));

    // 로컬 쓰기를 모두 끝낸 뒤 클라우드에 쓴다.
    for (final e in toPush.entries) {
      await _putDoc(uid, 'plans', e.key, e.value);
    }
    await _deleteUpTo(uid, 'plans', toDelete);
    return newlyDeleted;
  }

  /// 진행(완료 체크) 화해. 집합 3-way라 양쪽의 체크·해제를 모두 살린다.
  /// 일정이 지워진 진행 문서는 함께 정리한다.
  Future<void> _reconcileProgress(String uid,
      ({Map<String, int> resetAt, Map<String, int> plans}) marks) async {
    final cloud = await _cloud.loadCollection(uid, 'progress');
    _checkActive();
    final store = PlanProgressStore(backend: _local);
    final plans = StudyPlanStore(backend: _local).byId();
    final meta = SyncMeta(_local);
    final em = meta.entity('progress');
    final local = store.readAll();

    final base = {...em.base};
    final updatedAt = {...em.updatedAt};
    final toPush = <String, Map<String, dynamic>>{};
    final toDelete = <String>[];
    final now = _now();

    for (final id in {...local.keys, ...cloud.keys}) {
      final cloudRaw = cloud[id];
      final cert =
          plans[id]?.certCode ?? cloudRaw?['certCode']?.toString() ?? '';
      final cut = mergedEffectiveResetAt(marks.resetAt, cert);
      final cloudMs = (cloudRaw?['updatedAtMs'] as num?)?.toInt() ?? 0;

      // 일정이 지워졌거나(표식) 초기화 표식보다 오래된 진행은 버린다.
      if (marks.plans.containsKey(id) || (cloudRaw != null && cloudMs < cut)) {
        if (cloudRaw != null) toDelete.add(id);
        if (local.containsKey(id)) store.setPlan(id, {});
        base.remove(id);
        updatedAt.remove(id);
        continue;
      }

      final baseSet = {
        for (final x in (base[id]?['itemIds'] as List?) ?? const [])
          x.toString()
      };
      final localSet = local[id] ?? <String>{};
      final cloudSet = {
        for (final x in (cloudRaw?['itemIds'] as List?) ?? const [])
          x.toString()
      };
      final merged = mergeSets(base: baseSet, local: localSet, cloud: cloudSet);

      if (!_sameSet(merged, localSet)) store.setPlan(id, merged);
      if (merged.isEmpty) {
        if (cloudRaw != null) toDelete.add(id);
        base.remove(id);
        updatedAt.remove(id);
        continue;
      }
      if (!_sameSet(merged, cloudSet)) {
        toPush[id] = {
          'certCode': cert,
          'itemIds': merged.toList(),
          'updatedAtMs': now,
        };
        updatedAt[id] = now;
      } else {
        updatedAt[id] = cloudMs;
      }
      base[id] = {'itemIds': merged.toList()};
    }

    meta.setEntity('progress',
        EntityMeta(base: base, updatedAt: updatedAt, dirtyAt: const {}));

    for (final e in toPush.entries) {
      await _putDoc(uid, 'progress', e.key, e.value);
    }
    await _deleteUpTo(uid, 'progress', toDelete);
  }

  bool _sameSet(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

}
