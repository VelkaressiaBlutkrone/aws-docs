import 'package:flutter/material.dart' hide Text;

import '../data/slide_lesson.dart';
import '../theme/app_theme.dart';
import 'focus_ring.dart';
import 'text.dart';

class SlideAction extends StatelessWidget {
  const SlideAction(
    this.label, {
    super.key,
    required this.onTap,
    this.icon,
    this.selected = false,
    this.primary = false,
    this.compact = false,
  });
  final String label;
  final IconData? icon;
  final bool primary, selected, compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final color = onTap == null
        ? c.textMuted
        : primary
        ? c.onAccent
        : selected
        ? c.accentStrong
        : c.text;
    final action = Material(
      color: onTap == null
          ? c.surface2
          : primary
          ? c.accent
          : selected
          ? c.accentWeak
          : c.surface,
      borderRadius: BorderRadius.circular(Radii.sm),
      child: FocusTap(
        onTap: onTap,
        radius: Radii.sm,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: Touch.min,
            minWidth: Touch.min,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 0 : Gap.md,
            vertical: Gap.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.sm),
            border: Border.all(
              color: primary && onTap != null || selected ? c.accent : c.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) Icon(icon, color: color, size: 20),
              if (icon != null && !compact) const SizedBox(width: Gap.sm),
              if (!compact)
                Flexible(
                  child: Text(
                    label,
                    style: Theme.of(
                      context,
                    ).textTheme.labelLarge?.copyWith(color: color),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    final control = compact ? Tooltip(message: label, child: action) : action;
    if (onTap != null) return control;
    // 미선택 상태의 '답 확인'도 진행률과 분리된 비활성 버튼으로 읽는다.
    return Semantics(
      container: true,
      button: true,
      enabled: false,
      label: label,
      excludeSemantics: true,
      child: control,
    );
  }
}

/// 검색으로 해설이 먼저 노출되지 않도록 확인 문제 앞까지만 찾는다.
class SlideSearch extends StatefulWidget {
  const SlideSearch({
    super.key,
    required this.lesson,
    required this.current,
    required this.saved,
    required this.onSelect,
  });
  final SlideLesson lesson;
  final int current;
  final Set<int> saved;
  final ValueChanged<int> onSelect;
  @override
  State<SlideSearch> createState() => _SlideSearchState();
}

class _SlideSearchState extends State<SlideSearch> {
  final _query = TextEditingController();
  final _scroll = ScrollController();
  final _active = GlobalKey();
  bool _onlySaved = false;

  @override
  void dispose() {
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _filter() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final c = context.c;
    final term = _query.text.trim().toLowerCase();
    final hits = <int>[];
    for (var n = 0; n < lesson.review; n++) {
      if (_onlySaved && !widget.saved.contains(n)) continue;
      final scene = lesson.sceneAt(n);
      final chapter = lesson.scenes[scene];
      final row = scene == 2
          ? lesson.comparison[n - lesson.start(scene) + 1].join(' ')
          : '';
      if ('${chapter.label} ${chapter.title} ${lesson.note(n)} $row'
          .toLowerCase()
          .contains(term)) {
        hits.add(n);
      }
    }
    return SingleChildScrollView(
      controller: _scroll,
      padding: const EdgeInsets.all(Gap.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _query,
            onChanged: (_) => _filter(),
            textInputAction: TextInputAction.search,
            onSubmitted: (_) {
              if (hits.isNotEmpty) widget.onSelect(hits.first);
            },
            decoration: InputDecoration(
              labelText: '문장과 표 검색',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: '검색어 지우기',
                      onPressed: () {
                        _query.clear();
                        _filter();
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          const SizedBox(height: Gap.md),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              SlideAction(
                '표시한 문장 ${widget.saved.length}',
                selected: _onlySaved,
                icon: Icons.bookmark_outline,
                onTap: () {
                  _onlySaved = !_onlySaved;
                  _filter();
                },
              ),
              SlideAction(
                widget.current < lesson.review ? '현재 문장으로' : '전체',
                onTap: () {
                  _query.clear();
                  _onlySaved = false;
                  _filter();
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    final ctx = _active.currentContext;
                    if (ctx != null) {
                      Scrollable.ensureVisible(ctx, alignment: 0.5);
                    }
                  });
                },
              ),
            ],
          ),
          if (hits.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: Gap.xl),
              child: Text('일치하는 문장이 없습니다. 검색어나 표시 필터를 확인하세요.'),
            ),
          for (final n in hits)
            Material(
              key: n == widget.current ? _active : null,
              color: n == widget.current ? c.accentWeak : c.surface,
              child: FocusTap(
                key: ValueKey('sentence-$n'),
                onTap: () => widget.onSelect(n),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Gap.sm,
                    vertical: Gap.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.saved.contains(n) ? "★ " : ""}${lesson.sceneAt(n) + 1}.${n - lesson.start(lesson.sceneAt(n)) + 1}　${lesson.scenes[lesson.sceneAt(n)].label}',
                        style: Theme.of(
                          context,
                        ).textTheme.labelLarge?.copyWith(color: c.accentStrong),
                      ),
                      Text(
                        lesson.note(n),
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(color: c.text),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class SlideExperiment extends StatelessWidget {
  const SlideExperiment({
    super.key,
    required this.lesson,
    required this.index,
    required this.revealed,
    required this.onChange,
  });
  final SlideLesson lesson;
  final int index;
  final bool revealed;
  final void Function(int, bool) onChange;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = Theme.of(context).textTheme;
    final item = lesson.cases[index];
    return ListView(
      padding: const EdgeInsets.all(Gap.lg),
      children: [
        Text(
          lesson.isAliasExample
              ? '이 이름에 CNAME을 추가할 수 있을까요?'
              : '조건을 바꿔 결과를 예상해 봅니다.',
          style: t.titleLarge,
        ),
        const SizedBox(height: Gap.md),
        for (final (i, v) in lesson.cases.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.sm),
            child: SlideAction(
              '${i + 1}. ${v.situation}',
              key: ValueKey('case-$i'),
              selected: i == index,
              onTap: () => onChange(i, false),
            ),
          ),
        SlideAction(
          revealed ? '판단 근거 접기' : '판단 근거 보기',
          primary: true,
          key: const Key('reveal-case'),
          onTap: () => onChange(index, !revealed),
        ),
        if (revealed)
          Semantics(
            liveRegion: true,
            child: Container(
              color: c.accentWeak,
              padding: const EdgeInsets.all(Gap.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.result,
                    style: t.titleMedium?.copyWith(color: c.accentStrong),
                  ),
                  Text(
                    item.reason,
                    style: t.bodyMedium?.copyWith(color: c.text),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: Gap.lg),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            SlideAction('초기화', onTap: () => onChange(0, false)),
            SlideAction(
              index + 1 == lesson.cases.length ? '첫 조건으로' : '다음 조건',
              onTap: () => onChange((index + 1) % lesson.cases.length, false),
            ),
          ],
        ),
      ],
    );
  }
}
