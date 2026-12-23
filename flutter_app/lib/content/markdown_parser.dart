import '../models/study_content.dart';

// SAA 검수 원본과 음성 대본의 원문 해시는 보존하고, 독자에게는 보강 날짜와
// 근거만 보여 준다. 보강 문구와 출처에 붙은 편집 표기에 한정한다.
final _batchLabel = RegExp(
  r'보강(?: ?\(갭 (?:`G-[^)]+|배치 B\d[^)]*)\)| — 갭 배치 B[\w-]+\(`G-[^)]+\))(?=\*\*)',
);
final _sourceLabel = RegExp(r'\(갭 배치 B\d+[a-z]?: (\d{4}-\d{2}-\d{2})\)');

String _readerLine(String line) => line
    .replaceAll(_batchLabel, '보강')
    .replaceAllMapped(_sourceLabel, (m) => '(${m[1]})')
    .replaceAll(RegExp(r'갭 노트 `G-[\d.-]+`'), '검토 기록')
    .replaceAll(RegExp(r' \(G-[\d.-]+(?: 보강)?\)'), '')
    .replaceAll(RegExp(r'\(`G-[\d.-]+`(?:·`G-[\d.-]+`)*\)'), '')
    .replaceAll(RegExp(r'`G-[\d.-]+` '), '')
    .replaceAll(RegExp(r'`G-[\d.-]+`는'), '해당 항목은')
    .replaceAll(RegExp(r'`G-[\d.-]+`~`\d+`의'), '별도 검토 항목의');

/// 우리 학습문서 Markdown 하위집합 파서(스펙 §5). 인식 못 한 줄은
/// 문단으로 degrade — 절대 throw 하지 않는다.
StudyContent parseStudyDoc(String raw) {
  final lines = raw.replaceAll('\r\n', '\n').split('\n');
  var i = 0;

  final fm = <String, String>{};
  final coversTasks = <String>[];
  final sources = <StudySource>[];

  if (i < lines.length && lines[i].trim() == '---') {
    i++;
    while (i < lines.length && lines[i].trim() != '---') {
      final m = RegExp(r'^([A-Za-z][A-Za-z0-9]*):\s*(.*)$').firstMatch(lines[i]);
      if (m == null) {
        i++;
        continue;
      }
      final key = m.group(1)!;
      final val = m.group(2)!.trim();
      if (val.isEmpty && key == 'coversTasks') {
        i++;
        while (i < lines.length && lines[i].trimLeft().startsWith('- ')) {
          coversTasks
              .add(lines[i].trimLeft().substring(2).trim().replaceAll('"', ''));
          i++;
        }
        continue;
      }
      if (val.isEmpty && key == 'sources') {
        i++;
        while (i < lines.length && lines[i].trimLeft().startsWith('- ')) {
          final titleLine = lines[i].trimLeft().substring(2);
          final tm = RegExp(r'^title:\s*(.*)$').firstMatch(titleLine);
          final title = tm != null ? tm.group(1)!.trim() : '';
          var url = '';
          if (i + 1 < lines.length) {
            final um = RegExp(r'^\s*url:\s*(.*)$').firstMatch(lines[i + 1]);
            if (um != null) {
              url = um.group(1)!.trim();
              i++;
            }
          }
          sources.add(StudySource(title: title, url: url));
          i++;
        }
        continue;
      }
      fm[key] = val;
      i++;
    }
    if (i < lines.length) i++; // 닫는 ---
  }

  if (fm['certCode'] == 'SAA-C03') {
    for (var j = i; j < lines.length; j++) {
      if (lines[j].contains('갭 ') || lines[j].contains('G-')) {
        lines[j] = _readerLine(lines[j]);
      }
    }
  }
  final blocks = _parseBlocks(lines, i, lines.length);

  return StudyContent(
    examGuideTaskId: fm['examGuideTaskId'] ?? '',
    certCode: fm['certCode'] ?? '',
    title: fm['title'] ?? '',
    domain: int.tryParse(fm['domain'] ?? '') ?? 0,
    domainName: fm['domainName'],
    domainWeightPct: int.tryParse(fm['domainWeightPct'] ?? ''),
    lastVerified: fm['lastVerified'],
    coversTasks: coversTasks,
    sources: sources,
    blocks: blocks,
  );
}

