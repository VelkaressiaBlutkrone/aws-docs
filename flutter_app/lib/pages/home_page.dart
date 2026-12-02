import 'package:flutter/material.dart' hide Text;
import 'package:go_router/go_router.dart';

import '../content/reset_dialog.dart';
import '../data/audio_nav.dart';
import '../data/audio_runtime.dart' show audioLectureEnabled;
import '../data/content_index.dart' show certsWithApprovedAudio, certHasContent;
import '../data/history_store.dart';
import '../data/notices.dart';
import '../data/plan_progress.dart';
import '../data/plan_progress_store.dart';
import '../data/plan_progress_view.dart';
import '../data/question_banks.dart' show AssetStringLoader;
import '../data/resume_exam.dart';
import '../data/site_data.dart';
import '../data/study_plan_store.dart';
import '../data/study_reset.dart';
import '../models/notice.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/focus_ring.dart';
import '../widgets/resume_exam_card.dart';
import 'home/exams_section.dart';
import 'home/footer_section.dart';
import 'home/hero_section.dart';
import 'home/home_header.dart';
import 'home/levels_section.dart';
import 'home/paths_section.dart';
import 'home/roadmap_section.dart';
import 'home/schedule_section.dart';
import 'home/learning_section.dart';
import '../data/learning_certs.dart';
import 'home/study_docs_section.dart';
import '../widgets/text.dart';

/// due 배너 아이콘 — 지난 일정(overdue)이 있으면 주의(busy), 없으면 예정(upcoming).
IconData dueIcon(int overdue) =>
    overdue > 0 ? Icons.event_busy_outlined : Icons.event_outlined;

/// 홈 — 섹션 위젯들은 `pages/home/`(PR4 분해), 이 파일은 골격(스크롤·앵커·
/// 헤더 배선·오늘-할-일 배너·이어서 풀기 카드)만 가진다.
class HomePage extends StatefulWidget {
  const HomePage({super.key, this.backend, this.noticesLoader});

  /// 로컬 저장소 주입구. 앱에서는 null이라 `defaultBackend()`(웹=localStorage)를 쓰고,
  /// 테스트가 상태를 심어 화면을 검증할 때만 주입한다 — VM의 `defaultBackend()`는
  /// 호출마다 별도 MemoryBackend라 주입구 없이는 심은 것을 페이지가 볼 수 없다
  /// (`CertExamPage.backend`와 같은 사정).
  ///
  /// 이 페이지의 **두 패널이 함께** 쓴다: 진행 중 시험 세션 조회(UX-4의 "이어서 풀기"
  /// 카드)와 오늘-할-일 배너의 일정·진행·응시 스토어. ⚠️ 배너 쪽을 빠뜨리면 배너가
  /// 테스트에서 영원히 안 그려져, "배너가 그려졌는가"를 전제로 쓰는 검사가 **거짓
  /// 통과**한다(2026-10-30 `accent_on_surface2_test`에서 실측).
  final KvBackend? backend;

  /// 공지 자산 로더 주입구 — 안 읽은 공지 배너를 테스트가 심을 수 있게 한다.
  /// `backend` 주석과 같은 사정이고, 주입구가 없으면 「배너가 그려졌는가」를
  /// 전제로 쓰는 검사가 거짓 통과한다.
  final AssetStringLoader? noticesLoader;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scroll = ScrollController();
  final _levels = GlobalKey();
  final _paths = GlobalKey();
  final _roadmaps = GlobalKey();
  final _docs = GlobalKey();
  final _exams = GlobalKey();
  final _schedule = GlobalKey();

  /// 안 읽은 공지 배너용. 번들 자산이라 **한 번만** 읽는다(build 마다 읽지 않는다).
  List<Notice> _notices = const [];
  late final KvBackend _kv = widget.backend ?? defaultBackend();

  @override
  void initState() {
    super.initState();
    loadNotices(loadString: widget.noticesLoader).then((list) {
      if (mounted) setState(() => _notices = list);
    });
  }

  /// 다른 화면에 다녀오면 다시 그린다 — 홈은 라우터가 다시 만들지 않아, 문서를 읽고
  /// 돌아와도 진행·일정·이어서 풀기가 떠날 때 그대로였다.
  GoRouterDelegate? _delegate;

