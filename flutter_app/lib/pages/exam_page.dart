import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:go_router/go_router.dart';

import '../content/prescription_hub.dart';
import '../content/study_deep_link.dart';
import '../data/content_index.dart';
import '../data/exam_session_store.dart';
import '../data/history_store.dart';
import '../data/mock_exam.dart';
import '../data/weighted_exam.dart';
import '../models/exam_guide.dart';
import '../models/exam_session.dart';
import '../models/exam_snapshot.dart';
import '../models/question.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/state_views.dart';
import 'exam/exam_view.dart';

/// 분해로 ExamView가 exam/exam_view.dart로 옮겨졌지만, 기존 임포트
/// (`app_router.dart` · `cert_exam_page.dart` · `test/exam_view_test.dart`)가
/// 그대로 동작하도록 재노출한다.
export 'exam/exam_view.dart' show ExamView, recordFinishedAttempt;

/// 얇은 로더: 문제은행 + 공식 시험 메타를 읽고 세션을 복원해 ExamView에 주입.
class ExamPage extends StatefulWidget {
  const ExamPage({super.key, required this.entry, this.backend});
  final ContentEntry entry;

  /// 이력·세션 저장소 백엔드. null이면 `defaultBackend()`라 앱 동작은 그대로다.
  /// 테스트가 스냅샷을 심어 복원을 검증할 때만 주입한다(`CertExamPage`와 같은 seam).
  final KvBackend? backend;

  @override
  State<ExamPage> createState() => _ExamPageState();
}

class _ExamPageState extends State<ExamPage> {
  Future<_ExamLoad>? _future; // 재할당은 에러 재시도에서만
  late final _store = ExamSessionStore(backend: widget.backend);
  late final _history = HistoryStore(backend: widget.backend);

  /// 첫 상호작용 때 쓸 스냅샷(설계 §4.5 — 진입만 하고 이탈하면 저장하지 않는다).
  /// 이미 썼으면 null로 비워 두 번 쓰지 않는다(§4.4 — 스냅샷은 시작 시 1회).
  ExamSnapshot? _pendingSnapshot;

  String get _examId => 'exam:${widget.entry.taskId}';