List<MdBlock> _parseBlocks(List<String> lines, int start, int end) {
  final blocks = <MdBlock>[];
  var i = start;
  while (i < end) {
    final line = lines[i];
    final s = line.trim();

    if (s.isEmpty) {
      i++;
      continue;
    }
    if (s == '---') {
      blocks.add(const MdDivider());
      i++;
      continue;
    }

    final h = RegExp(r'^(#{1,6})\s+(.*)$').firstMatch(s);
    if (h != null) {
      final (text, anchor) = _splitAnchor(h.group(2)!.trim());
      blocks.add(MdHeading(h.group(1)!.length, text, anchor: anchor));
      i++;
      continue;
    }

    if (s.startsWith('```')) {
      final buf = <String>[];
      i++;
      while (i < end && !lines[i].trim().startsWith('```')) {
        buf.add(lines[i]);
        i++;
      }
      if (i < end) i++;
      blocks.add(MdCode(buf.join('\n')));
      continue;
    }

    if (s.startsWith('<details>')) {
      var summary = '';
      final sm = RegExp(r'<summary>(.*?)</summary>').firstMatch(line);
      if (sm != null) summary = sm.group(1)!.trim();
      i++;
      final inner = <String>[];
      while (i < end && !lines[i].trim().startsWith('</details>')) {
        if (summary.isEmpty) {
          final sm2 = RegExp(r'<summary>(.*?)</summary>').firstMatch(lines[i]);
          if (sm2 != null) {
            summary = sm2.group(1)!.trim();
            i++;
            continue;
          }
        }
        inner.add(lines[i]);
        i++;
      }
      if (i < end) i++;
      blocks.add(MdDetails(summary, _parseBlocks(inner, 0, inner.length)));
      continue;
    }

    if (s.startsWith('|')) {
      final tbl = <String>[];
      while (i < end && lines[i].trim().startsWith('|')) {
        tbl.add(lines[i].trim());
        i++;
      }
      if (tbl.length >= 2) {
        List<List<MdSpan>> cells(String r) => r
            .split('|')
            .map((c) => c.trim())
            .where((c) => c.isNotEmpty)
            .map(_inline)
            .toList();
        final headers = cells(tbl[0]);
        final rows = <List<List<MdSpan>>>[];
        for (var r = 2; r < tbl.length; r++) {
          rows.add(cells(tbl[r]));
        }
        blocks.add(MdTable(headers, rows));
      }
      continue;
    }

    if (s.startsWith('>')) {
      final buf = <String>[];
      while (i < end && lines[i].trim().startsWith('>')) {
        buf.add(lines[i].trim().replaceFirst(RegExp(r'^>\s?'), ''));
        i++;
      }
      blocks.add(MdQuote(_inline(buf.join(' '))));
      continue;
    }

    if (RegExp(r'^- \[[ xX]\](\s|$)').hasMatch(s)) {
      final items = <MdChecklistItem>[];
      while (i < end && RegExp(r'^- \[[ xX]\](\s|$)').hasMatch(lines[i].trim())) {
        final t = lines[i].trim();
        final checked = t.startsWith('- [x]') || t.startsWith('- [X]');
        items.add(MdChecklistItem(
            checked: checked, spans: _inline(t.substring(5).trim())));
        i++;
      }
      blocks.add(MdChecklist(items));
      continue;
    }

    if (s.startsWith('- ')) {
      final items = <List<MdSpan>>[];
      while (i < end &&
          lines[i].trim().startsWith('- ') &&
          !RegExp(r'^- \[[ xX]\](\s|$)').hasMatch(lines[i].trim())) {
        items.add(_inline(lines[i].trim().substring(2).trim()));
        i++;
      }
      // 진전 보장: 불릿이 한 줄도 소비하지 못하면(0-소비) 문단으로 degrade하고
      // i를 전진시켜 무한루프를 봉인한다(CODE-C-001 방어선).
      if (items.isEmpty) {
        blocks.add(MdParagraph(_inline(s)));
        i++;
        continue;
      }
      blocks.add(MdBullets(items));
      continue;
    }

    if (RegExp(r'^\d+\.\s').hasMatch(s)) {
      final items = <List<MdSpan>>[];
      while (i < end && RegExp(r'^\d+\.\s').hasMatch(lines[i].trim())) {
        items.add(_inline(lines[i].trim().replaceFirst(RegExp(r'^\d+\.\s'), '')));
        i++;
      }
      blocks.add(MdNumbered(items));
      continue;
    }

    // 문단: 다음 빈 줄/특수 블록 전까지 합침
    final startI = i;
    final buf = <String>[];
    while (i < end) {
      final l = lines[i].trim();
      if (l.isEmpty ||
          l == '---' ||
          l.startsWith('#') ||
          l.startsWith('```') ||
          l.startsWith('|') ||
          l.startsWith('>') ||
          l.startsWith('- ') ||
          l.startsWith('<details>') ||
          RegExp(r'^\d+\.\s').hasMatch(l)) {
        break;
      }
      buf.add(l);
      i++;
    }
    if (buf.isNotEmpty) {
      blocks.add(MdParagraph(_inline(buf.join(' '))));
    } else if (i == startI) {
      // 어떤 블록 분기도 이 줄을 소비하지 못했다(미지원 #스타일 등 — 예: #{1,6}을
      // 벗어나는 ####### 또는 공백 없는 #제목). 리터럴 문단으로 degrade하고
      // 인덱스를 강제 전진시킨다 — 진전 보장으로 무한루프를 원천 차단한다.
      blocks.add(MdParagraph(_inline(lines[i].trim())));
      i++;
    }
  }
  return blocks;
}

