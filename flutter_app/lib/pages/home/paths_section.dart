import 'package:flutter/material.dart' hide Text;
import 'package:go_router/go_router.dart';

import '../../data/site_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/focus_ring.dart';
import '../../widgets/touch_target.dart';
import 'home_bits.dart';
import '../../widgets/text.dart';

/// 목표별 추천 순서 카드(PR4 분해 — home_page.dart에서 이동).
class PathsSection extends StatelessWidget {
  const PathsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = Theme.of(context).textTheme;
    return HomeBand(
      title: '추천 순서',
      meta: '목표별 기본 경로',
      child: HomeGrid(
        children: [
          for (final p in recommendedPaths)
            Container(
              padding: const EdgeInsets.all(Gap.lg),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(Radii.md),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.title, style: t.titleMedium),
                  const SizedBox(height: Gap.sm),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final (i, step) in p.steps.indexed) ...[
                        if (i > 0)
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: Gap.sm),
                            child: Text('→',
                                style: TextStyle(color: c.textMuted)),
                          ),
                        _step(context, step),
                      ],
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// 단계 이름은 그 자격증으로 가는 링크다(AG-11b) — 예전에는 읽기만 하는 글이었다.
  Widget _step(BuildContext context, String step) {
    final c = context.c;
    final cert = certForPathStep(step);
    final text = Text(step,
        style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontVariations: Wght.w600,
            color: cert == null ? c.textMuted : c.accent));
    if (cert == null) return text;
    return TouchTarget(
      child: FocusTap(
        radius: Radii.sm,
        onTap: () => context.push('/cert/${cert.code}'),
        child: text,
      ),
    );
  }
}