  Future<_ExamLoad> _load() async {
    final examId = _examId;

    // 만료 세션 정리(§4.6) — 실행 시점은 설계 §7이 빌더에게 남겼다. 실패는 삼킨다.
    try {
      _store.clearExpired();
    } catch (_) {}

    // 스냅샷이 있으면 **에셋을 전혀 읽지 않고** 그대로 복원한다(설계 §4.1).
    // 그래서 진행 중 시험은 콘텐츠 릴리스를 가로질러도 시작 시점 문항을 유지한다.
    final run = _store.loadRun(examId);
    if (run != null) {
      _pendingSnapshot = null; // 이미 저장돼 있다
      return _ExamLoad.fromSnapshot(run.snapshot, run.progress,
          progressRestored: run.progressRestored);
    }
    _store.clear(examId); // 구포맷 단일 키 폐기(§4.8)

    final qRaw = await rootBundle.loadString(widget.entry.questionsAsset);
    final fullBank = QuestionBank.fromJson(
      json.decode(qRaw) as Map<String, dynamic>,
    );

    ExamOverview? overview;
    try {
      final gRaw = await rootBundle.loadString(
        'assets/exam_guides/${widget.entry.certCode}.json',
      );
      overview = ExamGuide.fromJson(
        json.decode(gRaw) as Map<String, dynamic>,
      ).overview;
    } catch (_) {
      overview = null; // 메타 없으면 폴백 페이스(examDurationSec)
    }

    // 복원은 위에서 `loadRun`으로 끝났다 — 여기 도달했다는 건 진행 세션이 없다는 뜻이다.
    // 구경로(지문 일치 + ID 복원 + 순서 완비)는 스냅샷 도입으로 사라졌다: 복원이 에셋을
    // 읽지 않으므로 대조할 대상 자체가 없다(설계 §3에서 감지 안 기각, §4.7).
    final DateTime startedAt;
    final int durationSec;
    final int initialIndex;
    final Map<int, int> initialPicked;
    final Set<int> initialFlagged;
    final List<Question> presented;
    final Map<String, List<int>> optionOrders;
    {
      final rng = Random();
      final sampled = samplePool(fullBank.questions, taskSampleCount, rng);
      optionOrders = randomOptionOrders(sampled, rng);
      presented = applyOptionOrders(sampled, optionOrders);
      startedAt = DateTime.now();
      durationSec = examDurationSec(
        durationMinutes: overview?.durationMinutes,
        scored: overview?.scoredQuestions,
        unscored: overview?.unscoredQuestions,
        count: presented.length, // 차출 수 기준 — 시간 자동 단축
      );
      initialIndex = 0;
      initialPicked = const {};
      initialFlagged = const {};
    }

    // 차출·셔플이 확정됐으니 스냅샷을 메모리에 들어 둔다 — 첫 상호작용 때 쓴다(§4.5).
    _pendingSnapshot = ExamSnapshot(
      examId: examId,
      certId: widget.entry.certForHistory,
      taskId: widget.entry.taskId,
      nonce: '${startedAt.microsecondsSinceEpoch}',
      // ⚠️ UTC로 쓴다(`...Z`) — 오프셋 없는 로컬 벽시계는 DST·시간대 이동 뒤 다른 절대
      // 시각으로 읽혀 `clearExpired`가 산 세션을 만료로 오판할 수 있다(반목표).
      startedAtIso: startedAt.toUtc().toIso8601String(),
      durationSec: durationSec,
      questions: presented,
      passingScore: overview?.passingScore,
    );

    return _ExamLoad(
      bank: QuestionBank(
        examGuideTaskId: fullBank.examGuideTaskId,
        taskTitle: fullBank.taskTitle,
        certCode: fullBank.certCode,
        domain: fullBank.domain,
        questions: presented,
      ),
      optionOrders: optionOrders,
      startedAt: startedAt,
      durationSec: durationSec,
      initialIndex: initialIndex,
      initialPicked: initialPicked,
      initialFlagged: initialFlagged,
      restored: false, // 여기까지 왔다면 신규 시험이다(복원은 loadRun이 처리)
      passingScore: overview?.passingScore,
      nonce: _pendingSnapshot!.nonce,
    );
  }

