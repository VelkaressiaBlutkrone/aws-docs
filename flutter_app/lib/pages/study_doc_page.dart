import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/rendering.dart' show RenderAbstractViewport, RenderBox;
import 'package:flutter/services.dart' show rootBundle;
import 'package:go_router/go_router.dart';

import '../content/anchor_scroll.dart';
import '../content/markdown_parser.dart';
import '../content/study_markdown_view.dart';
import '../data/audio_chapters.dart';
import '../data/audio_controller.dart' show PlaybackState;
import '../data/audio_runtime.dart';
import '../data/content_index.dart';
import '../data/slide_lesson.dart';
import '../data/viewed_docs_store.dart';
import '../data/mock_exam.dart';
import '../models/study_content.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/badges.dart';
import '../widgets/focus_ring.dart';
import '../widgets/state_views.dart';
import '../widgets/study_audio_player.dart';
import '../widgets/touch_target.dart';
import '../widgets/text.dart';

class StudyDocPage extends StatefulWidget {
  const StudyDocPage({super.key, required this.entry, this.targetAnchor});
  final ContentEntry entry;
  final String? targetAnchor; // ?at= 쿼리. 해당 섹션으로 스크롤. null=최상단.

  @override
  State<StudyDocPage> createState() => _StudyDocPageState();
}

class _StudyDocPageState extends State<StudyDocPage> {
  Future<StudyContent>? _future; // 재할당은 에러 재시도에서만
  final _scroll = ScrollController();
  Map<String, GlobalKey> _anchorKeys = const {};
  StudyContent? _keyedDoc; // 키 빌드·스크롤 1회 트리거 기준
  String? _pendingAnchor;
  Map<String, double> _chapterFractions = const {};

  @override
  void initState() {
    super.initState();
    _loadChapters();
  }

  Future<void> _loadChapters() async {
    if (!audioLectureEnabled || !widget.entry.audioApproved) return;
    try {
      final raw = await rootBundle.loadString(widget.entry.lectureAudioMetaSrc);
      final meta = jsonDecode(raw) as Map<String, dynamic>;
      final map = <String, double>{};
      for (final ch in parseChapters(meta)) {
        map[ch.anchor] = ch.fraction;
      }
      if (mounted) setState(() => _chapterFractions = map);
    } catch (_) {
      // 없거나 실패 → 시크포인트 미표시(graceful)
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<StudyContent> _load() async {
    try {
      final raw = await rootBundle.loadString(widget.entry.mdAsset);
      return parseStudyDoc(raw);
    } catch (e, st) {
      // 진단: ErrorView가 표시돼도 실제 원인을 콘솔에서 추적할 수 있게 기록한다.
      // 동작은 불변(rethrow) — FutureBuilder가 그대로 에러 분기를 그린다.
      debugPrint('StudyDoc 로드/파싱 실패: ${widget.entry.mdAsset}\n$e\n$st');
      rethrow;
    }
  }

  // doc 첫 도착 시 앵커 키를 1회 만들고, 레이아웃 후 타깃으로 스크롤.
  void _onDocReady(StudyContent doc) {
    if (identical(_keyedDoc, doc)) return;
    _keyedDoc = doc;
    // 실패한 요청은 열람으로 세지 않는다. 문서당 한 번만 기록한다.
    ViewedDocsStore().markViewed(widget.entry.certCode, widget.entry.taskId);
    _anchorKeys = buildAnchorKeys(doc.blocks);
    // 잠금화면 제목은 bindNowPlaying이 실제 트랙에 맞춘다.
    if (audioLectureEnabled && widget.entry.audioApproved) {
      lecturePlaylist?.openDoc(widget.entry.certCode, widget.entry.taskId);
    }
    _pendingAnchor = widget.targetAnchor;
  }

  // 슬라이드 주소로 직접 열면 문서는 뒤에서 먼저 로드된다.
  // 문서가 보이는 첫 프레임에서만 이동하고, 이후에는 읽던 위치를 유지한다.
  void _revealPendingAnchor(BuildContext context) {
    final anchor = _pendingAnchor;
    if (anchor == null || anchor.isEmpty || ModalRoute.isCurrentOf(context) == false) {
      return;
    }
    _pendingAnchor = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollToAnchor(anchor);
    });
  }