  void _onRoute() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = GoRouter.maybeOf(context)?.routerDelegate;
    if (identical(next, _delegate)) return;
    _delegate?.removeListener(_onRoute);
    _delegate = next?..addListener(_onRoute);
  }

  @override
  void dispose() {
    _delegate?.removeListener(_onRoute);
    _scroll.dispose();
    super.dispose();
  }

  void _goto(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    // 콘텐츠가 글래스 헤더(56px) 밑으로 흐르므로(extendBodyBehindAppBar),
    // 앵커 섹션이 헤더 아래에 보이도록 헤더 높이만큼 내려 정렬한다 —
    // 이전 alignment 0.02(불투명 헤더 바로 아래)와 같은 체감.
    final viewport = _scroll.position.viewportDimension;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      alignment:
          viewport <= 0 ? 0.02 : (AppHeaderShell.height + Gap.sm) / viewport,
    );
  }

  Future<void> _resetAll() async {
    final ok = await confirmReset(
      context,
      title: '모든 학습 기록 초기화',
      message: '모든 자격증의 응시 이력·오답노트·약점 리포트·학습 일정·열람 기록이 '
          '전부 삭제됩니다. 진행 중인 시험 세션도 사라집니다.',
      confirmLabel: '모두 초기화',
    );
    if (!ok || !mounted) return;
    resetAll();
    if (mounted) {
      setState(() {}); // 진행률 배지 등 갱신
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('모든 학습 기록을 초기화했습니다.')),
      );
    }
  }

  Widget? _dueBanner(BuildContext context) {
    final c = context.c;
    final todayIso = DateTime.now().toIso8601String().substring(0, 10);
    // TODO: ScheduleSection과 동일하게 스토어·computePlanDone를 build마다 로드한다.
    // cert 수가 늘면 둘의 공유 계산을 고려.
    // 주입구를 여기까지 넘긴다 — 안 넘기면 테스트가 심은 일정을 배너가 볼 수 없어
    // "배너가 그려졌는가"를 전제로 쓰는 스캔이 거짓 통과한다(2026-10-30 실측).
    // null이면 `defaultBackend()`라 앱 동작은 그대로다.
    final planStore = StudyPlanStore(backend: widget.backend);
    final progress = PlanProgressStore(backend: widget.backend);
    final history = HistoryStore(backend: widget.backend).all();
    var today = 0, overdue = 0, active = 0;
    String? oneCert;
    for (final cert in certifications.where((cc) => certHasContent(cc.code))) {
      final plans = planStore.plansFor(cert.code);
      if (plans.isEmpty) continue;
      active++;
      oneCert = cert.code;
      for (final plan in plans) {
        final done = planDone(plan, progress, history);
        final d = planDueCounts(plan, done, todayIso);
        today += d.today;
        overdue += d.overdue;
      }
    }
    if (today == 0 && overdue == 0) return null;
    final hasToday = today > 0;
    final hasOverdue = overdue > 0;
    return Padding(
      padding: const EdgeInsets.only(top: Gap.lg, bottom: Gap.xl),
      child: FocusTap(
        onTap: active == 1
            ? () => context.push('/cert/$oneCert/plan')
            : () => _goto(_schedule),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Gap.lg),
          decoration: BoxDecoration(
            color: c.surface2,
            borderRadius: BorderRadius.circular(Radii.md),
            border: Border.all(color: c.border),
          ),
          child: Row(
            children: [
              Icon(dueIcon(overdue),
                  size: 18, color: overdue > 0 ? c.warning : c.accent),
              const SizedBox(width: Gap.sm),
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    if (hasToday)
                      TextSpan(
                          text: dueBannerToday(today),
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontVariations: Wght.w700,
                              color: c.accentStrong)),
                    if (hasToday && hasOverdue)
                      TextSpan(
                          text: ' · ',
                          style: TextStyle(color: c.textMuted)),
                    if (hasOverdue)
                      TextSpan(
                          text: dueBannerOverdue(overdue),
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontVariations: Wght.w700,
                              color: c.warningText)),
                  ]),
                ),
              ),
              Text('일정 보기 →',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700, fontVariations: Wght.w700,
                      color: c.accentStrong)),
            ],
          ),
        ),
      ),
    );
  }

  /// 안 읽은 공지 배너. 로드 전이거나 안 읽은 것이 없으면 null.
  ///
  /// ⚠️ 호출부가 **진행 중인 시험도 오늘 할 일 배너도 없을 때만** 부른다 — 이
  /// 자리는 「지금 할 일」을 알리는 곳이고 공지가 가장 덜 급하다(시계가 도는
  /// 시험이 가장 급하다). 공지는 메뉴에서 언제든 읽을 수 있다.
  Widget? _noticeBanner(BuildContext context) {
    final c = context.c;
    final unread = unreadCount(_notices, _kv);
    if (unread == 0) return null;
    return Padding(
      padding: const EdgeInsets.only(top: Gap.lg, bottom: Gap.xl),
      child: FocusTap(
        onTap: () => context.push('/notices'),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Gap.lg),
          decoration: BoxDecoration(
            color: c.surface2,
            borderRadius: BorderRadius.circular(Radii.md),
            border: Border.all(color: c.border),
          ),
          child: Row(
            children: [
              Icon(Icons.campaign_outlined, size: 18, color: c.accent),
              const SizedBox(width: Gap.sm),
              Expanded(
                child: Text('새 공지 $unread개',
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontVariations: Wght.w700,
                        color: c.accentStrong)),
              ),
              Text('공지 보기 →',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      fontVariations: Wght.w700,
                      color: c.accentStrong)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      backgroundColor: c.bg,
      // 글래스 헤더: 콘텐츠가 헤더 밑으로 스크롤되어 blur·반투명이 실재한다.
      // 스크롤 상단 인셋은 body MediaQuery padding(=헤더 높이)으로 보전.
      extendBodyBehindAppBar: true,
      appBar: HomeHeader(
        onResetAll: _resetAll,
        // D2 — 메뉴 항목 둘. 라우팅 결정은 헤더가 아니라 이 페이지가 갖는다.
        // `push` 라 뒤로가기로 홈에 돌아온다.
        onOpenNotices: () => context.push('/notices'),
        onOpenFeedback: () => context.push('/feedback'),
        noticeUnread: unreadCount(_notices, _kv),
        onNav: {
          '단계': () => _goto(_levels),
          '추천 순서': () => _goto(_paths),
          '로드맵': () => _goto(_roadmaps),
          '학습 문서': () => _goto(_docs),
          '모의고사': () => _goto(_exams),
          '일정': () => _goto(_schedule),
          if (shouldShowAudioMenu(
              enabled: audioLectureEnabled,
              hasAudio: certsWithApprovedAudio().isNotEmpty))
            '오디오': () => context.push('/audio'),
        },
      ),
      // Builder: body MediaQuery(padding.top = 헤더 높이)를 읽으려면
      // Scaffold 아래 컨텍스트가 필요하다(페이지 컨텍스트에선 0).
      body: Builder(
        builder: (context) => SelectionArea(
          child: Scrollbar(
            controller: _scroll,
            child: SingleChildScrollView(
              controller: _scroll,
              child: Center(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: Layout.content),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                        Gap.xl,
                        MediaQuery.paddingOf(context).top,
                        Gap.xl,
                        scrollBottomInset(context, gap: Gap.xl4)),
                    child: Builder(
                      builder: (context) {
                        final dueBanner = _dueBanner(context);
                        final learning = learningCerts(
                          backend: widget.backend,
                          todayIso: DateTime.now()
                              .toIso8601String()
                              .substring(0, 10),
                        );
                        final resumable =
                            resumableExamsAll(backend: widget.backend);
                        // 배너는 하나만 — 진행 중 시험 > 오늘 할 일 > 공지.
                        final noticeBanner =
                            resumable.isEmpty && dueBanner == null
                                ? _noticeBanner(context)
                                : null;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            HeroSection(
                              compact: learning.isNotEmpty,
                              onGotoPaths: () => _goto(_paths),
                              onGotoExams: () => _goto(_exams),
                            ),
                            // 진행 중인 시험이 due 배너보다 급하다 — 시계가 돌고 있다.
                            ResumeExamSection(
                              exams: resumable,
                              showCertCode: true,
                              onOpen: (route) => context.push(route),
                            ),
                            ?dueBanner,
                            ?noticeBanner,
                            LearningSection(
                              items: learning,
                              onOpen: (route) => context.push(route),
                            ),
                            LevelsSection(key: _levels),
                            PathsSection(key: _paths),
                            RoadmapSection(key: _roadmaps),
                            StudyDocsSection(key: _docs),
                            ExamsSection(key: _exams),
                            ScheduleSection(key: _schedule),
                            const SourcesRow(),
                            const HomeFooter(),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 할 일 배너 문구 — 모바일에서 한 줄에 들어가게 짧게 쓴다.
String dueBannerToday(int n) => '오늘 $n개';
String dueBannerOverdue(int n) => '밀림 $n개';
