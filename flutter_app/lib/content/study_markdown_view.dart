import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart' hide Text;

import '../models/study_content.dart';
import '../theme/app_theme.dart';
import '../util/keep_all.dart';
import '../util/open_link.dart';
import '../widgets/text.dart';

enum _Kind { why, pitfalls, plain }

_Kind _kindOf(String h) {
  if (h.startsWith('🎯')) return _Kind.why;
  if (h.startsWith('⚠️')) return _Kind.pitfalls;
  return _Kind.plain;
}

/// MdBlock 목록을 DESIGN.md 토큰으로 렌더. H2 섹션 단위로 묶어
/// 🎯=액센트 콜아웃 / ⚠️=warning 블록으로 스타일링.
class StudyMarkdownView extends StatelessWidget {
  const StudyMarkdownView({
    super.key,
    required this.blocks,
    this.anchorKeys,
    this.headingTrailing,
  });

  final List<MdBlock> blocks;
  final Map<String, GlobalKey>? anchorKeys;

  /// 앵커 있는 헤딩의 오른쪽 슬롯(예: 오디오 시크 아이콘). null 반환이면 미표시.
  final Widget? Function(String anchor)? headingTrailing;

  Key? _anchorKey(MdHeading? h) {
    final id = h?.anchor;
    if (id == null) return null;
    return anchorKeys?[id];
  }

