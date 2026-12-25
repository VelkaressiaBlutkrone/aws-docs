import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart' show LogicalKeyboardKey;

import '../data/audio_runtime.dart';
import '../data/content_index.dart';
import '../data/lecture_playlist.dart';
import '../data/slide_lesson.dart';
import '../data/slide_narration.dart';
import '../data/slide_playback.dart';
import '../models/question.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/slide_audio.dart';
import '../widgets/slide_board.dart';
import '../widgets/slide_controls.dart';
import '../widgets/state_views.dart';
import '../widgets/text.dart';

enum _Tool {
  search('문장 탐색'),
  lab('조건 실험'),
  audio('문서 오디오');

  const _Tool(this.label);
  final String label;
}

class SlideLessonPage extends StatefulWidget {
  const SlideLessonPage({
    super.key,
    required this.entry,
    required this.lesson,
    this.playlist,
  });
  final ContentEntry entry;
  final SlideLesson lesson;
  final LecturePlaylist? playlist;
  @override
  State<SlideLessonPage> createState() => _SlideLessonPageState();
}

class _SlideLessonPageState extends State<SlideLessonPage>
    with WidgetsBindingObserver {
  SlideLesson get lesson => widget.lesson;
  final _saved = <int>{};
  final _scroll = ScrollController();
  final _lectureFocus = FocusNode();
  _Tool? _tool;
  Timer? _timer;
  SlidePlayback? _voice;
  int _step = 0;
  int _example = 0;
  bool _revealed = false;
  int? _answer;
  Question? _question;
  bool _loading = true;

  int get _scene => lesson.sceneAt(_step);
  int get _part => _step - lesson.start(_scene);
  int get _total => lesson.review + (_question == null ? 1 : 3);
  bool get _atEnd => _step >= lesson.review;
  bool get _locked =>
      _step == lesson.review && _question != null && _answer == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
    if (audioLectureEnabled) _prepareVoice();
  }

  Future<void> _prepareVoice() async {
    final track = await SlideNarration.load(lesson);
    if (!mounted || track == null) return;
    final backend = createSlideBackend();
    if (backend == null) return;
    _voice = SlidePlayback(track, backend, widget.playlist, (step) {
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent == true) {
        _go(step, automatic: true);
      } else {
        _voice?.pause();
      }
    });
    setState(() {});
  }

  Future<void> _load() async {
    final q = await lesson.question(widget.entry);
    if (!mounted) return;
    setState(() {
      _question = q;
      _loading = false;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) setState(_pause);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pause();
    _voice?.dispose();
    _scroll.dispose();
    _lectureFocus.dispose();
    super.dispose();
  }

  void _pause() {
    _voice?.pause();
    _timer?.cancel();
    _timer = null;
  }

  void _go(int n, {bool automatic = false, bool close = false}) {
    if (n < 0 || n >= _total || n > lesson.review && _answer == null) return;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() {
      if (!automatic || n >= lesson.review) _pause();
      if (close || n >= lesson.review) _dismissTool();
      if (n < lesson.review) _answer = null;
      _step = n;
    });
  }

  void _next() {
    if (!_locked) _go((_step + 1) % _total);
  }

  void _toggleAuto() {
    setState(() {
      if (_timer != null) {
        _pause();
        return;
      }
      _dismissTool();
      _timer = Timer.periodic(const Duration(seconds: 6), (_) {
        if (ModalRoute.of(context)?.isCurrent != true) {
          setState(_pause);
        } else {
          _go(_step + 1, automatic: true);
        }
      });
    });
  }

  void _toggle(_Tool tool) {
    if (_tool == tool) return _close();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _pause();
      _tool = tool;
    });
  }

  void _dismissTool() {
    if (_tool == null) return;
    _tool = null;
    _lectureFocus.requestFocus();
  }

  void _close() => setState(_dismissTool);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // Android에서 화면 크기보다 문항 없는 강의의 로드가 먼저 끝날 수 있다.
    if (size.isEmpty) return const SizedBox.shrink();
    final wide = size.width > 960 && size.height > 540;
    final cover = !wide && _tool != null;
    final c = context.c;
    final frame = Scaffold(
      backgroundColor: c.bg,
      extendBodyBehindAppBar: true,
      appBar: AppHeader.document(
        backLabel: '학습 문서',
        sectionLabel: lesson.code,
        title: lesson.title,
        actions: [
          if (!_loading) ...[
            HeaderIconButton(
              tooltip: '문장 탐색',
              icon: Icons.search,
              onTap: () => _toggle(_Tool.search),
            ),
            if (widget.entry.audioApproved && widget.playlist != null)
              HeaderIconButton(
                tooltip: '문서 오디오',
                icon: Icons.headphones,
                onTap: () => _toggle(_Tool.audio),
              ),
          ],
        ],
      ),
      body: Builder(
        builder: (context) {
          final top = headerScrollInset(context, gap: Gap.md);
          if (_loading) {
            return const Center(child: LoadingView(label: '슬라이드를 준비하고 있습니다…'));
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Layout.content),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            controller: _scroll,
                            padding: EdgeInsets.fromLTRB(
                              Gap.lg,
                              top,
                              Gap.lg,
                              Gap.lg,
                            ),
                            child: _body(context),
                          ),
                        ),
                        _controls(context),
                      ],
                    ),
                  ),
                  if (wide && _tool != null)
                    SizedBox(
                      width: size.width.clamp(960, Layout.content) * 0.35,
                      child: Padding(
                        padding: EdgeInsets.only(top: top, right: Gap.lg),
                        child: _panel(context, wide: true),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
    return PopScope(
      canPop: _tool == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _tool != null) _close();
      },
      child: CallbackShortcuts(
        bindings: {
          if (!_loading && _tool == null) ...{
            const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                _go(_step - 1),
            const SingleActivator(LogicalKeyboardKey.arrowRight): _next,
          },
          if (_tool != null)
            const SingleActivator(LogicalKeyboardKey.escape): _close,
        },
        child: Focus(
          autofocus: true,
          focusNode: _lectureFocus,
          child: Stack(
            children: [
              ExcludeFocus(
                excluding: cover,
                child: ExcludeSemantics(excluding: cover, child: frame),
              ),
              if (cover) ...[
                ModalBarrier(
                  color: c.text.withValues(alpha: 0.24),
                  onDismiss: _close,
                  semanticsLabel: '강의로 돌아가기',
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.viewInsetsOf(context).bottom,
                    ),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: size.height < 700 ? 1 : 0.9,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: Layout.form,
                          ),
                          child: FocusScope(
                            autofocus: true,
                            child: _panel(context, wide: false),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _panel(BuildContext context, {required bool wide}) {
    final tool = _tool!;
    return Material(
      color: context.c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(wide ? Radii.md : Radii.lg),
        ),
        side: BorderSide(color: context.c.border),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Gap.lg,
                vertical: Gap.xs,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      tool.label,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  HeaderIconButton(
                    tooltip: '강의로 돌아가기',
                    icon: Icons.close,
                    onTap: _close,
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: context.c.border),
            Expanded(
              child: switch (tool) {
                _Tool.search => SlideSearch(
                  lesson: lesson,
                  current: _step,
                  saved: _saved,
                  onSelect: (n) => _go(n, close: !wide),
                ),
                _Tool.lab => SlideExperiment(
                  lesson: lesson,
                  index: _example,
                  revealed: _revealed,
                  onChange: (i, shown) {
                    setState(() {
                      _example = i;
                      _revealed = shown;
                    });
                  },
                ),
                _Tool.audio => SlideAudio(
                  lesson: lesson,
                  entry: widget.entry,
                  playlist: widget.playlist!,
                ),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final c = context.c;
    final t = Theme.of(context).textTheme;
    final q = _question;
    final scene = _atEnd ? null : lesson.scenes[_scene];
    final label = scene?.label ?? (q == null || _part == 2 ? '마무리' : '확인 문제');
    final small = MediaQuery.sizeOf(context).width < 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(small ? Gap.md : Gap.xl),
          decoration: BoxDecoration(
            color: c.surface,
            border: Border.all(color: c.border),
            borderRadius: BorderRadius.circular(Radii.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '0${_scene + 1}　$label',
                      style: t.titleMedium?.copyWith(color: c.accentStrong),
                    ),
                  ),
                  if (!_atEnd)
                    SlideAction(
                      '조건 실험',
                      key: const Key('experiment'),
                      icon: Icons.science_outlined,
                      selected: _scene == 3,
                      onTap: () => _toggle(_Tool.lab),
                    ),
                ],
              ),
              const SizedBox(height: Gap.md),
              if (scene != null) ...[
                Text(
                  scene.title,
                  style: small ? t.titleLarge : t.headlineSmall,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: small ? Gap.xl : Gap.xl3,
                  ),
                  child: SlideBoard(lesson: lesson, scene: _scene, part: _part),
                ),
                Container(
                  padding: const EdgeInsets.only(
                    left: Gap.md,
                    top: Gap.sm,
                    bottom: Gap.sm,
                    right: Gap.sm,
                  ),
                  decoration: BoxDecoration(
                    color: c.accentWeak,
                    border: Border(left: BorderSide(color: c.accent, width: 4)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            lesson.note(_step),
                            style: small
                                ? t.bodyMedium?.copyWith(color: c.text)
                                : t.bodyLarge,
                          ),
                        ),
                      ),
                      const SizedBox(width: Gap.sm),
                      SlideAction(
                        _saved.contains(_step) ? '문장 표시 해제' : '현재 문장 표시',
                        key: const Key('mark-sentence'),
                        compact: true,
                        selected: _saved.contains(_step),
                        icon: _saved.contains(_step)
                            ? Icons.bookmark
                            : Icons.bookmark_outline,
                        onTap: () => setState(() {
                          if (!_saved.add(_step)) _saved.remove(_step);
                        }),
                      ),
                    ],
                  ),
                ),
              ] else if (q != null && _part < 2)
                SlideCheck(
                  question: q,
                  selected: _answer,
                  checked: _part == 1,
                  onSelect: (i) => setState(() => _answer = i),
                )
              else ...[
                Text(lesson.summary, style: t.bodyLarge),
                if (q == null) ...[
                  const SizedBox(height: Gap.lg),
                  Text(
                    lesson.questionId == null
                        ? '아직 검증 문항이 없어 문서 복습으로 마칩니다.'
                        : '확인 문제를 불러오지 못했습니다. 문서 복습으로 마칩니다.',
                  ),
                  if (lesson.questionId != null)
                    SlideAction(
                      '다시 시도',
                      onTap: () {
                        setState(() => _loading = true);
                        _load();
                      },
                    ),
                ],
                const SizedBox(height: Gap.lg),
                SlideAction(
                  '학습 문서로 돌아가기',
                  icon: Icons.article_outlined,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: Gap.lg),
        SlideChapters(
          lesson: lesson,
          current: _scene,
          hasQuiz: q != null,
          onSelect: _go,
        ),
        const SizedBox(height: Gap.md),
        Text('슬라이드 미리보기 · 표시한 문장과 선택한 답은 강의를 닫으면 사라집니다.', style: t.bodySmall),
      ],
    );
  }

  Widget _advanceControl(bool narrow) {
    final voice = _voice;
    Widget timed() => SlideAction(
      _timer == null ? '6초 자동 넘김' : '자동 넘김 정지',
      icon: _timer == null ? Icons.play_arrow : Icons.pause,
      key: const Key('auto-step'),
      compact: narrow,
      selected: _timer != null,
      onTap: _toggleAuto,
    );
    if (voice == null) return timed();
    return ListenableBuilder(
      listenable: voice,
      builder: (context, _) {
        if (!voice.available || voice.blocked || _timer != null) return timed();
        return SlideAction(
          voice.running
              ? '음성 일시정지'
              : voice.track.preview
              ? '검수 음성'
              : '강의 듣기',
          key: const Key('slide-voice'),
          icon: voice.running ? Icons.pause : Icons.record_voice_over_outlined,
          compact: narrow,
          selected: voice.running,
          onTap: () {
            if (voice.running) {
              voice.pause();
            } else {
              setState(_dismissTool);
              unawaited(voice.play(_step));
            }
          },
        );
      },
    );
  }

  Widget _controls(BuildContext context) {
    final c = context.c;
    final narrow =
        MediaQuery.sizeOf(context).width < 380 ||
        MediaQuery.textScalerOf(context).scale(14) > 18;
    final label = _step == _total - 1
        ? '처음부터'
        : _atEnd
        ? (_part == 0 ? '답 확인' : '정리')
        : '다음';
    return Material(
      color: c.surface,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(
              value: (_step + 1) / _total,
              color: c.accent,
              backgroundColor: c.border,
              semanticsLabel: '강의 진행률',
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Gap.md,
                vertical: Gap.sm,
              ),
              child: Row(
                children: [
                  SlideAction(
                    '이전 단계',
                    key: const Key('previous-step'),
                    icon: Icons.chevron_left,
                    compact: true,
                    onTap: _step > 0 ? () => _go(_step - 1) : null,
                  ),
                  const SizedBox(width: Gap.sm),
                  Expanded(
                    child: Text(
                      '${_step + 1} / $_total',
                      key: const Key('slide-progress'),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  if (!_atEnd) ...[
                    const SizedBox(width: Gap.sm),
                    _advanceControl(narrow),
                    const SizedBox(width: Gap.sm),
                  ],
                  SlideAction(
                    label,
                    key: const Key('next-step'),
                    primary: true,
                    onTap: _locked ? null : _next,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
