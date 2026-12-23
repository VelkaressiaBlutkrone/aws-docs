import 'dart:convert';
import 'dart:io';

import 'package:aws_docs/content/markdown_parser.dart';
import 'package:aws_docs/data/content_index.dart';
import 'package:aws_docs/models/study_content.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('README의 문서·문항·검수·개방 상태를 인덱스 및 원장과 대조한다', () {
    final readme = File('../README.md').readAsLinesSync();
    final rows = [
      for (final line in readme)
        if (RegExp(r'^\s*\|\s*[A-Z]+-C\d+ *\|').hasMatch(line))
          line.split('|').map((s) => s.trim()).toList(),
    ];
    expect(rows.map((row) => row[1]), unorderedEquals(kContentIndex.keys));
    for (final row in rows) {
      final code = row[1];
      final entries = kContentIndex[code]!;
      final prefix = code.split('-').first.toLowerCase();
      final ledger = File('../docs/review-ledger/$prefix.json');
      final reviewed = ledger.existsSync()
          ? jsonDecode(ledger.readAsStringSync())['entries'] as List
          : const [];
      final verified = reviewed.fold<int>(
        0,
        (n, e) => n + (e['questions'] as int),
      );
      final total = entries.fold<int>(0, (n, e) {
        final file = File(e.questionsAsset);
        if (!file.existsSync()) return n;
        return n +
            (jsonDecode(file.readAsStringSync())['questions'] as List).length;
      });
      expect(
        entries.fold<int>(0, (n, e) => n + e.questionCount),
        verified,
        reason: code,
      );
      expect(row.sublist(2, 5), [
        '${entries.length}',
        '$total',
        '$verified',
      ], reason: code);
      expect(
        row[5].contains('개방'),
        certExamHasWeightedCapacity(code),
        reason: code,
      );
    }
  });

  test('SAA 보강 내역은 날짜·출처와 앵커를 유지하고 편집 번호를 노출하지 않는다', () {
    var checked = 0;
    for (final entry in contentFor('SAA-C03')) {
      final raw = File(entry.mdAsset).readAsStringSync();
      if (!raw.contains('갭 ')) continue;
      checked++;
      final doc = parseStudyDoc(raw);
      final text = [
        for (final block in doc.blocks)
          ...switch (block) {
            MdQuote(:final spans) || MdParagraph(:final spans) => spans,
            MdBullets(:final items) ||
            MdNumbered(:final items) => items.expand((v) => v),
            _ => const <MdSpan>[],
          },
      ].map((s) => s.text).join();
      expect(
        text,
        isNot(contains(RegExp(r'배치 B\d|G-\d\.\d-'))),
        reason: entry.taskId,
      );
      for (final m in RegExp(r'\d{4}-\d{2}-\d{2} 보강').allMatches(raw)) {
        expect(text, contains(m[0]), reason: entry.taskId);
      }
      final anchors = doc.blocks
          .whereType<MdHeading>()
          .map((h) => h.anchor)
          .whereType<String>();
      expect(
        anchors,
        RegExp(r'^#+ [^\r\n]+\{#([\w-]+)\}\s*$', multiLine: true)
            .allMatches(raw)
            .map((m) => m[1]),
        reason: entry.taskId,
      );
    }
    expect(checked, greaterThanOrEqualTo(22));
    final example = parseStudyDoc(
      '---\ncertCode: SAA-C03\n---\n'
      '1. 출처 — https://example.com/doc (갭 배치 B7b: 2026-10-21)',
    );
    final spans = (example.blocks.single as MdNumbered).items.single;
    expect(
      spans.map((s) => s.text).join(),
      '출처 — https://example.com/doc (2026-10-21)',
    );
  });
}