  @override
  Widget build(BuildContext context) {
    final sections = <({MdHeading? head, List<MdBlock> body})>[];
    MdHeading? head;
    var body = <MdBlock>[];
    void flush() => sections.add((head: head, body: body));
    for (final b in blocks) {
      if (b is MdHeading && b.level == 2) {
        flush();
        head = b;
        body = <MdBlock>[];
      } else {
        body.add(b);
      }
    }
    flush();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final s in sections) _section(context, s.head, s.body)],
    );
  }

  Widget _section(BuildContext context, MdHeading? head, List<MdBlock> body) {
    final c = context.c;
    final kind = head == null ? _Kind.plain : _kindOf(head.text);
    final children = <Widget>[
      if (head != null)
        Padding(
          key: _anchorKey(head),
          padding: const EdgeInsets.only(top: Gap.xl, bottom: Gap.sm),
          child: () {
            final trailing =
                (head.anchor != null) ? headingTrailing?.call(head.anchor!) : null;
            final title = Text(head.text,
                style: Theme.of(context).textTheme.headlineSmall);
            return trailing == null
                ? title
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: title),
                      const SizedBox(width: Gap.sm),
                      trailing,
                    ],
                  );
          }(),
        ),
      for (final b in body) _block(context, b),
    ];
    switch (kind) {
      case _Kind.why:
        return _callout(bg: c.accentWeak, bar: c.accent, children: children);
      case _Kind.pitfalls:
        return _callout(bg: c.warningWeak, bar: c.warning, children: children);
      case _Kind.plain:
        return Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: children);
    }
  }

  Widget _callout(
      {required Color bg, required Color bar, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: Gap.md),
      padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.xs, Gap.lg, Gap.lg),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border(left: BorderSide(color: bar, width: 3)),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _block(BuildContext context, MdBlock b) {
    final c = context.c;
    final t = Theme.of(context).textTheme;
    switch (b) {
      case MdHeading(:final level, :final text, :final anchor):
        Key? headingKey;
        if (anchor != null) headingKey = anchorKeys?[anchor];
        final trailing =
            (anchor != null) ? headingTrailing?.call(anchor) : null;
        return Padding(
          key: headingKey,
          padding: EdgeInsets.only(
              top: level <= 2 ? Gap.lg : Gap.md, bottom: Gap.xs),
          child: trailing == null
              ? Text(text, style: level >= 3 ? t.titleMedium : t.titleLarge)
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(text,
                          style: level >= 3 ? t.titleMedium : t.titleLarge),
                    ),
                    const SizedBox(width: Gap.sm),
                    trailing,
                  ],
                ),
        );
      case MdParagraph(:final spans):
        return Padding(
          padding: const EdgeInsets.only(bottom: Gap.md),
          child: _spans(context, spans, t.bodyLarge!),
        );
      case MdQuote(:final spans):
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: Gap.md),
          padding: const EdgeInsets.all(Gap.md),
          decoration: BoxDecoration(
            color: c.surface2,
            borderRadius: BorderRadius.circular(Radii.sm),
            border: Border(left: BorderSide(color: c.borderStrong, width: 3)),
          ),
          child: _spans(context, spans, t.bodyMedium!.copyWith(color: c.text)),
        );
      case MdBullets(:final items):
        return Padding(
          padding: const EdgeInsets.only(bottom: Gap.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final it in items)
                _row(
                    leading: Container(
                        margin: const EdgeInsets.only(top: 9, right: 10),
                        width: 5,
                        height: 5,
                        decoration:
                            BoxDecoration(color: c.accent, shape: BoxShape.circle)),
                    child: _spans(context, it, t.bodyLarge!)),
            ],
          ),
        );
      case MdNumbered(:final items):
        return Padding(
          padding: const EdgeInsets.only(bottom: Gap.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var k = 0; k < items.length; k++)
                _row(
                    leading: Padding(
                        padding: const EdgeInsets.only(right: 8, top: 1),
                        child: Text('${k + 1}.',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontVariations: Wght.w700, color: c.accent))),
                    child: _spans(context, items[k], t.bodyLarge!)),
            ],
          ),
        );
      case MdChecklist(:final items):
        return Padding(
          padding: const EdgeInsets.only(bottom: Gap.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final it in items)
                _row(
                    leading: Padding(
                      padding: const EdgeInsets.only(top: 2, right: 8),
                      child: Icon(
                          it.checked
                              ? Icons.check_box_outlined
                              : Icons.check_box_outline_blank,
                          size: 18,
                          color: c.accent),
                    ),
                    child: _spans(context, it.spans, t.bodyLarge!)),
            ],
          ),
        );
      case MdTable(:final headers, :final rows):
        return _table(context, headers, rows);
      case MdCode(:final text):
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: Gap.md),
          padding: const EdgeInsets.all(Gap.md),
          decoration: BoxDecoration(
              color: c.surface2, borderRadius: BorderRadius.circular(Radii.sm)),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(text,
                style: TextStyle(
                    fontFamily: AppTheme.monoFamily,
                    fontSize: 13,
                    height: 1.7,
                    color: c.text)),
          ),
        );
      case MdDetails(:final summary, :final body):
        return Container(
          margin: const EdgeInsets.only(bottom: Gap.sm),
          // 배경색은 Material이 담당한다. DecoratedBox(Container)에 배경색을 두면
          // ExpansionTile 내부 ListTile의 잉크/배경이 가려진다는 assertion이 난다.
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.sm),
            border: Border.all(color: c.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: c.surface,
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: Gap.md),
                childrenPadding:
                    const EdgeInsets.fromLTRB(Gap.md, 0, Gap.md, Gap.md),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                title: Text(summary, style: t.labelLarge),
                children: [for (final ib in body) _block(context, ib)],
              ),
            ),
          ),
        );
      case MdDivider():
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: Gap.sm),
          child: Divider(color: c.border, height: 1),
        );
    }
  }

  Widget _row({required Widget leading, required Widget child}) => Padding(
        padding: const EdgeInsets.only(bottom: Gap.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [leading, Expanded(child: child)],
        ),
      );

  Widget _spans(BuildContext context, List<MdSpan> spans, TextStyle base) =>
      spans.any((s) => s.url != null)
          ? _LinkedSpans(spans: spans, base: base)
          : Text.rich(_spanTree(context, spans, base), style: base);

  Widget _table(BuildContext context, List<List<MdSpan>> headers,
      List<List<List<MdSpan>>> rows) {
    if (headers.isEmpty) return const SizedBox.shrink();
    final c = context.c;
    final t = Theme.of(context).textTheme;
    final headStyle = t.labelLarge!;
    final bodyStyle = t.bodyMedium!.copyWith(color: c.text);
    List<MdSpan> cell(List<List<MdSpan>> cells, int k) =>
        k < cells.length ? cells[k] : const [MdSpan('')];
    TableRow buildRow(List<List<MdSpan>> cells, {required bool header}) =>
        TableRow(
          decoration: BoxDecoration(color: header ? c.surface2 : null),
          children: [
            for (var k = 0; k < headers.length; k++)
              Padding(
                padding: const EdgeInsets.all(Gap.sm),
                child: _spans(
                    context, cell(cells, k), header ? headStyle : bodyStyle),
              ),
          ],
        );
    Widget box(Map<int, TableColumnWidth>? widths) => Container(
          margin: const EdgeInsets.only(bottom: Gap.md),
          decoration: BoxDecoration(
              border: Border.all(color: c.border),
              borderRadius: BorderRadius.circular(Radii.sm)),
          child: Table(
            columnWidths: widths,
            border: TableBorder.symmetric(inside: BorderSide(color: c.border)),
            defaultVerticalAlignment: TableCellVerticalAlignment.top,
            children: [
              buildRow(headers, header: true),
              for (final r in rows) buildRow(r, header: false),
            ],
          ),
        );
    return LayoutBuilder(
      builder: (context, constraints) {
        final n = headers.length;
        final width = constraints.maxWidth;
        // 넓은 화면은 균등 폭 — 한 열에 140 이 돌아가면 읽기에 충분하다.
        if (width >= 600 && width >= n * 140) return box(null);

        // 좁은 화면은 열마다 가장 긴 낱말(min)과 줄바꿈 없는 폭(max)을 재서 정한다.
        final scaler = MediaQuery.textScalerOf(context);
        final inherited = DefaultTextStyle.of(context).style;
        final mins = List.filled(n, 0.0);
        final maxes = List.filled(n, 0.0);
        for (final (r, cells) in [headers, ...rows].indexed) {
          for (var k = 0; k < n; k++) {
            final style = inherited.merge(r == 0 ? headStyle : bodyStyle);
            final p = TextPainter(
              text: keepAllSpan(
                  TextSpan(
                      style: style,
                      children: [_spanTree(context, cell(cells, k), style)]),
                  inherited: style),
              textDirection: TextDirection.ltr,
              textScaler: scaler,
            )..layout();
            const pad = Gap.sm * 2 + 1; // 좌우 패딩 + 구분선
            mins[k] = math.max(mins[k], p.minIntrinsicWidth + pad);
            maxes[k] = math.max(maxes[k], p.maxIntrinsicWidth + pad);
            p.dispose();
          }
        }
        final avail = width - 2; // 바깥 테두리
        final fitted = fitTableColumns(mins, maxes, avail);
        if (fitted != null) {
          return box({
            for (var k = 0; k < n; k++) k: FixedColumnWidth(fitted[k]),
          });
        }
        final widths = [
          for (var k = 0; k < n; k++)
            mins[k] > 240 ? 240.0 : math.max(mins[k], math.min(maxes[k], 160.0)),
        ];
        return _ScrollableTable(
          width: widths.reduce((a, b) => a + b) + 2,
          child: box({
            for (var k = 0; k < n; k++) k: FixedColumnWidth(widths[k]),
          }),
        );
      },
    );
  }
}

