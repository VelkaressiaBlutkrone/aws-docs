import 'package:flutter/material.dart' hide Text;
import 'package:go_router/go_router.dart';

import '../content/reset_dialog.dart';
import '../content/study_deep_link.dart';
import '../data/concept_report.dart';
import '../data/content_index.dart';
import '../data/history_store.dart';
import '../data/question_banks.dart';
import '../data/study_reset.dart';
import '../data/task_score_report.dart';
import '../data/weighted_exam.dart' show certWeightedExamUnlocked;
import '../data/wrong_answer_index.dart';
import '../models/certification.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/focus_ring.dart';
import '../widgets/state_views.dart';
import '../widgets/touch_target.dart';
import '../widgets/text.dart';

/// 약점 리포트: cert의 Task별 정답률 표 + 70% 미만 Task 학습문서 처방.
class ReportPage extends StatefulWidget {
  const ReportPage({super.key, required this.cert, this.backend});
  final Certification cert;

  /// 테스트 주입구 — VM의 `defaultBackend()`는 호출마다 별도 `MemoryBackend`라
  /// 이것이 없으면 심은 응시 기록을 페이지가 보지 못한다(`HomePage.backend`와
  /// 같은 사정). 프로덕션은 null이라 동작이 바뀌지 않는다.
  final KvBackend? backend;

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  late final _history = HistoryStore(backend: widget.backend);
  Future<_ReportLoad>? _future;