  /// 첫 상호작용에서만 스냅샷을 쓰고, 그 뒤로는 진행만 갱신한다(설계 §4.4·§4.5).
  /// ⚠️ 쓰기 실패는 삼킨다 — 저장이 안 되는 것보다 시험이 막히는 쪽이 나쁘다(반목표).
  void _onProgress(ExamProgress p) {
    final pending = _pendingSnapshot;
    try {
      if (pending != null) {
        _store.saveSnapshot(pending);
        _pendingSnapshot = null;
      }
      _store.saveProgress(p);
    } catch (_) {
      _pendingSnapshot = null; // 재시도해도 같은 쿼터에 막힌다 — 복원만 포기한다
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      backgroundColor: c.bg,
      extendBodyBehindAppBar: true, // 글래스 헤더 — 인벤토리 §5
      appBar: AppHeader.document(
        sectionLabel: widget.entry.title,
        title: '시험 모드',
      ),
      body: FutureBuilder<_ExamLoad>(
        future: _future ??= _load(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: LoadingView(label: '시험을 준비하고 있습니다…'));
          }
          if (snap.hasError) {
            return Center(
              child: ErrorView(
                message: '문항을 불러오지 못했습니다.',
                onRetry: () => setState(() {
                  _future = null;
                }),
                onHome: () => context.go('/'),
              ),
            );
          }
          final data = snap.data;
          if (data == null || data.bank.questions.isEmpty) {
            return const Center(
              child: EmptyView(
                title: '검증된 문항이 아직 없습니다.',
                description: '사람 검수를 통과한 문항만 출제합니다.',
              ),
            );
          }
          final examId = _examId;
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Layout.exam),
              child: ExamView(
                bank: data.bank,
                certId: widget.entry.certForHistory,
                taskId: widget.entry.taskId,
                startedAt: data.startedAt,
                durationSec: data.durationSec,
                initialIndex: data.initialIndex,
                initialPicked: data.initialPicked,
                initialFlagged: data.initialFlagged,
                restored: data.restored,
                progressRestored: data.progressRestored,
                passingScore: data.passingScore,
                runNonce: data.nonce,
                onProgress: _onProgress,
                onFinished: (r) => recordFinishedAttempt(r,
                    history: _history, sessions: _store, examId: examId),
                resultsActionsBuilder: (ctx, justFinished) {
                  // history는 onFinished의 add 직후라 현재 응시를 포함한다.
                  final history = _history.all();
                  final code = widget.entry.certCode;
                  final hasCapacity = certExamHasWeightedCapacity(code);
                  final unlocked = certWeightedExamUnlocked(code, history);
                  return PrescriptionHub(
                    allCorrect:
                        justFinished != null &&
                        justFinished.wrongQuestionIds.isEmpty,
                    onReview: () => ctx.push('/cert/$code/review'),
                    onReport: () => ctx.push('/cert/$code/report'),
                    onWeightedExam: unlocked
                        ? () => ctx.push('/cert/$code/exam/weak')
                        : null,
                    weightedAttemptCount: nonReviewAttemptCount(code, history),
                    weightedLockedNote: hasCapacity ? null : '검증 문항 준비 중',
                  );
                },
                onOpenStudy: (taskId, section) => context.push(
                  studyDeepLink(widget.entry.certCode, taskId, section),
                ),
                onExit: () => context.pop(),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 로드 결과(표시 뱅크 = 차출+셔플 적용 / 지문·순서는 세션 기록용).
class _ExamLoad {
  const _ExamLoad({
    required this.bank,
    required this.optionOrders,
    required this.startedAt,
    required this.durationSec,
    required this.initialIndex,
    required this.initialPicked,
    required this.initialFlagged,
    required this.restored,
    required this.passingScore,
    this.nonce = '',
    this.progressRestored = true,
  });

  /// 세대 식별자 — 진행 레코드가 들고 다닌다(설계 §4.4.1).
  final String nonce;
  final QuestionBank bank;
  final Map<String, List<int>> optionOrders;
  final DateTime startedAt;
  final int durationSec;
  final int initialIndex;
  final Map<int, int> initialPicked;
  final Set<int> initialFlagged;
  final bool restored;

  /// 저장된 진행을 채택했는지(§4.4.1) — 복원 노트 문구가 이걸로 갈린다.
  final bool progressRestored;
  final int? passingScore; // 시험 가이드 메타(없으면 null)

  /// 스냅샷 복원 — 에셋을 읽지 않는다. 보기는 이미 표시 순서가 적용돼 있으므로
  /// `optionOrders`는 비운다(설계 §4.1).
  factory _ExamLoad.fromSnapshot(
    ExamSnapshot s,
    ExamProgress p, {
    required bool progressRestored,
  }) =>
      _ExamLoad(
        progressRestored: progressRestored,
        bank: QuestionBank(
          examGuideTaskId: s.taskId,
          taskTitle: '',
          certCode: s.certId,
          domain: 0,
          questions: s.questions,
        ),
        optionOrders: const {},
        startedAt: DateTime.tryParse(s.startedAtIso) ?? DateTime.now(),
        durationSec: s.durationSec,
        initialIndex: p.index,
        initialPicked: p.picked,
        initialFlagged: p.flagged.toSet(),
        restored: true,
        // 스냅샷이 합격선을 들고 온다 — 복원 경로는 에셋을 읽지 않으므로 여기서
        // 버리면 결과 화면 부제가 신규 시험과 달라진다(최종 리뷰 I-5).
        passingScore: s.passingScore,
        nonce: s.nonce,
      );
}
