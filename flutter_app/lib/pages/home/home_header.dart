import 'package:flutter/material.dart' hide Text;

import '../../main.dart' show syncController;
import '../../theme/app_theme.dart';
import '../../util/legal_links.dart';
import '../../util/open_link.dart';
import '../../widgets/app_header.dart';
import '../../widgets/focus_ring.dart';
import '../../widgets/touch_target.dart';
import '../sync_entry.dart';
import '../../widgets/text.dart';

/// 홈형 AppHeader(와이어프레임 정답지 2번 섹션 위 변형) — 브랜드 + 내비
/// 앵커 + 토글·설정. 셸(56px·blur 14·88% 불투명·하단 border)은
/// [AppHeaderShell] 공유, 토글은 [ThemeToggleButton] 공유.
///
/// compact(<768px)에선 내비·설정을 햄버거 메뉴로 통합 — 기존 홈 동작의
/// 이식이다(문서형 헤더의 "햄버거 신설 금지"와는 별개). 내비 활성탭
/// 언더라인은 홈이 단일 스크롤 페이지라 활성 개념이 없어 미적용
/// (인벤토리 §3 — 허브형 라우팅 도입 시 적용).
class HomeHeader extends StatelessWidget implements PreferredSizeWidget {
  const HomeHeader({
    super.key,
    required this.onNav,
    required this.onResetAll,
    this.onOpenNotices,
    this.onOpenFeedback,
    this.noticeUnread = 0,
  });

  final Map<String, VoidCallback> onNav;
  final VoidCallback onResetAll;

  /// 공지 화면으로 보내는 콜백. **null 이면 항목을 그리지 않는다**(`onResetAll`
  /// 과 같은 규율) — 라우팅 결정은 헤더가 아니라 페이지가 갖는다.
  final VoidCallback? onOpenNotices;

  /// 의견 보내기 화면으로 보내는 콜백. **null 이면 항목을 그리지 않는다**(D2).
  final VoidCallback? onOpenFeedback;

  /// 안 읽은 공지 수. 0 보다 크면 메뉴 라벨에 함께 보인다. 헤더는 공지를 직접
  /// 읽지 않는다(표현 계층) — 페이지가 계산해 넘긴다.
  final int noticeUnread;

  static const _navBreakpoint = 768.0;

  @override
  Size get preferredSize => const Size.fromHeight(AppHeaderShell.height);

  @override
  Widget build(BuildContext context) {
    return AppHeaderShell(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < _navBreakpoint;
          // 브랜드는 loose Flexible — 우측 버튼군이 항상 우선 확보되고,
          // 아주 좁은 폭에선 브랜드 텍스트가 ellipsis로 양보한다(오버플로 금지).
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(child: _Brand()),
              if (compact)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 좁은 폭: 설정 액션을 햄버거 메뉴에 통합(버튼 과다 방지).
                    _NavMenuButton(
                        onNav: onNav,
                        onResetAll: onResetAll,
                        onOpenNotices: onOpenNotices,
                        onOpenFeedback: onOpenFeedback,
                        noticeUnread: noticeUnread),
                    // Gap.sm → Gap.xs: 양쪽 TouchTarget이 2px/side를 더하므로
                    // 도색 사이 16px이 보존된다(A6-1).
                    const SizedBox(width: Gap.xs),
                    const ThemeToggleButton(),
                  ],
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 간격은 모두 2px/side씩 줄였다 — TouchTarget이 더하는
                    // 만큼이라 도색 사이 간격이 그대로다(A6-1).
                    ...onNav.entries.map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(left: Gap.xs),
                        child: _NavLink(label: e.key, onTap: e.value),
                      ),
                    ),
                    const SizedBox(width: Gap.sm),
                    const ThemeToggleButton(),
                    const SizedBox(width: Gap.xs),
                    _SettingsButton(
                        onResetAll: onResetAll,
                        onOpenNotices: onOpenNotices,
                        onOpenFeedback: onOpenFeedback,
                        noticeUnread: noticeUnread),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: c.accent,
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.center,
          child: Text('A',
              style: TextStyle(
                  color: c.onAccent,
                  fontWeight: FontWeight.w800, fontVariations: Wght.w800,
                  fontSize: 14)),
        ),
        const SizedBox(width: Gap.sm),
        Flexible(
          // 워드마크: 「구름」 본문색 + 「사다리」 accent(DESIGN.md, 2026-11-20 사용자 확정).
          // 합친 글자가 kAppDisplayName 과 같아야 한다 — brand_name_test 가 본다.
          child: Text.rich(
              TextSpan(children: [
                TextSpan(text: '구름', style: TextStyle(color: c.text)),
                TextSpan(text: '사다리', style: TextStyle(color: c.accent)),
              ]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontWeight: FontWeight.w800, fontVariations: Wght.w800,
                  fontSize: 16,
                  letterSpacing: -0.4,
                  color: c.text)),
        ),
      ],
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // 내비 링크는 ≥768px에서만 보이지만 태블릿도 터치다 — 도색(텍스트+패딩)은
    // 그대로 두고 탭 영역만 48(A6-1). 라벨이 두 자 이상이면 폭은 이미 48을
    // 넘으므로 데스크톱 레이아웃이 그대로다.
    return TouchTarget(
      child: FocusRing(
        borderRadius: BorderRadius.circular(Radii.sm + 4),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Radii.sm),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Text(label,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600, fontVariations: Wght.w600,
                    color: c.textMuted)),
          ),
        ),
      ),
    );
  }
}