  void _scrollToAnchor(String anchor) {
    final ctx = _anchorKeys[anchor]?.currentContext;
    if (ctx == null || !_scroll.hasClients) return;
    final box = ctx.findRenderObject();
    if (box is! RenderBox || !box.attached) return;
    final reveal = RenderAbstractViewport.of(box).getOffsetToReveal(box, 0.0);
    final target = anchorScrollOffset(
      revealOffset: reveal.offset,
      headerInset: headerScrollInset(ctx),
      maxScrollExtent: _scroll.position.maxScrollExtent,
    );
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(target,
          duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
    }
  }

  /// 하단 고정 미니 플레이어(오디오 강의). 노출 정책상 dart-define
  /// `audio_lecture` on + 런타임 존재 + 문서 로드 완료 + 검수 승인
  /// (entry.audioApproved)일 때만 보인다 — 검수 전 생성 강의를 일반
  /// 사용자에게 노출하지 않는다(이슈 5-9).
  Widget? _miniPlayer(StudyContent? doc) {
    final runtime = audioRuntime;
    if (!shouldShowLecturePlayer(
      enabled: audioLectureEnabled,
      approved: widget.entry.audioApproved,
      hasDoc: doc != null,
      hasRuntime: runtime != null,
    )) {
      return null;
    }
    final pl = lecturePlaylist;
    if (pl == null) return null;
    return StudyAudioPlayer(playlist: pl);
  }

