import 'package:flutter/material.dart' hide Text;

import '../../data/site_data.dart';
import '../../theme/app_theme.dart';
import '../../util/open_link.dart';
import '../../widgets/focus_ring.dart';
import '../../widgets/touch_target.dart';
import 'home_bits.dart';
import '../../widgets/text.dart';

/// 히어로 + 공식 출처 스트립(PR4 분해 — home_page.dart에서 이동).

class HeroSection extends StatelessWidget {
  const HeroSection(
      {super.key, this.onGotoPaths, this.onGotoExams, this.compact = false});

  /// 히어로 CTA 배선 — home_page의 섹션 앵커로 스크롤(_goto). null이면 무동작.
  final VoidCallback? onGotoPaths;
  final VoidCallback? onGotoExams;

  /// 돌아온 학습자에게는 여백을 줄여 하던 공부가 첫 화면에 들어오게 한다.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: compact
          ? const EdgeInsets.only(top: Gap.xl, bottom: Gap.xl)
          : const EdgeInsets.only(top: Gap.xl4, bottom: Gap.xl3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeEyebrow('AWS 공식 시험 가이드 기준'),
          const SizedBox(height: Gap.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Text.rich(
              TextSpan(children: [
                const TextSpan(text: '클라우드 자격증,\n'),
                TextSpan(text: '이해', style: TextStyle(color: c.accent)),
                const TextSpan(text: '하고 통과하기'),
              ]),
              style: t.displayLarge,
            ),
          ),
          const SizedBox(height: Gap.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Text(
              '입문부터 전문 분야까지 자격증 단계, 추천 순서, 상세 학습 문서, 모의고사를 한국어로 한 곳에서. '
              '덤프 암기가 아니라 "왜"를 가르치는 이해 중심 학습 사이트입니다.',
              style: t.bodyLarge?.copyWith(color: c.textMuted, fontSize: 19),
            ),
          ),
          const SizedBox(height: Gap.xl),
          Wrap(
            spacing: Gap.md,
            runSpacing: Gap.md,
            children: [
              HomeButton(
                  label: '추천 순서 보기', primary: true, onTap: onGotoPaths),
              HomeButton(
                  label: '모의고사 구성', primary: false, onTap: onGotoExams),
            ],
          ),
        ],
      ),
    );
  }
}

class SourcesRow extends StatelessWidget {
  const SourcesRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Gap.xl3),
      child: Wrap(
        spacing: Gap.sm,
        runSpacing: Gap.sm,
        children: [
          for (final s in officialSources)
            _SourcePill(label: s.title, href: s.href),
        ],
      ),
    );
  }
}

class _SourcePill extends StatefulWidget {
  const _SourcePill({required this.label, required this.href});
  final String label;
  final String href;

  @override
  State<_SourcePill> createState() => _SourcePillState();
}

class _SourcePillState extends State<_SourcePill> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final active = _hover;
    // GestureDetector → InkWell(DT4): 이전엔 키보드로 닿을 수도, Enter로 열
    // 수도 없었다. 호버 강조는 보존, 포커스는 인셋 링.
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Semantics(
        link: true,
        label: '${widget.label} (공식 자료, 새 탭으로 열기)',
        // 도색 43 그대로, 탭 영역만 48(A6-1). Wrap 안이라 칩이 차지하는
        // 높이는 48이 되지만 간격(Gap.sm)은 도색 기준으로 그대로 보인다.
        child: TouchTarget(
          child: InsetFocusRing(
          borderRadius: BorderRadius.circular(Radii.full),
          child: InkWell(
            onTap: () => openLink(widget.href),
            borderRadius: BorderRadius.circular(Radii.full),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(Radii.full),
                border: Border.all(color: active ? c.accent : c.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(widget.label,
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            fontVariations: Wght.w500,
                            color: active ? c.accent : c.textMuted)),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.north_east,
                      size: 14, color: active ? c.accent : c.textMuted),
                ],
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }
}
