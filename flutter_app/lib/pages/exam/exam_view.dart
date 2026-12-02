import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:go_router/go_router.dart';

import '../../content/question_text.dart';
import '../../content/quiz_widgets.dart';
import '../../data/cloud/feedback_service.dart';
import '../../data/domain_score.dart';
import '../../data/exam_session_store.dart';
import '../../data/history_store.dart';
import '../../data/wrong_skills.dart';
import '../../models/attempt_record.dart';
import '../../models/exam_snapshot.dart';
import '../../models/question.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_header.dart';
import 'exam_bits.dart';
import 'exam_clock.dart';
import '../../widgets/text.dart';

/// 모델 주입식 시험 러너(테스트 대상). 자산/localStorage 의존 없음.
///
/// 분해 — exam_page.dart에서 이동. 임포트 호환을 위해 exam_page.dart가
/// `ExamView`·`recordFinishedAttempt`를 재노출한다.
class ExamView extends StatefulWidget {
  const ExamView({
    super.key,
    required this.bank,
    required this.certId,
    required this.taskId,
    required this.startedAt,
    required this.durationSec,
    this.initialIndex = 0,
    this.initialPicked = const {},
    this.initialFlagged = const {},
    this.restored = false,
    this.progressRestored = true,
    this.onProgress,
    this.runNonce,
    this.onFinished,
    this.onExit,
    this.now,
    this.resultsActionsBuilder,
    this.onOpenStudy,
    this.passingScore,
    this.domainByTaskId = const {},
    this.domainNames = const {},
  });

  final QuestionBank bank;
  final String certId;
  final String taskId;
  final DateTime startedAt;
  final int durationSec;
  final int initialIndex;
  final Map<int, int> initialPicked;
  final Set<int> initialFlagged;
  final bool restored;

  /// 복원하면서 **저장된 진행까지 되살렸는지**(설계 §4.4.1). nonce가 어긋나거나 진행 키가
  /// 없으면 문항만 복원하고 index 0·무선택에서 시작하는데, 그때도 "이전 진행을
  /// 복원했습니다"를 띄우면 답이 하나도 없는 화면이 거짓말을 한다.
  final bool progressRestored;

  /// 진행 통지(설계 2026-10-24 §4.4). 가변부만 넘긴다 — 출제 문항은
  /// 스냅샷이 이미 들고 있다. `onChanged`와 당분간 공존하며, 페이지가 모두 옮겨간 뒤
  /// 구경로를 제거한다(expand → migrate → contract).
  final void Function(ExamProgress)? onProgress;

  /// 진행 레코드가 들고 다닐 세대 식별자. 스냅샷의 `nonce`와 같아야 짝으로 인정된다.
  final String? runNonce;
  final void Function(AttemptRecord)? onFinished;
  final VoidCallback? onExit;
  final DateTime Function()? now;

  /// 결과 화면 처방 허브 빌더. 제출 후 _results 렌더 시점에 호출되어
  /// 방금 끝난 응시(justFinished)를 반영 → 약점 모의고사 잠금해제 stale 방지.
  /// null이면 기존 동작(onExit "학습문서로" 버튼)을 유지(하위호환).
  final Widget Function(BuildContext context, AttemptRecord? justFinished)?
  resultsActionsBuilder;

  /// 오답 복기 카드의 개념 라벨 → 해당 Task 학습문서 이동. null이면 링크 숨김.
  final void Function(String taskId, String section)? onOpenStudy;

  /// 공식 합격선(1000점 만점 환산, 시험 가이드 메타). null이면 결과 부제에서 생략.
  final int? passingScore;

  /// Task → 도메인. 여러 도메인이 섞인 시험만 넘긴다 — 비어 있으면 결과에 도메인별
  /// 정답률을 그리지 않는다.
  final Map<String, int> domainByTaskId;

  /// 도메인 번호 → 공식 이름. 없으면 번호만 표시한다.
  final Map<int, String> domainNames;

  @override
  State<ExamView> createState() => _ExamViewState();
}

/// 제출 확인 창의 답. 닫거나 「계속 풀기」면 null이다.
enum _SubmitChoice { submit, unanswered }

class _ExamViewState extends State<ExamView> {
  late int _index = widget.bank.questions.isEmpty
      ? 0
      : widget.initialIndex.clamp(0, widget.bank.questions.length - 1);
  late final Map<int, int> _picked = {...widget.initialPicked};
  late final Set<int> _flagged = {...widget.initialFlagged};
  bool _submitted = false;
  bool _dialogOpen = false;

