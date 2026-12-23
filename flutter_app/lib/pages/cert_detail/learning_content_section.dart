import 'package:flutter/material.dart' hide Text;
import 'package:go_router/go_router.dart';

import '../../data/content_index.dart';
import '../../data/study_progress.dart';
import '../../theme/app_theme.dart';
import '../../widgets/badges.dart';
import '../../widgets/focus_ring.dart';
import '../../widgets/text.dart';

/// 검증된 학습 콘텐츠(학습문서 + 연습 문제) 진입 섹션 + 진행률 배너.
/// (PR4 분해 — cert_detail_page.dart에서 이동.)
class LearningContentSection extends StatelessWidget {
  const LearningContentSection({
    super.key,
    required this.entries,
    required this.weakByTask,
    this.progress,
    this.guideTaskCount,
  });
  final List<ContentEntry> entries;
  final Map<String, int> weakByTask;
  final StudyProgress? progress;
  final int? guideTaskCount;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = Theme.of(context).textTheme;
    final split = guideTaskCount != null && guideTaskCount! < entries.length;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: Gap.xl2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book_outlined, size: 18, color: c.accent),
              const SizedBox(width: 8),
              Text('학습 콘텐츠 · 검증 문항', style: t.headlineSmall),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            split
                ? '공식 시험 가이드의 Task $guideTaskCount개를 학습 문서 ${entries.length}편으로 나눴습니다. 문서 번호는 학습 순서입니다.'
                : 'AWS 공식 출처로 검증한 한국어 학습문서와 연습 문제.',
            style: t.bodyMedium,
          ),
          const SizedBox(height: Gap.lg),
          if (progress != null && progress!.hasAny) ...[
            _ProgressBanner(progress: progress!),
            const SizedBox(height: Gap.lg),
          ],
          for (final (i, e) in entries.indexed) ...[
            if (i == 0 || entries[i - 1].domain != e.domain)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Gap.sm),
                child: Text('도메인 ${e.domain}', style: t.titleMedium),
              ),
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: FocusTap(
                onTap: () =>
                    context.push('/cert/${e.certCode}/study/${e.taskId}'),
                child: Container(
                  padding: const EdgeInsets.all(Gap.lg),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(Radii.md),
                    border: Border.all(color: c.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${split ? '문서' : 'Task'} ${taskNumberLabel(e.taskId)} · ${e.title}',
                              style: t.titleMedium,
                            ),
                            const SizedBox(height: Gap.xs),
                            Wrap(
                              spacing: Gap.sm,
                              runSpacing: Gap.sm,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (progress?.viewedTaskIds.contains(e.taskId) ?? false)
                                  Text('열람함', style: t.labelMedium?.copyWith(color: c.textMuted)),
                                if (e.questionCount > 0)
                                  AppBadge(
                                    label: '검증 문항 ${e.questionCount}',
                                    bg: c.correctWeak,
                                    fg: c.correct,
                                    vPad: 3,
                                  ),
                                if ((weakByTask[e.taskId] ?? 0) > 0)
                                  AppBadge(
                                    label: '오답 ${weakByTask[e.taskId]}',
                                    bg: c.wrongWeak,
                                    fg: c.wrong,
                                    vPad: 3,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '학습문서 →',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          fontVariations: Wght.w700,
                          color: c.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 학습 진행률 배너(열람률 + 최고 정답률 + 마지막 응시일). 정직 표기 툴팁.
class _ProgressBanner extends StatelessWidget {
  const _ProgressBanner({required this.progress});
  final StudyProgress progress;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = Theme.of(context).textTheme;
    final p = progress;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Gap.lg),
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: c.border),
      ),
      child: Wrap(
        spacing: Gap.xl,
        runSpacing: Gap.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Tooltip(
            message: '학습 자료가 추가되면 진도율이 변할 수 있습니다.',
            child: _stat(c, t, '문서 열람', '${p.viewedCount}/${p.totalDocs}'),
          ),
          if (p.bestRatePct != null) _stat(c, t, '최고 정답률', '${p.bestRatePct}%'),
          if (p.lastAttemptIso != null)
            _stat(c, t, '마지막 응시', p.lastAttemptIso!.split('T').first),
        ],
      ),
    );
  }

  Widget _stat(AppColors c, TextTheme t, String label, String value) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: t.labelSmall),
      const SizedBox(height: 2),
      Text(
        value,
        style: t.titleMedium?.copyWith(
          color: c.accentStrong,
          fontFamily: AppTheme.monoFamily,
        ),
      ),
    ],
  );
}
