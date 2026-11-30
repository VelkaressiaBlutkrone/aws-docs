import '../models/certification.dart';
import 'content_index.dart';
import 'history_store.dart';
import 'plan_scheduler.dart' show daysBetween;
import 'site_data.dart';
import 'study_plan_store.dart';
import 'viewed_docs_store.dart';

/// 홈의 「학습 중인 자격증」 한 줄(AG-11).
class LearningCert {
  const LearningCert({
    required this.cert,
    required this.viewed,
    required this.total,
    required this.daysLeft,
    required this.next,
    required this.lastMs,
  });

  final Certification cert;
  final int viewed;
  final int total;

  /// 가장 가까운 남은 일정까지의 일수. 남은 일정이 없으면 null.
  final int? daysLeft;

  /// 아직 열지 않은 첫 문서. 다 열었으면 null.
  final ContentEntry? next;

  /// 마지막으로 공부한 시각. 정렬용이다.
  final int lastMs;
}

/// 문서를 열었거나, 문제를 풀었거나, 일정을 만든 자격증. 최근에 공부한 순서다.
List<LearningCert> learningCerts({KvBackend? backend, required String todayIso}) {
  final viewedAll = ViewedDocsStore(backend: backend).readAll();
  final history = HistoryStore(backend: backend).all();
  final plans = StudyPlanStore(backend: backend);
  final out = <LearningCert>[];
  for (final cert in certifications) {
    final entries = contentFor(cert.code);
    if (entries.isEmpty) continue;
    final seen = viewedAll[cert.code] ?? const <String, int>{};
    final opened = entries.where((e) => seen.containsKey(e.taskId)).length;
    final mine = history.where((r) => r.certId == cert.code);
    final myPlans = plans.plansFor(cert.code);
    if (opened == 0 && mine.isEmpty && myPlans.isEmpty) continue;
    final left = [
      for (final p in myPlans)
        if (daysBetween(todayIso, p.endIso) >= 0)
          daysBetween(todayIso, p.endIso),
    ]..sort();
    out.add(LearningCert(
      cert: cert,
      viewed: opened,
      total: entries.length,
      daysLeft: left.isEmpty ? null : left.first,
      next: entries.where((e) => !seen.containsKey(e.taskId)).firstOrNull,
      lastMs: [
        0,
        ...seen.values,
        for (final r in mine) r.createdAtMsEffective,
        for (final p in myPlans)
          DateTime.tryParse(p.createdIso)?.millisecondsSinceEpoch ?? 0,
      ].reduce((a, b) => a > b ? a : b),
    ));
  }
  return out..sort((a, b) => b.lastMs.compareTo(a.lastMs));
}
