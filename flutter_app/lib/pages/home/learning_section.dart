import 'package:flutter/material.dart' hide Text;

import '../../data/content_index.dart' show taskNumberLabel;
import '../../data/learning_certs.dart';
import '../../theme/app_theme.dart';
import '../../widgets/focus_ring.dart';
import '../../widgets/text.dart';
import '../../widgets/touch_target.dart';
import 'home_bits.dart';

/// 돌아온 학습자의 첫 화면(AG-11) — 하던 자격증을 바로 잇는다. 학습 기록이 없으면
/// 그리지 않으므로 첫 방문자의 화면은 그대로다.
class LearningSection extends StatelessWidget {
  const LearningSection({super.key, required this.items, required this.onOpen});

  /// 최근에 공부한 순서. 많으면 앞의 [maxRows]개만 보인다.
  final List<LearningCert> items;
  final ValueChanged<String> onOpen;

  static const maxRows = 3;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('학습 중인 자격증',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: Gap.md),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(Radii.md),
              border: Border.all(color: c.border),
            ),
            child: Column(
              children: [
                for (final (i, item) in items.take(maxRows).indexed) ...[
                  if (i > 0) Divider(height: 1, color: c.border),
                  _Row(item: item, onOpen: onOpen),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.item, required this.onOpen});
  final LearningCert item;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = Theme.of(context).textTheme;
    final code = item.cert.code;
    final next = item.next;
    final days = item.daysLeft;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.lg, Gap.lg, Gap.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              HomePill(label: code, tone: PillTone.code),
              Text(item.cert.title.replaceFirst('AWS Certified ', ''),
                  style: t.titleMedium),
            ],
          ),
          const SizedBox(height: Gap.xs),
          Text(
            [
              '문서 ${item.viewed}/${item.total}',
              if (days != null) days == 0 ? '일정 D-day' : '일정 D-$days',
              if (next != null)
                '다음 문서 ${taskNumberLabel(next.taskId)} ${next.title}'
              else
                '문서를 모두 열었습니다',
            ].join(' · '),
            style: t.bodyMedium?.copyWith(color: c.textMuted),
          ),
          Wrap(
            spacing: Gap.lg,
            children: [
              if (next != null)
                _link(c, '이어서 학습 →', '/cert/$code/study/${next.taskId}'),
              _link(c, '학습 도구 →', '/cert/$code'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _link(AppColors c, String label, String route) => TouchTarget(
        child: FocusTap(
          radius: Radii.sm,
          onTap: () => onOpen(route),
          child: Text(label,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  fontVariations: Wght.w700,
                  color: c.accent)),
        ),
      );
}