// 제목 끝의 {#id} 앵커. id는 소문자/숫자/하이픈만(케밥). 불일치는 리터럴 유지.
final _anchorRe = RegExp(r'\s*\{#([a-z0-9][a-z0-9-]*)\}$');

(String, String?) _splitAnchor(String text) {
  final m = _anchorRe.firstMatch(text);
  if (m == null) return (text, null);
  return (text.substring(0, m.start).trimRight(), m.group(1));
}

final _inlineRe =
    RegExp(r'(\*\*([^*]+)\*\*)|(`([^`]+)`)|((?:https?:\/\/)[^\s)]+)');

List<MdSpan> _inline(String text) {
  final spans = <MdSpan>[];
  var last = 0;
  for (final m in _inlineRe.allMatches(text)) {
    if (m.start > last) spans.add(MdSpan(text.substring(last, m.start)));
    if (m.group(1) != null) {
      // 굵게 안의 인라인 코드·URL 을 다시 갈라 굵게를 유지한 채 넘긴다 — 한 덩어리로
      // 넘기면 백틱이 글자로 보였다(2026-11-18 라이브 점검, 전 자격증 약 2,400 구간).
      spans.addAll(_boldInner(m.group(2)!));
    } else if (m.group(3) != null) {
      spans.add(MdSpan(m.group(4)!, code: true));
    } else {
      final url = m.group(5)!;
      spans.add(MdSpan(url, url: url));
    }
    last = m.end;
  }
  if (last < text.length) spans.add(MdSpan(text.substring(last)));
  if (spans.isEmpty) spans.add(MdSpan(text));
  return spans;
}

final _boldInnerRe = RegExp(r'(`([^`]+)`)|((?:https?:\/\/)[^\s)]+)');

/// 굵게 구간 안쪽을 코드·URL 로 갈라 모두 `bold: true` 로 돌려준다.
List<MdSpan> _boldInner(String text) {
  final spans = <MdSpan>[];
  var last = 0;
  for (final m in _boldInnerRe.allMatches(text)) {
    if (m.start > last) spans.add(MdSpan(text.substring(last, m.start), bold: true));
    if (m.group(1) != null) {
      spans.add(MdSpan(m.group(2)!, bold: true, code: true));
    } else {
      final url = m.group(3)!;
      spans.add(MdSpan(url, bold: true, url: url));
    }
    last = m.end;
  }
  if (last < text.length) spans.add(MdSpan(text.substring(last), bold: true));
  if (spans.isEmpty) spans.add(MdSpan(text, bold: true));
  return spans;
}
