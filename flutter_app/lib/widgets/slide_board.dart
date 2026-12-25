import 'package:flutter/material.dart' hide Text;

import '../data/slide_lesson.dart';
import '../models/question.dart';
import '../theme/app_theme.dart';
import 'focus_ring.dart';
import 'slide_controls.dart';
import 'text.dart';

class SlideBoard extends StatelessWidget {
  const SlideBoard({
    super.key,
    required this.lesson,
    required this.scene,
    required this.part,
  });
  final SlideLesson lesson;
  final int scene, part;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = Theme.of(context).textTheme;
    if (scene == 2) {
      return Table(
        columnWidths: const {0: FlexColumnWidth(1.15)},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        border: TableBorder(horizontalInside: BorderSide(color: c.border)),
        children: [
          for (final (i, row) in lesson.comparison.indexed)
            TableRow(
              decoration: BoxDecoration(
                color: i == part + 1 ? c.accentWeak : null,
                border: i == part + 1
                    ? Border(left: BorderSide(width: 4, color: c.accent))
                    : null,
              ),
              children: [
                for (final (j, cell) in row.indexed)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Gap.sm,
                      vertical: Gap.md,
                    ),
                    child: Text(
                      cell,
                      style: (i == 0 || j == 0 ? t.labelLarge : t.bodyMedium)
                          ?.copyWith(
                            color: i == part + 1 ? c.accentStrong : c.text,
                          ),
                    ),
                  ),
              ],
            ),
        ],
      );
    }
    if (scene == 0 || scene == 4) {
      final path = scene == 4 && lesson.isAliasExample
          ? const ['example.com', 'A (Alias)', 'ALB의 IP']
          : lesson.path;
      final selected = scene == 0 || lesson.scenes[scene].notes.length == 3
          ? part
          : part + 1;
      final icons = switch (lesson.task) {
        'saa-t3-7' => [
          Icons.language,
          Icons.dns_outlined,
          Icons.account_tree_outlined,
        ],
        'clf-t1-1' => [
          Icons.trending_up,
          Icons.add_box_outlined,
          Icons.indeterminate_check_box_outlined,
        ],
        'dva-t1-1' => [
          Icons.shopping_cart_outlined,
          Icons.pending_actions,
          Icons.mark_email_read_outlined,
        ],
        _ => null,
      };
      return Row(
        children: [
          for (final (i, label) in path.indexed) ...[
            if (i != 0) Icon(Icons.arrow_forward, size: 18, color: c.textMuted),
            Expanded(
              flex:
                  i == 0 &&
                      lesson.isAliasExample &&
                      MediaQuery.sizeOf(context).width < 360
                  ? 3
                  : 2,
              child: Column(
                children: [
                  if (icons != null)
                    Icon(
                      icons[i],
                      color: i == selected ? c.accent : c.textMuted,
                      size: MediaQuery.sizeOf(context).width < 600 ? 36 : 56,
                    )
                  else
                    Text(
                      '0${i + 1}',
                      style: t.headlineSmall?.copyWith(
                        color: i == selected ? c.accentStrong : c.textMuted,
                      ),
                    ),
                  const SizedBox(height: Gap.md),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: t.labelLarge?.copyWith(
                      color: i == selected ? c.accentStrong : c.text,
                    ),
                  ),
                  const SizedBox(height: Gap.xs),
                  if (i == selected)
                    Container(width: 32, height: 2, color: c.accent),
                ],
              ),
            ),
          ],
        ],
      );
    }
    if (scene == 1) {
      return Column(
        children: [
          for (final (i, note) in lesson.concepts.indexed)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Gap.md),
              decoration: BoxDecoration(
                color: i == part ? c.accentWeak : c.surface2,
                border: i == part
                    ? Border(left: BorderSide(width: 4, color: c.accent))
                    : null,
              ),
              child: Text(note, style: t.bodyMedium?.copyWith(color: c.text)),
            ),
        ],
      );
    }
    final item = lesson.isAliasExample && part < 2
        ? (
            situation: 'example.com · 영역 루트',
            result: part == 0 ? 'NS + SOA 필수' : 'CNAME 추가 불가',
          )
        : (
            situation: lesson.cases[part].situation,
            result: lesson.cases[part].result,
          );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Gap.lg),
      color: c.surface2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.situation, style: t.titleMedium),
          const SizedBox(height: Gap.sm),
          Text(
            '→　${item.result}',
            style: t.titleLarge?.copyWith(color: c.accentStrong),
          ),
        ],
      ),
    );
  }
}