  Future<void> _resetCert() async {
    final attempts =
        _history.all().where((r) => r.certId == widget.cert.code).length;
    final ok = await confirmReset(
      context,
      title: '${widget.cert.code} 학습 기록 초기화',
      message: '이 자격증의 응시 기록 $attempts회와 오답노트·약점 리포트·학습 일정·열람 기록·'
          '진행 중인 시험·약점 모의고사 잠금 해제 상태가 모두 삭제됩니다. 다른 자격증은 그대로입니다.',
    );
    if (!ok || !mounted) return;
    resetCert(widget.cert.code);
    setState(() {
      _future = null;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.cert.code} 학습 기록을 초기화했습니다.')),
      );
    }
  }

  Future<_ReportLoad> _load() async {
    final entries = contentFor(widget.cert.code);
    final taskByQuestionId = <String, String>{};
    final questionMeta =
        <String, ({String taskId, String skill, String section})>{};
    final taskTitleById = <String, String>{};
    final taskOrder = <String>[];
    // 제목·순서는 **전 엔트리**에서 모은다(문항 0인 학습문서 Task도 목록에 든다).
    for (final e in entries) {
      taskTitleById[e.taskId] = e.title;
      taskOrder.add(e.taskId);
    }
    // 뱅크는 공용 로더로 — 문항 0 Task 생략(404 방지) + 병렬 + 순서 보존(리뷰 M-4).
    final loaded = await loadQuestionBanks(entries);
    for (final l in loaded.completeBanks) {
      for (final q in l.bank.questions) {
        taskByQuestionId[q.id] = l.entry.taskId;
        questionMeta[q.id] =
            (taskId: l.entry.taskId, skill: q.skill, section: q.section);
      }
    }
    final history = _history.all();
    final report = TaskScoreReport.build(
      certId: widget.cert.code,
      history: history,
      taskByQuestionId: taskByQuestionId,
      taskOrder: taskOrder,
    );
    final conceptByTask = buildConceptReport(
      certId: widget.cert.code,
      history: history,
      questionMeta: questionMeta,
    );
    return _ReportLoad(
        report: report,
        taskTitleById: taskTitleById,
        conceptByTask: conceptByTask,
        wrongCount: WrongAnswerIndex.build(
          certId: widget.cert.code,
          history: history,
          taskByQuestionId: taskByQuestionId,
        ).weakEntries().length,
        weakExamOpen: certWeightedExamUnlocked(widget.cert.code, history));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      backgroundColor: c.bg,
      extendBodyBehindAppBar: true, // 글래스 헤더 — 인벤토리 §5
      appBar: AppHeader.document(
        sectionLabel: widget.cert.code,
        title: '약점 리포트',
        actions: [
          HeaderIconButton(
            onTap: _resetCert,
            tooltip: '이 자격증 학습 기록 초기화',
            icon: Icons.delete_outline,
          ),
        ],
      ),
      body: FutureBuilder<_ReportLoad>(
        future: _future ??= _load(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(
                child: LoadingView(label: '약점 리포트를 계산하고 있습니다…'));
          }
          final data = snap.data;
          if (snap.hasError || data == null) {
            return Center(
              child: ErrorView(
                message: '리포트를 불러오지 못했습니다.',
                onRetry: () => setState(() {
                  _future = null;
                }),
                onHome: () => context.go('/'),
              ),
            );
          }
          return _body(context, data);
        },
      ),
    );
  }

  // context: Scaffold body 아래(FutureBuilder builder) — headerScrollInset용.
  Widget _body(BuildContext context, _ReportLoad d) {
    final c = context.c;
    final t = Theme.of(context).textTheme;
    final r = d.report;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Layout.exam),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(Gap.xl).copyWith(
              top: headerScrollInset(context),
              bottom: scrollBottomInset(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('약점 리포트', style: t.headlineSmall),
              const SizedBox(height: Gap.sm),
              Text(
                  '연습·시험에서의 문항별 최신 결과로 Task별 정답률을 계산합니다(복습 제외). '
                  '응시 문항이 $kProvisionalMinAttempts문항 미만이면 잠정 결과로 표시합니다.',
                  style: t.bodyMedium),
              const SizedBox(height: Gap.lg),
              if (!r.hasAnyAttempt)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Gap.xl2),
                  child: Center(
                    child: EmptyView(
                      title: '아직 리포트가 없습니다',
                      description: '모의고사나 연습을 풀면 Task별 약점이 여기 표시됩니다.',
                      ctaLabel: '모의고사 시작하기',
                      onCta: () =>
                          context.push('/cert/${widget.cert.code}/exam'),
                    ),
                  ),
                )
              else ...[
                _summary(c, t, r),
                _prescriptions(c, d),
                const SizedBox(height: Gap.lg),
                ..._groups(c, t, d),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// 다음 행동. 열린 것만 보인다 — 잠긴 이유는 자격증 상세의 도구 목록이 말한다.
  Widget _prescriptions(AppColors c, _ReportLoad d) {
    final code = widget.cert.code;
    Widget link(String label, String route) => TouchTarget(
          child: FocusTap(
            radius: Radii.sm,
            onTap: () => context.push(route),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
              child: Text(label,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      fontVariations: Wght.w700,
                      color: c.accent)),
            ),
          ),
        );
    final links = [
      if (d.weakExamOpen) link('약점 집중 모의고사 →', '/cert/$code/exam/weak'),
      if (d.wrongCount > 0)
        link('오답노트 ${d.wrongCount}문항 →', '/cert/$code/review'),
    ];
    if (links.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Gap.sm),
      child: Wrap(spacing: Gap.lg, children: links),
    );
  }

  List<Widget> _groups(AppColors c, TextTheme t, _ReportLoad d) {
    final g = groupTaskScores(d.report.tasks);
    List<Widget> section(String title, List<TaskScore> list) => [
          if (list.isNotEmpty) ...[
            Text('$title ${list.length}개', style: t.titleMedium),
            const SizedBox(height: Gap.sm),
            for (final s in list) _row(c, t, d, s),
            const SizedBox(height: Gap.lg),
          ],
        ];
    return [
      ...section('약점', g.weak),
      ...section('잠정', g.provisional),
      ...section('양호', g.ok),
      // 미응시는 대개 가장 많아 펼쳐 두면 약점을 밀어낸다(AG-10).
      if (g.unattempted.isNotEmpty)
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: EdgeInsets.zero,
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            title: Text('미응시 Task ${g.unattempted.length}개',
                style: t.titleMedium),
            children: [for (final s in g.unattempted) _row(c, t, d, s)],
          ),
        ),
    ];
  }

  Widget _summary(AppColors c, TextTheme t, TaskScoreReport r) {
    final pct = ((r.overallRate ?? 0) * 100).round();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Gap.lg),
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Text('전체 정답률', style: t.labelLarge?.copyWith(color: c.textMuted)),
          const SizedBox(width: Gap.md),
          Text('$pct%',
              style: t.titleLarge
                  ?.copyWith(color: c.accentStrong, fontFamily: AppTheme.monoFamily)),
          const Spacer(),
          Text('정답 ${r.correctTotal} / 응시 ${r.attemptedTotal}문항',
              style: t.labelLarge?.copyWith(color: c.textMuted)),
        ],
      ),
    );
  }

  Widget _row(AppColors c, TextTheme t, _ReportLoad d, TaskScore s) {
    final title = d.taskTitleById[s.taskId] ?? s.taskId;
    final isWeak = s.status == TaskStatus.weak;
    final isUnattempted = s.status == TaskStatus.unattempted;
    // 표본이 적으면 맞고 틀림을 색으로 단정하지 않는다. 처방 링크는 그대로 둔다.
    final isProvisional = s.isProvisional;
    final emphasizeWeak = isWeak && !isProvisional;
    final Color tone = isUnattempted || isProvisional
        ? c.textMuted
        : (isWeak ? c.wrong : c.correct);
    final String rateLabel =
        isUnattempted ? '미응시' : '정답률 ${((s.rate ?? 0) * 100).round()}%';
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.sm),
      child: Container(
        padding: const EdgeInsets.all(Gap.lg),
        decoration: BoxDecoration(
          color: emphasizeWeak ? c.wrongWeak : c.surface,
          borderRadius: BorderRadius.circular(Radii.md),
          border: Border.all(
              color: emphasizeWeak
                  ? c.wrong.withValues(alpha: 0.35)
                  : c.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: t.titleMedium)),
                const SizedBox(width: Gap.md),
                Text(rateLabel,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800, fontVariations: Wght.w800,
                        color: tone)),
              ],
            ),
            const SizedBox(height: Gap.xs),
            Row(
              children: [
                Expanded(
                  child: Text(
                      isUnattempted
                          ? '총 ${s.total}문항'
                          : '응시 ${s.attempted}/${s.total}문항'
                              '${isProvisional ? ' · 표본 적음 · 잠정' : ''}',
                      style: t.labelSmall),
                ),
                // 약점이 아니어도 문서로 돌아갈 수 있어야 한다(AG-10).
                  // A6-6: 패딩이 없어 탭 영역이 텍스트 크기(21.7dp)였다.
                  // 도색은 그대로 두고 탭 영역만 48dp로 넓힌다.
                  TouchTarget(
                    child: FocusTap(
                      radius: Radii.sm,
                      onTap: () => context
                          .push('/cert/${widget.cert.code}/study/${s.taskId}'),
                      child: Text('학습문서 →',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              fontVariations: Wght.w700,
                              color: c.accent)),
                    ),
                  ),
              ],
            ),
            // 약점 Task: 놓친 개념 칩 + 섹션 딥링크(C-중량). DESIGN.md D3:
            // 칩=중립 라벨, 액센트는 링크에만.
            if (isWeak && (d.conceptByTask[s.taskId]?.isNotEmpty ?? false)) ...[
              const SizedBox(height: Gap.md),
              Text('놓친 개념',
                  style: t.labelSmall),
              const SizedBox(height: Gap.xs),
              Wrap(
                spacing: Gap.sm,
                runSpacing: Gap.xs,
                children: [
                  for (final mc in d.conceptByTask[s.taskId]!)
                    _ConceptLink(
                      cert: widget.cert.code,
                      taskId: s.taskId,
                      concept: mc,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 약점 리포트의 놓친 개념 한 칩 — 라벨(중립) + 섹션 딥링크(액센트).
/// section 있으면 ?at= 딥링크, 없으면 문서 최상단.
class _ConceptLink extends StatelessWidget {
  const _ConceptLink(
      {required this.cert, required this.taskId, required this.concept});
  final String cert;
  final String taskId;
  final MissedConcept concept;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // A6-6: 세로 패딩이 4dp라 탭 영역이 30dp였다. 도색은 그대로 두고 탭 영역만
    // 48dp로 넓힌다(TouchTarget은 FocusRing **바깥** — DESIGN.md Touch targets).
    return TouchTarget(
      child: InsetFocusRing(
        borderRadius: BorderRadius.circular(Radii.full),
        child: InkWell(
          onTap: () =>
              context.push(studyDeepLink(cert, taskId, concept.section)),
          borderRadius: BorderRadius.circular(Radii.full),
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: Gap.sm, vertical: Gap.xs),
          decoration: BoxDecoration(
            color: c.surface2,
            borderRadius: BorderRadius.circular(Radii.full),
            border: Border.all(color: c.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(concept.skill,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      fontVariations: Wght.w700,
                      color: c.textMuted)),
              const SizedBox(width: Gap.xs),
              Text('→',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      fontVariations: Wght.w700,
                      color: c.accentStrong)),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

/// 로드 결과(리포트 + Task 제목 조회 + Task별 놓친 개념).
class _ReportLoad {
  const _ReportLoad({
    required this.report,
    required this.taskTitleById,
    required this.conceptByTask,
    required this.wrongCount,
    required this.weakExamOpen,
  });
  final int wrongCount;
  final bool weakExamOpen;
  final TaskScoreReport report;
  final Map<String, String> taskTitleById;
  final Map<String, List<MissedConcept>> conceptByTask;
}
