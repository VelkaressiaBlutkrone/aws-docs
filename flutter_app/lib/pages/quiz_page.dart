import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart' show rootBundle;
import 'package:go_router/go_router.dart';

import '../content/question_text.dart';
import '../content/quiz_widgets.dart';
import '../content/study_deep_link.dart';
import '../data/cloud/feedback_service.dart';
import '../data/content_index.dart';
import '../data/history_store.dart';
import '../data/mock_exam.dart';
import '../data/wrong_skills.dart';
import '../models/attempt_record.dart';
import '../models/question.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/state_views.dart';
import '../widgets/text.dart';
import 'exam/exam_bits.dart' show SecondaryButton;

/// 얇은 로더: 자산에서 QuestionBank를 읽어 5문항 차출+선택지 셔플 후 QuizView에 주입.
class QuizPage extends StatefulWidget {
  const QuizPage({super.key, required this.entry});
  final ContentEntry entry;

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  // late(재할당은 에러 재시도에서만): 리빌드 시 재샘플링 방지 — 풀이 중 문항이
  // 바뀌면 안 된다.
  Future<QuestionBank>? _future;
  final _store = HistoryStore();

  Future<QuestionBank> _load() async {
    final raw = await rootBundle.loadString(widget.entry.questionsAsset);
    final bank =
        QuestionBank.fromJson(json.decode(raw) as Map<String, dynamic>);
    final rng = Random();
    final sampled = samplePool(bank.questions, taskSampleCount, rng);
    final shuffled =
        applyOptionOrders(sampled, randomOptionOrders(sampled, rng));
    return QuestionBank(
      examGuideTaskId: bank.examGuideTaskId,
      taskTitle: bank.taskTitle,
      certCode: bank.certCode,
      domain: bank.domain,
      questions: shuffled,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      backgroundColor: c.bg,
      extendBodyBehindAppBar: true, // 글래스 헤더 — 인벤토리 §5
      appBar: AppHeader.document(
        sectionLabel: widget.entry.title,
        title: '연습 문제',
      ),
      body: FutureBuilder<QuestionBank>(
        future: _future ??= _load(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(
                child: LoadingView(label: '연습 문제를 불러오고 있습니다…'));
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
          final bank = snap.data;
          if (bank == null || bank.questions.isEmpty) {
            return const Center(
              child: EmptyView(
                title: '검증된 연습 문제가 아직 없습니다.',
                description: '사람 검수를 통과한 문항만 출제합니다.',
              ),
            );
          }
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Layout.exam),
              child: QuizView(
                key: ObjectKey(bank), // 다시 풀기는 새 러너다
                bank: bank,
                certId: widget.entry.certForHistory,
                // 화살표로 쓰면 setState 가 Future 를 받아 디버그에서 막힌다.
                onRetry: () => setState(() {
                  _future = null;
                }),
                onOpenStudy: (taskId, section) => context.push(
                    studyDeepLink(widget.entry.certCode, taskId, section)),
                onExit: () => context.go(studyDeepLink(
                    widget.entry.certCode, widget.entry.taskId, '')),
                onFinished: (rec) => recordPracticeAttempt(
                  rec,
                  history: _store,
                  onSaveFailure: (_) => notifyAttemptSaveFailure(context),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 연습·복습 응시를 이력에 기록한다(QuizPage·ReviewPage 공용).
/// 저장이 실패하면(localStorage 쿼터 초과 등) [onSaveFailure]로 사용자에게 알린
/// 뒤 예외를 전파한다 — 호출자의 finally가 화면을 정리하고 전역 핸들러가 로그한다.
void recordPracticeAttempt(
  AttemptRecord r, {
  required HistoryStore history,
  required void Function(Object error) onSaveFailure,
}) {
  try {
    history.add(r);
  } catch (e) {
    onSaveFailure(e);
    rethrow;
  }
}

/// 모델 주입식 연습 러너(즉시 공개). 테스트 대상.
class QuizView extends StatefulWidget {
  const QuizView({
    super.key,
    required this.bank,
    required this.certId,
    this.mode = 'practice',
    this.examId,
    this.onFinished,
    this.resultsExtra,
    this.onRetry,
    this.onOpenStudy,
    this.onExit,
  });

  /// 결과의 「다시 풀기」 — 소유자가 새 문항을 차출한다. null 이면 숨긴다.
  final VoidCallback? onRetry;

  /// 오답 카드의 개념 → 학습문서 절.
  final void Function(String taskId, String section)? onOpenStudy;

  /// 결과의 「학습문서로」. null 이면 숨긴다.
  final VoidCallback? onExit;

  /// 결과 화면의 점수 아래에 붙일 것. [onFinished] 뒤에 불린다.
  final WidgetBuilder? resultsExtra;

  final QuestionBank bank;
  final String certId;

  /// 기록 모드: 'practice'(기본) | 'review'. 헤드라인 통계 분리용.
  final String mode;

  /// 기록 examId. null이면 'practice:${bank.examGuideTaskId}'.
  final String? examId;
  final void Function(AttemptRecord)? onFinished;

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  int _index = 0;
  final _picked = <int, int>{};
  final _revealed = <int>{};
  final _startedAt = DateTime.now();
  bool _finished = false;

  List<Question> get _qs => widget.bank.questions;

  void _finish() {
    final wrong = <String>[];
    var correct = 0;
    for (var k = 0; k < _qs.length; k++) {
      if (_picked[k] == _qs[k].correct) {
        correct++;
      } else {
        wrong.add(_qs[k].id);
      }
    }
    final rec = AttemptRecord(
      certId: widget.certId,
      examId: widget.examId ?? 'practice:${widget.bank.examGuideTaskId}',
      mode: widget.mode,
      date: DateTime.now().toIso8601String(),
      correct: correct,
      total: _qs.length,
      wrongQuestionIds: wrong,
      flaggedQuestionIds: const [],
      presentedQuestionIds: [for (final q in _qs) q.id],
      wrongSkills: buildWrongSkills(_qs, _picked),
      durationSpentSec: DateTime.now().difference(_startedAt).inSeconds,
    );
    _finished = true;
    try {
      widget.onFinished?.call(rec);
    } finally {
      // 기록 저장(onFinished)이 실패해도 결과 화면은 연다 — 예외는 그대로
      // 전파한다(ExamView와 같은 계약). 저장 실패 알림은 소유자가 띄운다.
      if (mounted) setState(() {});
    }
  }

  /// 연습을 마친 뒤 갈 곳. 점수 바로 아래에 둔다 — 카드 목록 끝이면 못 찾는다.
  Widget? _afterActions() {
    final retry = widget.onRetry, exit = widget.onExit;
    if (retry == null && exit == null) return null;
    return Wrap(
      spacing: Gap.sm,
      runSpacing: Gap.sm,
      children: [
        if (retry != null)
          SecondaryButton(
              icon: Icons.refresh, label: '다시 풀기', onTap: retry),
        if (exit != null)
          SecondaryButton(
              icon: Icons.menu_book_outlined, label: '학습문서로', onTap: exit),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return SingleChildScrollView(
        key: const ValueKey('results'),
        padding: EdgeInsets.all(Gap.xl).copyWith(
            top: headerScrollInset(context),
            bottom: scrollBottomInset(context)),
        child: ResultsView(
          bank: widget.bank,
          picked: _picked,
          summaryExtra:
              widget.resultsExtra?.call(context) ?? _afterActions(),
          onOpenStudy: widget.onOpenStudy,
          // D2 — 문항 오류 신고. 뱅크가 `certCode` 를 들고 있어 이 뷰가 바로
          // 보낸다. ⚠️ `q.options` 는 이미 셔플이 적용된 보기다(설계 §7-2).
          onReport: (q, picked) => context.push(
            '/feedback',
            extra: (
              kind: FeedbackKind.question,
              context: FeedbackContext(
                certCode: widget.bank.certCode,
                taskId: q.examGuideTaskId,
                questionId: q.id,
                shownOptions: q.options,
                pickedIndex: picked,
              ),
            ),
          ),
        ),
      );
    }
    final c = context.c;
    final t = Theme.of(context).textTheme;
    final q = _qs[_index];
    final revealed = _revealed.contains(_index);
    final picked = _picked[_index];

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
          Text('문항 ${_index + 1} / ${_qs.length}', style: t.labelSmall),
          const SizedBox(height: Gap.sm),
          QuestionText(q.stem, style: t.titleLarge),
          const SizedBox(height: Gap.lg),
          for (var k = 0; k < q.options.length; k++)
            OptionTile(
              text: q.options[k],
              selected: picked == k,
              state: !revealed
                  ? OptState.idle
                  : k == q.correct
                      ? OptState.correct
                      : (picked == k ? OptState.wrong : OptState.idle),
              onTap: revealed ? null : () => setState(() => _picked[_index] = k),
            ),
          const SizedBox(height: Gap.lg),
          if (revealed) ...[
            ExplainBox(
                bg: c.accentWeak,
                bar: c.accent,
                label: '해설',
                text: q.explanation),
            if (picked != null &&
                picked != q.correct &&
                q.wrongExplanations[picked] != null)
              Padding(
                padding: const EdgeInsets.only(top: Gap.sm),
                child: ExplainBox(
                    bg: c.wrongWeak,
                    bar: c.wrong,
                    label: '왜 아닌가',
                    text: q.wrongExplanations[picked]!),
              ),
            const SizedBox(height: Gap.lg),
            PrimaryButton(
              label: _index < _qs.length - 1 ? '다음' : '결과 보기',
              onTap: () {
                if (_index < _qs.length - 1) {
                  setState(() => _index++);
                } else {
                  _finish();
                }
              },
            ),
          ] else
            PrimaryButton(
              label: '확인',
              onTap: picked == null
                  ? null
                  : () => setState(() => _revealed.add(_index)),
            ),
        ],
      ),
    );
  }
}