  Widget? _headingTools(String anchor) {
    final seek = _headingSeek(anchor);
    final lesson = _lesson;
    if (lesson == null || lesson.anchor != anchor) return seek;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      HeaderIconButton(
        tooltip: '이 절의 슬라이드 강의',
        icon: Icons.slideshow_outlined,
        onTap: () => context.go(lesson.location),
      ),
      ?seek,
    ]);
  }

  SlideLesson? get _lesson {
    if (!slideLectureEnabled) return null;
    final lesson = slideFor(widget.entry.certCode, widget.entry.taskId);
    return lesson != null && _anchorKeys.containsKey(lesson.anchor)
        ? lesson
        : null;
  }

  Widget? _headingSeek(String anchor) {
    final pl = lecturePlaylist;
    final fraction = _chapterFractions[anchor];
    final dur = pl?.duration.value;
    final isCurrent = pl?.current?.taskId == widget.entry.taskId;
    if (pl == null ||
        !shouldShowHeadingSeek(
          enabled: audioLectureEnabled,
          approved: widget.entry.audioApproved,
          isCurrentTrack: isCurrent,
          hasDuration: dur != null && dur.inMilliseconds > 0,
          hasFraction: fraction != null,
        )) {
      return null;
    }
    return _HeadingSeekButton(onTap: () {
      pl.seek(Duration(milliseconds: chapterSeekMs(fraction!, dur!)));
      if (pl.state != PlaybackState.playing) pl.playPause();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // FutureBuilder가 Scaffold를 감싼다(PR4) — 헤더의 검수 메타(✓ 검증됨·
    // 검수일)가 본문 로드 결과를 받아야 해서다. 로딩/에러 분기 표시는 기존과
    // 동일하게 body 안에서 일어난다.
    return FutureBuilder<StudyContent>(
      future: _future ??= _load(),
      builder: (context, snap) {
        final done = snap.connectionState == ConnectionState.done;
        final doc = done && !snap.hasError ? snap.data : null;
        if (doc != null) _onDocReady(doc);
        return Scaffold(
          backgroundColor: c.bg,
          extendBodyBehindAppBar: true, // 글래스 헤더 — 인벤토리 §5
          appBar: AppHeader.document(
            backLabel: widget.entry.certCode,
            sectionLabel: '학습 문서',
            title: widget.entry.title,
            metaBadge: doc != null ? '✓ 검증됨' : null,
            metaDate: doc?.lastVerified,
          ),
          bottomNavigationBar: _miniPlayer(doc),
          body: SelectionArea(
            child: Builder(
              builder: (context) {
                if (!done) {
                  return const Center(
                      child: LoadingView(label: '학습문서를 불러오고 있습니다…'));
                }
                if (doc == null) {
                  return Center(
                    child: ErrorView(
                      message: '콘텐츠를 불러오지 못했습니다.',
                      onRetry: () => setState(() {
                        _future = null;
                      }),
                      onHome: () => context.go('/'),
                    ),
                  );
                }
                _revealPendingAnchor(context);
                // 헤더와 같은 제목이 원문 첫 줄에 있으면 한 번만 읽어 준다.
                final blocks = switch (doc.blocks) {
                  [MdHeading(level: 1, :final text, anchor: null), ...]
                      when text == doc.title => doc.blocks.sublist(1),
                  _ => doc.blocks,
                };
                return Scrollbar(
                  controller: _scroll,
                  child: SingleChildScrollView(
                    controller: _scroll,
                    child: Center(
                      child: ConstrainedBox(
                        constraints:
                            const BoxConstraints(maxWidth: Layout.measure),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                              Gap.xl,
                              headerScrollInset(context),
                              Gap.xl,
                              scrollBottomInset(context, gap: Gap.xl4)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _DocHeader(doc: doc),
                              if (_lesson case final lesson?)
                                FocusTap(
                                  key: const Key('open-slides'),
                                  onTap: () => context.go(lesson.location),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(minHeight: Touch.min),
                                    child: Row(children: [
                                      Icon(Icons.slideshow_outlined, color: c.accent),
                                      const SizedBox(width: Gap.sm),
                                      Expanded(child: Text('슬라이드 강의 · ${lesson.title}',
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: c.accentStrong))),
                                      Icon(Icons.chevron_right, color: c.textMuted),
                                    ]),
                                  ),
                                ),
                              if (_anchorKeys.isNotEmpty)
                                PopupMenuButton<String>(
                                  tooltip: '목차 열기',
                                  onSelected: _scrollToAnchor,
                                  itemBuilder: (_) => [
                                    for (final h in blocks.whereType<MdHeading>())
                                      if (h.anchor != null)
                                        PopupMenuItem(
                                          value: h.anchor,
                                          child: Text(h.text),
                                        ),
                                  ],
                                  child: SizedBox(
                                    height: 48,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.list, color: c.accent, size: 20),
                                        const SizedBox(width: Gap.sm),
                                        Text('목차', style: TextStyle(color: c.accent)),
                                      ],
                                    ),
                                  ),
                                ),
                              if (lecturePlaylist case final pl?)
                                ListenableBuilder(
                                  listenable: pl,
                                  builder: (context, _) =>
                                      ValueListenableBuilder(
                                    valueListenable: pl.duration,
                                    builder: (context, _, child) =>
                                        StudyMarkdownView(
                                      blocks: blocks,
                                      anchorKeys: _anchorKeys,
                                      headingTrailing: _headingTools,
                                    ),
                                  ),
                                )
                              else
                                StudyMarkdownView(
                                    blocks: blocks,
                                    headingTrailing: _headingTools,
                                    anchorKeys: _anchorKeys),
                              const SizedBox(height: Gap.xl2),
                              _StartQuizButton(entry: widget.entry),
                              _DocumentNavigation(entry: widget.entry),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// 검수 메타 헤더(DESIGN.md 브랜드 규칙: ✓ 검증됨 + 검수일 + 출처).
class _DocHeader extends StatelessWidget {
  const _DocHeader({required this.doc});
  final StudyContent doc;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppBadge(label: '✓ 검증됨', bg: c.correctWeak, fg: c.correct),
            _chip(
                context,
                doc.domainName != null
                    ? '도메인 ${doc.domain} · ${doc.domainName}'
                    : '도메인 ${doc.domain}'),
            if (doc.domainWeightPct != null)
              _chip(context, '${doc.domainWeightPct}%'),
            for (final tk in doc.coversTasks) _chip(context, 'Task $tk'),
            if (doc.lastVerified != null)
              _chip(context, '검수 ${doc.lastVerified}'),
            _chip(context, '출처 ${doc.sources.length}'),
          ],
        ),
        const SizedBox(height: Gap.md),
        Text(doc.title, style: t.headlineMedium),
        const SizedBox(height: Gap.sm),
        Text(
          '공식 AWS 출처로 대조한 검증 학습문서 · 출처는 문서 하단(📌) 참조.',
          style: t.bodyMedium,
        ),
        const SizedBox(height: Gap.lg),
        Divider(color: c.border, height: 1),
      ],
    );
  }

  Widget _chip(BuildContext context, String text) {
    final c = context.c;
    return AppBadge(
        label: text, bg: c.surface2, fg: c.textMuted, strong: false);
  }
}

class _HeadingSeekButton extends StatelessWidget {
  const _HeadingSeekButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return TouchTarget(
        child: FocusRing(
      borderRadius: BorderRadius.circular(Radii.full),
      child: Tooltip(
        message: '이 위치부터 듣기',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Radii.full),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(Icons.play_circle_outline,
                size: 20, color: c.accent, semanticLabel: '이 위치부터 듣기'),
          ),
        ),
      ),
    ));
  }
}

