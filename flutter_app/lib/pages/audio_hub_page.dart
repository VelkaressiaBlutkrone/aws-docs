import 'package:flutter/material.dart' hide Text;
import 'package:go_router/go_router.dart';

import '../data/cert_lookup.dart';
import '../data/content_index.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/focus_ring.dart';
import '../widgets/text.dart';

/// 오디오 허브 — 승인 오디오 강의를 가진 자격증 목록. 각 항목 → /cert/:code/audio.
class AudioHubPage extends StatelessWidget {
  const AudioHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final codes = certsWithApprovedAudio();
    return Scaffold(
      backgroundColor: c.bg,
      extendBodyBehindAppBar: true, // 글래스 헤더
      appBar: const AppHeader.document(title: '오디오 강의'),
      body: Builder(
        builder: (context) => Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Layout.exam),
            child: ListView(
        padding: EdgeInsets.all(Gap.lg).copyWith(
            top: headerScrollInset(context),
            bottom: scrollBottomInset(context, gap: Gap.lg)),
        children: [
          for (final code in codes)
            AudioCertCard(
              title: certByCode(code)?.title ?? code,
              code: code,
              count: approvedAudioEntries(code).length,
              onTap: () => context.push('/cert/$code/audio'),
            ),
        ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 오디오 허브 카드 — 자격증 표시명(title) + 코드·강의 개수. 페이지가 lookup해
/// 평문 문자열을 주입하므로 페이지 렌더 없이 단위 테스트할 수 있다.
class AudioCertCard extends StatelessWidget {
  const AudioCertCard({
    super.key,
    required this.title,
    required this.code,
    required this.count,
    required this.onTap,
  });

  final String title;
  final String code;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: FocusRing(
        borderRadius: BorderRadius.circular(Radii.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Radii.md),
          child: Container(
            padding: const EdgeInsets.all(Gap.lg),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(Radii.md),
              border: Border.all(color: c.border),
            ),
            child: Row(
              children: [
                Icon(Icons.headphones_outlined, size: 22, color: c.accent),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              fontVariations: Wght.w700,
                              color: c.text)),
                      const SizedBox(height: 2),
                      Text('$code · 강의 $count개',
                          style:
                              TextStyle(fontSize: 13, color: c.textMuted)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 20, color: c.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