  /// 좁은 화면에서 문항 그리드를 펼쳤는지(UX-1). 기본 접힘 — 360px에서 65칩이 9줄
  /// (≈338px)을 차지해 지문을 첫 뷰포트 밖으로 밀어내던 것이 리뷰의 발견이다.
  /// 데스크톱(≥768)에서는 쓰이지 않는다.
  bool _gridExpanded = false;
  AttemptRecord? _justFinished; // 제출된 응시(처방 허브가 잠금/현재응시 계산에 사용)

  List<Question> get _qs => widget.bank.questions;
  DateTime _clock() => (widget.now ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    assert(
      widget.bank.questions.isNotEmpty,
      'ExamView requires a non-empty question bank',
    );
    // 남은 시간 계산·1초 타이머·만료 통지는 [ExamClock]이 소유한다 — 매초
    // 리빌드되는 범위를 시계로 좁히기 위해서다(리뷰 m-2). 자동 제출은 그
    // 위젯의 `onExpired`로 들어온다.
  }

  ExamProgress _progress() => ExamProgress(
        examId: 'exam:${widget.taskId}',
        nonce: widget.runNonce ?? '',
        index: _index,
        picked: _picked,
        flagged: _flagged.toList()..sort(),
      );

  void _persist() => widget.onProgress?.call(_progress());

  void _pick(int opt) {
    setState(() => _picked[_index] = opt);
    _persist();
  }

  void _toggleFlag() {
    setState(() {
      if (_flagged.contains(_index)) {
        _flagged.remove(_index);
      } else {
        _flagged.add(_index);
      }
    });
    _persist();
  }

  void _go(int i) {
    if (i < 0 || i >= _qs.length) return;
    setState(() => _index = i);
    _persist();
  }

  void _submit({required bool auto}) {
    if (_submitted) return;
    _submitted = true;
    if (auto && _dialogOpen && mounted) {
      Navigator.of(context).pop();
      _dialogOpen = false;
    }
    final wrong = <String>[];
    var correct = 0;
    for (var k = 0; k < _qs.length; k++) {
      if (_picked[k] == _qs[k].correct) {
        correct++;
      } else {
        wrong.add(_qs[k].id);
      }
    }
    final flaggedIds = [
      for (final i in _flagged.toList()..sort())
        if (i >= 0 && i < _qs.length) _qs[i].id,
    ];
    final spent = _clock().difference(widget.startedAt).inSeconds;
    final rec = AttemptRecord(
      certId: widget.certId,
      examId: 'exam:${widget.taskId}',
      mode: 'exam',
      date: _clock().toIso8601String(),
      correct: correct,
      total: _qs.length,
      wrongQuestionIds: wrong,
      flaggedQuestionIds: flaggedIds,
      presentedQuestionIds: [for (final q in _qs) q.id],
      wrongSkills: buildWrongSkills(_qs, _picked),
      durationSpentSec: spent > widget.durationSec ? widget.durationSec : spent,
    );
    _justFinished = rec;
    try {
      widget.onFinished?.call(rec);
    } finally {
      // 기록 저장(onFinished)이 실패해도 결과 화면은 연다 — 예외는 그대로 전파.
      if (mounted) setState(() {});
    }
  }