class _NavMenuButton extends StatelessWidget {
  const _NavMenuButton({
    required this.onNav,
    this.onResetAll,
    this.onOpenNotices,
    this.onOpenFeedback,
    this.noticeUnread = 0,
  });
  final Map<String, VoidCallback> onNav;
  final VoidCallback? onResetAll;
  final VoidCallback? onOpenNotices;
  final VoidCallback? onOpenFeedback;
  final int noticeUnread;

  static const _resetKey = '__reset_all__';
  static const _syncKey = '__sync__';
  static const _privacyKey = '__privacy__';
  static const _noticesKey = '__notices__';
  static const _feedbackKey = '__feedback__';

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // 도색 36 그대로, 탭 영역만 48(A6-1). 아래 본문은 들여쓰기를 바꾸지
    // 않았다 — 서식 churn이 리뷰 불가 diff를 만든다.
    return TouchTarget(
      child: FocusRing(
      borderRadius: BorderRadius.circular(Radii.full),
      child: PopupMenuButton<String>(
        tooltip: '메뉴',
        position: PopupMenuPosition.under,
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: c.border),
          borderRadius: BorderRadius.circular(Radii.md),
        ),
        onSelected: (key) {
          if (key == _syncKey) {
            _SettingsButton.openSyncSheet(context);
          } else if (key == _privacyKey) {
            openLink(kPrivacyPolicyUrl);
          } else if (key == _resetKey) {
            onResetAll?.call();
          } else if (key == _noticesKey) {
            onOpenNotices?.call();
          } else if (key == _feedbackKey) {
            onOpenFeedback?.call();
          } else {
            onNav[key]?.call();
          }
        },
        itemBuilder: (context) => [
          for (final key in onNav.keys)
            PopupMenuItem<String>(
              value: key,
              child: Text(key,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600, fontVariations: Wght.w600,
                      color: c.text)),
            ),
          const PopupMenuDivider(),
          // D2 — 공지. 콜백이 없으면 그리지 않는다(`onResetAll` 과 같은 규율).
          if (onOpenNotices != null)
            PopupMenuItem<String>(
              value: _noticesKey,
              child: Row(
                children: [
                  Icon(Icons.campaign_outlined,
                      size: 18,
                      color: noticeUnread > 0 ? c.accent : c.textMuted),
                  const SizedBox(width: Gap.sm),
                  Text(noticeUnread > 0 ? '공지 $noticeUnread개' : '공지',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600, fontVariations: Wght.w600,
                          color: c.text)),
                ],
              ),
            ),
          // D2 — 의견 보내기. 콜백이 없으면 그리지 않는다.
          if (onOpenFeedback != null)
            PopupMenuItem<String>(
              value: _feedbackKey,
              child: Row(
                children: [
                  Icon(Icons.feedback_outlined, size: 18, color: c.textMuted),
                  const SizedBox(width: Gap.sm),
                  Text('의견 보내기',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600, fontVariations: Wght.w600,
                          color: c.text)),
                ],
              ),
            ),
          PopupMenuItem<String>(
            value: _syncKey,
            child: Row(
              children: [
                Icon(Icons.sync_outlined, size: 18, color: c.accent),
                const SizedBox(width: Gap.sm),
                Text('기기 간 동기',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600, fontVariations: Wght.w600,
                        color: c.text)),
              ],
            ),
          ),
          // A8 — Play 는 처리방침 링크가 **앱 안에도** 있어야 한다고 요구한다
          // ("a privacy policy link or text within the app itself"). 폰 폭에서는
          // 헤더가 이 메뉴 하나로 접히므로(설정 기어 없음) 여기에도 둔다.
          PopupMenuItem<String>(
            value: _privacyKey,
            child: Row(
              children: [
                Icon(Icons.privacy_tip_outlined, size: 18, color: c.textMuted),
                const SizedBox(width: Gap.sm),
                Text('개인정보처리방침',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600, fontVariations: Wght.w600,
                        color: c.text)),
              ],
            ),
          ),
          if (onResetAll != null) ...[
            const PopupMenuDivider(),
            PopupMenuItem<String>(
              value: _resetKey,
              child: Row(
                children: [
                  Icon(Icons.delete_outline, size: 18, color: c.textMuted),
                  const SizedBox(width: Gap.sm),
                  Text('모든 학습 기록 초기화',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600, fontVariations: Wght.w600,
                          color: c.text)),
                ],
              ),
            ),
          ],
        ],
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: c.surface2,
            borderRadius: BorderRadius.circular(Radii.full),
            border: Border.all(color: c.border),
          ),
          child: Icon(Icons.menu, size: 18, color: c.textMuted),
        ),
      ),
      ),
    );
  }
}

