import '../models/attempt_record.dart';
import 'attempt_presented.dart';

/// 약점 임계값 — 정답률 70% 미만이면 weak(처방 대상).
const double kWeakThreshold = 0.7;

/// 이 수보다 적게 응시한 Task의 정답률은 잠정이다 — 한두 문항으로 약점을 단정하지 않는다.
const int kProvisionalMinAttempts = 5;

enum TaskStatus { unattempted, weak, ok }

/// 한 Task의 정답률 요약(문항별 최신 결과 기준).
class TaskScore {
  const TaskScore({
    required this.taskId,
    required this.total,
    required this.attempted,
    required this.correct,
    required this.rate,
    required this.status,
  });
  final String taskId;
  final int total; // 현재 검증 뱅크 문항 수
  final int attempted; // 최신 결과 보유(연습/시험 출제된) 문항 수
  final int correct; // 최신 결과가 정답인 문항 수
  final double? rate; // null = 미응시
  final TaskStatus status;

  /// 표시 전용이다. [status]는 그대로라 처방과 약점 모의고사 가중이 변하지 않는다.
  bool get isProvisional =>
      attempted > 0 && attempted < kProvisionalMinAttempts;
}

/// 리포트 표시 순서. 급한 것부터 — 약점은 정답률이 낮은 순이고 나머지는 원래 순서다.
({
  List<TaskScore> weak,
  List<TaskScore> provisional,
  List<TaskScore> ok,
  List<TaskScore> unattempted,
}) groupTaskScores(List<TaskScore> tasks) {
  final attempted = tasks.where((s) => s.status != TaskStatus.unattempted);
  final sure = attempted.where((s) => !s.isProvisional);
  final weak = [
    for (final (i, s) in sure.indexed)
      if (s.status == TaskStatus.weak) (i, s),
  ]..sort((a, b) {
      final byRate = a.$2.rate!.compareTo(b.$2.rate!);
      return byRate != 0 ? byRate : a.$1 - b.$1; // 같은 값은 원래 순서
    });
  return (
    weak: [for (final (_, s) in weak) s],
    provisional: [...attempted.where((s) => s.isProvisional)],
    ok: [...sure.where((s) => s.status == TaskStatus.ok)],
    unattempted: [
      ...tasks.where((s) => s.status == TaskStatus.unattempted),
    ],
  );
}

/// 응시 이력에서 Task별 정답률을 파생하는 순수 리포트. review 모드 제외.
/// 자산 로드는 호출측 책임([taskByQuestionId]·[taskOrder]는 현재 뱅크에서 구성).
class TaskScoreReport {
  TaskScoreReport._(this.tasks);
  final List<TaskScore> tasks; // taskOrder 순

  factory TaskScoreReport.build({
    required String certId,
    required List<AttemptRecord> history,
    required Map<String, String> taskByQuestionId,
    required List<String> taskOrder,
  }) {
    final records = history
        .where((r) => r.certId == certId && r.mode != 'review')
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    // 문항별 최신 결과(date 오름차순 마지막 값이 최신).
    final latest = <String, bool>{}; // qid -> 정답?
    for (final r in records) {
      final wrongSet = r.wrongQuestionIds.toSet();
      for (final qid in resolvePresented(r, taskByQuestionId)) {
        if (!taskByQuestionId.containsKey(qid)) continue; // stale 제외
        latest[qid] = !wrongSet.contains(qid);
      }
    }

    // Task별 total(현재 뱅크) 집계.
    final totalByTask = <String, int>{};
    taskByQuestionId.forEach((qid, taskId) {
      totalByTask[taskId] = (totalByTask[taskId] ?? 0) + 1;
    });

    final scores = <TaskScore>[];
    for (final taskId in taskOrder) {
      final qids = [
        for (final e in taskByQuestionId.entries)
          if (e.value == taskId) e.key,
      ];
      var attempted = 0;
      var correct = 0;
      for (final qid in qids) {
        final res = latest[qid];
        if (res == null) continue;
        attempted++;
        if (res) correct++;
      }
      final double? rate = attempted == 0 ? null : correct / attempted;
      final TaskStatus status = attempted == 0
          ? TaskStatus.unattempted
          : (rate! < kWeakThreshold ? TaskStatus.weak : TaskStatus.ok);
      scores.add(TaskScore(
        taskId: taskId,
        total: totalByTask[taskId] ?? 0,
        attempted: attempted,
        correct: correct,
        rate: rate,
        status: status,
      ));
    }
    return TaskScoreReport._(scores);
  }

  int get attemptedTotal => tasks.fold(0, (a, t) => a + t.attempted);
  int get correctTotal => tasks.fold(0, (a, t) => a + t.correct);
  bool get hasAnyAttempt => attemptedTotal > 0;
  double? get overallRate =>
      attemptedTotal == 0 ? null : correctTotal / attemptedTotal;
}