class SlideCheck extends StatelessWidget {
  const SlideCheck({
    super.key,
    required this.question,
    required this.selected,
    required this.checked,
    required this.onSelect,
  });
  final Question question;
  final int? selected;
  final bool checked;
  final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext context) {
    final q = question;
    final c = context.c;
    final t = Theme.of(context).textTheme;
    final correct = selected == q.correct;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (checked) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              correct ? '정답입니다.' : '다시 살펴봅니다.',
              style: t.titleLarge?.copyWith(
                color: correct ? c.correct : c.wrong,
              ),
            ),
          ),
          const SizedBox(height: Gap.sm),
          if (!correct && q.wrongExplanations[selected] != null)
            Text(q.wrongExplanations[selected]!, style: t.bodyLarge),
          Text(q.explanation, style: t.bodyLarge),
          const SizedBox(height: Gap.lg),
        ],
        Text(q.stem, style: t.bodyLarge),
        const SizedBox(height: Gap.md),
        for (final (i, choice) in q.options.indexed)
          Builder(
            builder: (context) {
              final mark = checked && i == q.correct;
              final miss = checked && !correct && i == selected;
              final color = mark
                  ? c.correct
                  : miss
                  ? c.wrong
                  : i == selected
                  ? c.accent
                  : c.border;
              return Padding(
                padding: const EdgeInsets.only(bottom: Gap.sm),
                child: Semantics(
                  selected: i == selected,
                  child: Material(
                    color: mark
                        ? c.correctWeak
                        : miss
                        ? c.wrongWeak
                        : i == selected
                        ? c.accentWeak
                        : c.surface,
                    borderRadius: BorderRadius.circular(Radii.md),
                    child: FocusTap(
                      key: ValueKey('answer-$i'),
                      onTap: checked ? null : () => onSelect(i),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: Touch.min),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(Radii.md),
                          border: Border.all(color: color),
                        ),
                        padding: const EdgeInsets.all(Gap.md),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${String.fromCharCode(65 + i)}. $choice',
                                style: t.bodyMedium?.copyWith(color: c.text),
                              ),
                            ),
                            if (mark || miss || i == selected)
                              Icon(
                                mark
                                    ? Icons.check_circle_outline
                                    : miss
                                    ? Icons.cancel_outlined
                                    : Icons.radio_button_checked,
                                color: color,
                                semanticLabel: mark
                                    ? '정답'
                                    : miss
                                    ? '오답'
                                    : '선택',
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        if (!checked)
          Text('검증 문항 1개 · 모의고사 기록에 저장하지 않습니다.', style: t.bodySmall),
      ],
    );
  }
}

class SlideChapters extends StatelessWidget {
  const SlideChapters({
    super.key,
    required this.lesson,
    required this.current,
    required this.hasQuiz,
    required this.onSelect,
  });
  final SlideLesson lesson;
  final int current;
  final bool hasQuiz;
  final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext context) {
    final names = [
      for (final s in lesson.scenes) s.label,
      hasQuiz ? '확인 문제' : '마무리',
    ];
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < Touch.min) return const SizedBox.shrink();
        final count = box.maxWidth < Touch.min * 2 + Gap.sm
            ? 1
            : box.maxWidth > 920
            ? 6
            : box.maxWidth < 340 ||
                  MediaQuery.textScalerOf(context).scale(14) > 18
            ? 2
            : 3;
        return Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final (i, name) in names.indexed)
              SizedBox(
                width: (box.maxWidth - Gap.sm * (count - 1)) / count,
                child: SlideAction(
                  '${i + 1} $name',
                  key: ValueKey('scene-$i'),
                  selected: i == current,
                  onTap: () => onSelect(lesson.start(i)),
                ),
              ),
          ],
        );
      },
    );
  }
}