/// 설정 버튼 — "기기 간 동기" + "모든 학습 기록 초기화".
class _SettingsButton extends StatelessWidget {
  const _SettingsButton({
    required this.onResetAll,
    this.onOpenNotices,
    this.onOpenFeedback,
    this.noticeUnread = 0,
  });
  final VoidCallback onResetAll;
  final VoidCallback? onOpenNotices;
  final VoidCallback? onOpenFeedback;
  final int noticeUnread;

  static void openSyncSheet(BuildContext context) {
    if (!context.mounted) return;
    final c = context.c;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(Radii.lg)),
      ),
      // 시트 바닥이 시스템 바에 깔리지 않게 인셋을 더한다(AG-23).
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(Gap.xl, Gap.xl, Gap.xl,
            scrollBottomInset(context, gap: Gap.xl2)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('기기 간 동기',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: c.text)),
            const SizedBox(height: Gap.lg),
            SyncEntry(controller: syncController),
            const SizedBox(height: Gap.md),
            Text(
              '동기를 켜면 여러 기기에서 같은 Google 계정으로 학습 기록을 공유합니다.',
              style: TextStyle(fontSize: 13, color: c.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // 도색 36 그대로, 탭 영역만 48(A6-1). 들여쓰기 유지 — 위와 같은 이유.
    return TouchTarget(
      child: FocusRing(
      borderRadius: BorderRadius.circular(Radii.full),
      child: PopupMenuButton<String>(
        tooltip: '설정',
        position: PopupMenuPosition.under,
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        onSelected: (v) {
          if (v == 'reset') onResetAll();
          if (v == 'sync') openSyncSheet(context);
          if (v == 'privacy') openLink(kPrivacyPolicyUrl);
          if (v == 'notices') onOpenNotices?.call();
          if (v == 'feedback') onOpenFeedback?.call();
        },
        itemBuilder: (ctx) => [
          // D2 — 공지. 좁은 폭 메뉴(`_NavMenuButton`)와 같은 항목이다.
          if (onOpenNotices != null)
            PopupMenuItem<String>(
              value: 'notices',
              child: Row(
                children: [
                  Icon(Icons.campaign_outlined,
                      size: 18,
                      color: noticeUnread > 0 ? c.accent : c.textMuted),
                  const SizedBox(width: Gap.sm),
                  Text(noticeUnread > 0 ? '공지 $noticeUnread개' : '공지'),
                ],
              ),
            ),
          if (onOpenFeedback != null)
            PopupMenuItem<String>(
              value: 'feedback',
              child: Row(
                children: [
                  Icon(Icons.feedback_outlined, size: 18, color: c.textMuted),
                  const SizedBox(width: Gap.sm),
                  const Text('의견 보내기'),
                ],
              ),
            ),
          PopupMenuItem<String>(
            value: 'sync',
            child: Row(
              children: [
                Icon(Icons.sync_outlined, size: 18, color: c.accent),
                const SizedBox(width: Gap.sm),
                const Text('기기 간 동기'),
              ],
            ),
          ),
          // A8 — 처리방침 앱 내 링크(Play User Data 정책). 위 _NavMenuButton 과 같은 항목.
          PopupMenuItem<String>(
            value: 'privacy',
            child: Row(
              children: [
                Icon(Icons.privacy_tip_outlined, size: 18, color: c.textMuted),
                const SizedBox(width: Gap.sm),
                const Text('개인정보처리방침'),
              ],
            ),
          ),
          const PopupMenuDivider(),
          PopupMenuItem<String>(
            value: 'reset',
            child: Row(
              children: [
                Icon(Icons.delete_outline, size: 18, color: c.textMuted),
                const SizedBox(width: Gap.sm),
                const Text('모든 학습 기록 초기화'),
              ],
            ),
          ),
        ],
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: c.surface2,
            borderRadius: BorderRadius.circular(Radii.full),
            border: Border.all(color: c.border),
          ),
          child: Icon(Icons.settings_outlined, size: 18, color: c.textMuted),
        ),
      ),
      ),
    );
  }
}
