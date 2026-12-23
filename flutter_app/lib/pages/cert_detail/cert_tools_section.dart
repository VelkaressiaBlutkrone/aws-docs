import 'package:flutter/material.dart' hide Text;
import 'package:go_router/go_router.dart';

import '../../data/content_index.dart';
import '../../data/weighted_exam.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/focus_ring.dart';
import '../../widgets/text.dart';

/// 자격증의 학습 도구 모음(AG-05). 문서 24편 아래에 묻혀 있던 네 도구와, 이 화면에
/// 길이 없던 통합 모의고사·오디오를 요약본 위에 모은다.
///
/// 카드 격자가 아니라 **줄 목록**이다 — DESIGN.md 는 아이콘 카드 격자를 금지한다.
class CertToolsSection extends StatelessWidget {
  const CertToolsSection({
    super.key,
    required this.entries,
    required this.wrongCount,
    required this.attemptCount,
    required this.audioCount,
  });

  final List<ContentEntry> entries;

  /// 오답노트에 남은 문항 수. 0 이면 열 것이 없어 줄을 잠근다.
  final int? wrongCount;
  final int attemptCount;

  /// 들을 수 있는 강의 수(재생할 수 없는 빌드면 0). 0 이면 줄을 그리지 않는다.
  final int audioCount;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final code = entries.first.certCode;
    final hasQuestions = entries.any((e) => e.questionCount > 0);
    final capacity = certExamHasWeightedCapacity(code);
    final enough = attemptCount >= kWeightedExamMinAttempts;
    const lack = '공식 도메인 비중을 적용할 검증 문항이 더 필요합니다';
    final tools = <_Tool>[
      if (hasQuestions) ...[
        _Tool(AppIcons.toolExam, '통합 모의고사',
            capacity ? '실전과 같은 문항 수와 시간' : lack,
            capacity ? '/cert/$code/exam' : null),
        _Tool(
            AppIcons.toolWeak,
            '약점 집중 모의고사',
            !capacity
                ? lack
                : enough
                    ? '자주 틀린 Task를 더 출제합니다'
                    : '응시 기록이 3회 쌓이면 열립니다 ($attemptCount/$kWeightedExamMinAttempts)',
            capacity && enough ? '/cert/$code/exam/weak' : null),
        _Tool(
            AppIcons.toolReview,
            '오답노트',
            switch (wrongCount) {
              null => '오답 수를 확인하려면 다시 불러오세요',
              0 => '틀린 문항이 없습니다',
              _ => '틀린 $wrongCount문항 다시 풀기',
            },
            wrongCount == 0 ? null : '/cert/$code/review'),
        _Tool(AppIcons.toolReport, '약점 리포트', 'Task별 정답률',
            '/cert/$code/report'),
      ],
      _Tool(AppIcons.toolPlan, '학습 일정', '시험일까지 무엇을 언제 공부할지',
          '/cert/$code/plan'),
      if (audioCount > 0)
        _Tool(AppIcons.toolAudio, '오디오 강의', '강의 $audioCount개',
            '/cert/$code/audio'),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.xl2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('학습 도구', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: Gap.md),
          Container(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(Radii.md),
              border: Border.all(color: c.border),
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                final cols = box.maxWidth >= 640 ? 2 : 1;
                return Column(
                  children: [
                    for (var i = 0; i < tools.length; i += cols) ...[
                      if (i > 0) Divider(height: 1, color: c.border),
                      Row(
                        children: [
                          for (var k = 0; k < cols; k++)
                            Expanded(
                              child: i + k < tools.length
                                  ? _ToolRow(tools[i + k])
                                  : const SizedBox.shrink(),
                            ),
                        ],
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Tool {
  const _Tool(this.icon, this.title, this.note, this.route);
  final List<String> icon;
  final String title;
  final String note;

  /// null 이면 잠긴 도구 — [note] 가 이유를 말한다.
  final String? route;
}

class _ToolRow extends StatelessWidget {
  const _ToolRow(this.tool);
  final _Tool tool;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = Theme.of(context).textTheme;
    final route = tool.route;
    final open = route != null;
    return FocusTap(
      onTap: open ? () => context.push(route) : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.sm),
          child: Row(
            children: [
              AppIcon(tool.icon, color: open ? c.accent : c.textFaint),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tool.title,
                        style: t.titleMedium
                            ?.copyWith(color: open ? c.text : c.textMuted)),
                    Text(tool.note,
                        style: t.bodySmall?.copyWith(color: c.textMuted)),
                  ],
                ),
              ),
              if (open)
                Icon(Icons.chevron_right, size: 18, color: c.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