class _DocumentNavigation extends StatelessWidget {
  const _DocumentNavigation({required this.entry});
  final ContentEntry entry;

  @override
  Widget build(BuildContext context) {
    final entries = contentFor(entry.certCode);
    final i = entries.indexWhere((e) => e.taskId == entry.taskId);
    if (i < 0 || entries.length < 2) return const SizedBox.shrink();
    Widget link(String label, ContentEntry target) => TextButton(
      style: TextButton.styleFrom(
        foregroundColor: context.c.accent,
        minimumSize: const Size(48, 48),
      ),
      onPressed: () => context.pushReplacement(
        '/cert/${target.certCode}/study/${target.taskId}',
      ),
      child: Text('$label · ${target.title}'),
    );
    return Padding(
      padding: const EdgeInsets.only(top: Gap.lg),
      child: Wrap(
        spacing: Gap.md,
        children: [
          if (i > 0) link('← 이전 문서', entries[i - 1]),
          if (i + 1 < entries.length) link('다음 문서 →', entries[i + 1]),
        ],
      ),
    );
  }
}

class _StartQuizButton extends StatelessWidget {
  const _StartQuizButton({required this.entry});
  final ContentEntry entry;

  @override
  Widget build(BuildContext context) {
    if (entry.questionCount <= 0) return const SizedBox.shrink();
    // 분은 적지 않는다 — 시간은 자격증마다 다르고 ExamPage가 가이드 메타로 계산한다.
    final count = taskSampleLabel(entry.questionCount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _cta(
          context,
          label: '연습 문제 풀기 ($count)',
          filled: true,
          onTap: () => context.push(
              '/cert/${entry.certCode}/study/${entry.taskId}/quiz'),
        ),
        const SizedBox(height: Gap.sm),
        _cta(
          context,
          label: '시험처럼 풀기 ($count · 시간 제한)',
          filled: false,
          onTap: () => context.push(
              '/cert/${entry.certCode}/study/${entry.taskId}/exam'),
        ),
      ],
    );
  }

  Widget _cta(BuildContext context,
      {required String label,
      required bool filled,
      required VoidCallback onTap}) {
    final c = context.c;
    return InsetFocusRing(
      borderRadius: BorderRadius.circular(Radii.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.sm),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: filled ? c.accent : c.surface,
            borderRadius: BorderRadius.circular(Radii.sm),
            border: filled ? null : Border.all(color: c.accent, width: 1.5),
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700, fontVariations: Wght.w700,
                  color: filled ? c.onAccent : c.accent)),
        ),
      ),
    );
  }
}