  Future<void> _onSubmitPressed() async {
    final unanswered = [
      for (var i = 0; i < _qs.length; i++)
        if (!_picked.containsKey(i)) i,
    ];
    if (unanswered.isEmpty && _flagged.isEmpty) {
      _submit(auto: false);
      return;
    }
    final left = [
      if (unanswered.isNotEmpty) '미답 ${unanswered.length}개',
      if (_flagged.isNotEmpty) '플래그한 문항 ${_flagged.length}개',
    ].join(', ');
    _dialogOpen = true;
    final choice = await showDialog<_SubmitChoice>(
      context: context,
      builder: (ctx) {
        final c = ctx.c;
        return AlertDialog(
          backgroundColor: c.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Radii.md),
            side: BorderSide(color: c.border),
          ),
          title: const Text('제출할까요?'),
          content: Text('전체 ${_qs.length}문항 중 $left가 남아 있습니다. '
              '제출하면 다시 풀 수 없습니다.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('계속 풀기'),
            ),
            if (unanswered.isNotEmpty)
              TextButton(
                onPressed: () => Navigator.pop(ctx, _SubmitChoice.unanswered),
                child: const Text('미답 문항으로'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, _SubmitChoice.submit),
              child: const Text('제출하기'),
            ),
          ],
        );
      },
    );
    _dialogOpen = false;
    if (!mounted || _submitted) return;
    if (choice == _SubmitChoice.submit) _submit(auto: false);
    if (choice == _SubmitChoice.unanswered) _go(unanswered.first);
  }

  /// 문항 번호 그리드 본체. 좁은 화면에서는 [_gridExpanded]일 때만 그린다(UX-1).
  ///
  /// ⚠️ 칩은 34dp다(2026-10-30 결정 — 65칩이 360px에서 9행에 들어가게 설계했다).
  /// 48dp로 키우면 그 설계를 되돌리므로, 대신 **간격을 8dp로** 둬 Material의
  /// 완화 조건(48 미만이면 최소 8dp 간격)을 맞춘다. 가드: `touch_target_test`.
  Widget _grid() => Wrap(
        spacing: Gap.sm,
        runSpacing: Gap.sm,
        children: [
          for (var k = 0; k < _qs.length; k++)
            GridChip(
              label: '${k + 1}',
              answered: _picked.containsKey(k),
              flagged: _flagged.contains(k),
              current: k == _index,
              onTap: () => _go(k),
            ),
        ],
      );

  /// 미답·플래그 점프 버튼(UX-2). 갈 곳이 없는 버튼은 아예 그리지 않는다 —
  /// 눌러도 안 움직이거나 비활성으로 남는 버튼보다 없는 쪽이 정직하다.
  List<Widget> _jumpButtons() {
    final unanswered = examNextIndex(
      from: _index,
      total: _qs.length,
      matches: (i) => !_picked.containsKey(i),
    );
    final flagged = examNextIndex(
      from: _index,
      total: _qs.length,
      matches: _flagged.contains,
    );
    return [
      if (unanswered != null)
        SecondaryButton(
          icon: Icons.radio_button_unchecked,
          label: '다음 미답',
          onTap: () => _go(unanswered),
        ),
      if (flagged != null)
        SecondaryButton(
          icon: Icons.flag_outlined,
          label: '다음 플래그',
          onTap: () => _go(flagged),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (_submitted) return _results(context);
    return LayoutBuilder(
      builder: (context, constraints) =>
          _runner(context, compact: constraints.maxWidth < examCompactBreakpoint),
    );
  }

  Widget _runner(BuildContext context, {required bool compact}) {
    final c = context.c;
    final t = Theme.of(context).textTheme;
    final q = _qs[_index];

    return SingleChildScrollView(
      // 문항마다 새 스크롤이다 — 같은 자리의 스크롤 뷰라 키가 없으면 앞 문항의
      // 위치를 물려받아 다음 지문의 위쪽과 결과의 점수가 가려진다.
      key: ValueKey(_index),
      padding: EdgeInsets.all(Gap.xl).copyWith(
          top: headerScrollInset(context),
          bottom: scrollBottomInset(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // 1초 타이머는 이 위젯이 소유한다 — 매초 리빌드가 시계로 한정된다(m-2).
              ExamClock(
                startedAt: widget.startedAt,
                durationSec: widget.durationSec,
                now: widget.now,
                onExpired: () => _submit(auto: true),
              ),
              const Spacer(),
              // 좁은 화면에서는 진행을 요약 칩 한 곳에만 둔다 — 두 곳에 같은 숫자를
              // 적으면 좁은 상단 행이 중복으로 차고, 요약 칩이 왜 있는지 흐려진다.
              if (!compact)
                Text('${_index + 1} / ${_qs.length}', style: t.labelSmall),
              // 상시 제출(UX-2). 하단 기본 버튼이 '제출'로 바뀌는 마지막 문항에서는
              // 숨긴다 — 제출은 어느 문항에서든 정확히 한 곳에만 있다.
              if (_index < _qs.length - 1) ...[
                const SizedBox(width: Gap.md),
                SecondaryButton(
                  icon: Icons.check_circle_outline,
                  label: '제출',
                  onTap: _onSubmitPressed,
                ),
              ],
            ],
          ),
          if (widget.restored)
            Padding(
              padding: const EdgeInsets.only(top: Gap.xs),
              child: Text(
                widget.progressRestored
                    ? '이전 진행을 복원했습니다.'
                    : '이전 진행은 복원하지 못해 처음부터 표시합니다.',
                style: t.labelSmall?.copyWith(color: c.textMuted),
              ),
            ),
          const SizedBox(height: Gap.md),
          if (compact) ...[
            Wrap(
              spacing: Gap.sm,
              runSpacing: Gap.sm,
              children: [
                ExamGridSummaryChip(
                  label: examGridSummaryLabel(
                    index: _index,
                    total: _qs.length,
                    answered: _picked.length,
                    flagged: _flagged.length,
                  ),
                  expanded: _gridExpanded,
                  onTap: () => setState(() => _gridExpanded = !_gridExpanded),
                ),
                ..._jumpButtons(),
              ],
            ),
            AnimatedSize(
              // DESIGN.md Motion: short 150–250ms, enter ease-out.
              // disableAnimations(접근성 7A)에서는 즉시 전환.
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              alignment: Alignment.topLeft,
              child: _gridExpanded
                  ? Padding(
                      padding: const EdgeInsets.only(top: Gap.md),
                      child: _grid(),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ] else ...[
            _grid(),
            if (_jumpButtons().isNotEmpty) ...[
              const SizedBox(height: Gap.md),
              Wrap(
                spacing: Gap.sm,
                runSpacing: Gap.sm,
                children: _jumpButtons(),
              ),
            ],
          ],
          const SizedBox(height: Gap.lg),
          QuestionText(q.stem, style: t.titleLarge),
          const SizedBox(height: Gap.lg),
          for (var k = 0; k < q.options.length; k++)
            OptionTile(
              text: q.options[k],
              selected: _picked[_index] == k,
              state: OptState.idle,
              onTap: () => _pick(k),
            ),
          const SizedBox(height: Gap.lg),
          Row(
            children: [
              if (_index > 0) ...[
                SecondaryButton(
                  icon: Icons.chevron_left,
                  label: '이전',
                  onTap: () => _go(_index - 1),
                ),
                const SizedBox(width: Gap.sm),
              ],
              SecondaryButton(
                icon: _flagged.contains(_index)
                    ? Icons.flag
                    : Icons.flag_outlined,
                label: _flagged.contains(_index) ? '플래그 해제' : '플래그',
                active: _flagged.contains(_index),
                onTap: _toggleFlag,
              ),
              const Spacer(),
              SizedBox(
                width: 130,
                child: PrimaryButton(
                  label: _index < _qs.length - 1 ? '다음' : '제출',
                  onTap: _index < _qs.length - 1
                      ? () => _go(_index + 1)
                      : _onSubmitPressed,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _results(BuildContext context) {
    final pass = widget.passingScore;
    return SingleChildScrollView(
      key: const ValueKey('results'),
      padding: EdgeInsets.all(Gap.xl).copyWith(
          top: headerScrollInset(context),
          bottom: scrollBottomInset(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ResultsView(
            bank: widget.bank,
            picked: _picked,
            flagged: _flagged,
            domainScores: buildDomainScores(
              questions: widget.bank.questions,
              picked: _picked,
              domainByTaskId: widget.domainByTaskId,
              domainNames: widget.domainNames,
            ),
            onOpenStudy: widget.onOpenStudy,
            // D2 — 문항 오류 신고. 이 뷰가 `certId` 를 이미 알고 자격증 모의고사도
            // 이 뷰를 재사용하므로, 이 한 자리가 시험·자격증 모의고사 두 화면을
            // 덮는다. ⚠️ `q.options` 는 **이미 셔플이 적용된** 보기라 그대로 담으면
            // 사용자가 본 순서가 된다(설계 §7-2).
            onReport: (q, picked) => context.push(
              '/feedback',
              extra: (
                kind: FeedbackKind.question,
                context: FeedbackContext(
                  certCode: widget.certId,
                  taskId: q.examGuideTaskId,
                  questionId: q.id,
                  shownOptions: q.options,
                  pickedIndex: picked,
                ),
              ),
            ),
            // 합격선은 자격증마다 다르다(700/720/750) — 메타가 없으면 지어내지 않는다.
            subtitle: pass == null
                ? '플래그 ${_flagged.length}개'
                : '플래그 ${_flagged.length}개 · 실제 합격선은 1000점 만점 환산 $pass점(정답률과 다름)',
          ),
          const SizedBox(height: Gap.lg),
          if (widget.resultsActionsBuilder != null)
            widget.resultsActionsBuilder!(context, _justFinished)
          else if (widget.onExit != null)
            SizedBox(
              width: 180,
              child: PrimaryButton(label: '학습문서로', onTap: widget.onExit),
            ),
        ],
      ),
    );
  }
}

/// 제출된 응시를 이력에 기록하고 진행 세션을 정리한다(ExamPage·CertExamPage 공용).
/// 기록 저장이 실패해도(localStorage 쿼터 초과 등) 제출된 세션은 정리하고,
/// 예외는 호출자로 전파한다(전역 핸들러가 로그).
void recordFinishedAttempt(
  AttemptRecord r, {
  required HistoryStore history,
  required ExamSessionStore sessions,
  required String examId,
}) {
  try {
    history.add(r);
  } finally {
    sessions.clear(examId); // 구포맷 단일 키
    sessions.clearRun(examId); // 스냅샷·진행 두 키(설계 §4.6)
  }
}