/// 열 폭을 [available] 안에 맞춘다. 모든 열의 가장 긴 낱말이 들어가지 않으면 null —
/// 그때는 낱말을 쪼개는 대신 가로로 스크롤한다. 남는 폭은 글이 많은 열에 더 준다.
@visibleForTesting
List<double>? fitTableColumns(
    List<double> mins, List<double> maxes, double available) {
  final need = mins.fold(0.0, (a, b) => a + b);
  if (need > available) return null;
  final extra = available - need;
  final wants = [
    for (var k = 0; k < mins.length; k++) math.sqrt(maxes[k] - mins[k] + 1)
  ];
  final total = wants.fold(0.0, (a, b) => a + b);
  return [
    for (var k = 0; k < mins.length; k++) mins[k] + extra * wants[k] / total
  ];
}

TextSpan _spanTree(BuildContext context, List<MdSpan> spans, TextStyle base,
    {Map<int, GestureRecognizer> links = const {}}) {
  final c = context.c;
  return TextSpan(children: [
    for (final (i, s) in spans.indexed)
      TextSpan(
        text: s.text,
        recognizer: links[i],
        style: s.code
            ? base.copyWith(
                fontFamily: AppTheme.monoFamily,
                fontSize: (base.fontSize ?? 15) - 1,
                color: c.accentStrong,
                // 굵게 안의 코드는 굵기를 유지한다(JetBrainsMono 700 번들).
                fontWeight: s.bold ? FontWeight.w700 : null,
                fontVariations: s.bold ? Wght.w700 : null)
            : s.bold
                ? base.copyWith(
                    fontWeight: FontWeight.w700,
                    fontVariations: Wght.w700,
                    color: c.text)
                : s.url != null
                    ? base.copyWith(
                        color: c.accent,
                        decoration: TextDecoration.underline,
                        decorationColor: c.accent)
                    : base,
      ),
  ]);
}

/// URL 조각이 있는 문단. 누름 인식기는 수명을 관리해야 해서 State 가 든다.
class _LinkedSpans extends StatefulWidget {
  const _LinkedSpans({required this.spans, required this.base});

  final List<MdSpan> spans;
  final TextStyle base;

  @override
  State<_LinkedSpans> createState() => _LinkedSpansState();
}

class _LinkedSpansState extends State<_LinkedSpans> {
  final _links = <int, TapGestureRecognizer>{};

  void _clear() {
    for (final r in _links.values) {
      r.dispose();
    }
    _links.clear();
  }

  @override
  void didUpdateWidget(_LinkedSpans old) {
    super.didUpdateWidget(old);
    if (!identical(old.spans, widget.spans)) _clear();
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    for (final (i, s) in widget.spans.indexed) {
      final url = s.url;
      if (url != null) {
        _links.putIfAbsent(
            i, () => TapGestureRecognizer()..onTap = () => openLink(url));
      }
    }
    return Text.rich(
        _spanTree(context, widget.spans, widget.base, links: _links),
        style: widget.base);
  }
}

/// 좁은 화면에 들어가지 않는 표. 옆으로 더 있다는 것을 글과 스크롤바로 알린다.
class _ScrollableTable extends StatefulWidget {
  const _ScrollableTable({required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  State<_ScrollableTable> createState() => _ScrollableTableState();
}

class _ScrollableTableState extends State<_ScrollableTable> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('표를 좌우로 밀어 볼 수 있습니다.',
              style: TextStyle(fontSize: 12, color: context.c.textMuted)),
          const SizedBox(height: Gap.xs),
          Scrollbar(
            controller: _controller,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              child: SizedBox(width: widget.width, child: widget.child),
            ),
          ),
          const SizedBox(height: Gap.sm),
        ],
      );
}
