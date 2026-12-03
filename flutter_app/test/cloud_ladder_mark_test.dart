// 브랜드 마크 「구름사다리」 가드 (2026-12-03).
//
// 앱 아이콘이 흰 「A」 한 글자였다. 이름(구름 + 사다리)을 그림으로 옮긴 마크를 Antigravity
// CLI 가 제안한 세 안 중에서 사용자가 골랐다(A안 — 틸 바탕에 흰 구름과 그 안으로 오르는
// 사다리). 같은 그림이 **두 곳에서** 그려진다:
//   - `tool/make_app_icon.py` — 런처·적응형·알림·웹·스토어·OG 이미지(PNG)
//   - `lib/widgets/cloud_ladder_mark.dart` — 앱 헤더의 26px 마크(CustomPainter)
// 둘의 도형 수치가 어긋나면 런처에서 본 마크와 앱 안의 마크가 달라진다. 그래서 두 파일의
// 수치를 **같은 표로** 맞대고(드리프트 가드), 페인터가 실제로 그 모양을 칠하는지 픽셀로 본다.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:aws_docs/widgets/cloud_ladder_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

String _py() => File('../tool/make_app_icon.py').readAsStringSync();

/// 파이썬 생성기의 `NAME = [...]` 또는 `NAME = (...)` 에서 정수를 순서대로 뽑는다.
List<int> _pyInts(String name) {
  final m = RegExp('^$name\\s*=\\s*([\\[(][^\\n]*)\$', multiLine: true)
      .firstMatch(_py());
  expect(m, isNotNull, reason: 'make_app_icon.py 에 $name 이 없다');
  return RegExp(r'\d+')
      .allMatches(m!.group(1)!)
      .map((e) => int.parse(e.group(0)!))
      .toList();
}

List<int> _flat(List<List<int>> xs) => [for (final x in xs) ...x];

void main() {
  group('도형 수치가 생성기와 같다', () {
    test('대조군: 생성기에서 구름 원 세 개를 읽었다', () {
      expect(_pyInts('CLOUD_CIRCLES').length, 9);
    });

    test('구름', () {
      expect(_pyInts('CLOUD_CIRCLES'), _flat(CloudLadderGeometry.cloudCircles));
      expect(_pyInts('CLOUD_BASE'), CloudLadderGeometry.cloudBase);
    });

    test('구름에 뚫린 입구', () {
      expect(_pyInts('GATE'), CloudLadderGeometry.gate);
    });

    test('사다리', () {
      expect(_pyInts('RAILS'), _flat(CloudLadderGeometry.rails));
      expect(_pyInts('RAIL_RADIUS'), [CloudLadderGeometry.railRadius]);
      expect(_pyInts('RUNGS'), _flat(CloudLadderGeometry.rungs));
    });

    test('글리프 외곽 상자', () {
      expect(_pyInts('GLYPH_BOX'), CloudLadderGeometry.glyphBox);
      // 외곽 상자는 도형에서 유도되는 값이다 — 손으로 적은 값이 도형과 맞는지 본다.
      final c = CloudLadderGeometry.cloudCircles;
      final left = c.map((e) => e[0] - e[2]).reduce((a, b) => a < b ? a : b);
      final right = c.map((e) => e[0] + e[2]).reduce((a, b) => a > b ? a : b);
      final top = c.map((e) => e[1] - e[2]).reduce((a, b) => a < b ? a : b);
      final bottom = CloudLadderGeometry.rails.map((e) => e[3]).reduce((a, b) => a > b ? a : b);
      expect(CloudLadderGeometry.glyphBox, [left, top, right, bottom]);
    });
  });

  test('기능 그래픽 SVG 안의 마크가 같은 도형이다', () {
    // 기능 그래픽은 SVG 원본을 그대로 렌더링하므로 그 안의 마크가 따로 그려져 있다.
    final svg =
        File('../docs/play/assets/feature-graphic.svg').readAsStringSync();
    for (final c in CloudLadderGeometry.cloudCircles) {
      expect(svg, contains('cx="${c[0]}" cy="${c[1]}" r="${c[2]}"'), reason: '$c');
    }
    for (final r in [...CloudLadderGeometry.rails, ...CloudLadderGeometry.rungs]) {
      expect(svg, contains('x="${r[0]}" y="${r[1]}" width="${r[2] - r[0]}" height="${r[3] - r[1]}"'),
          reason: '$r');
    }
    // 글자 없이 성립하는 그래픽이다 — Play 의 제3자 상표 정책 때문에 「AWS」 를 넣지 않는다.
    expect(svg, isNot(contains('<text')));
    expect(svg, isNot(contains('AWS')));
  });

  group('「A」 마크가 남아 있지 않다', () {
    test('생성기가 글자 「A」 를 그리지 않는다', () {
      expect(_py(), isNot(contains('"A"')));
      expect(_py(), contains('def draw_glyph'));
    });

    test('헤더가 글자 「A」 대신 마크 위젯을 쓴다', () {
      final src = File('lib/pages/home/home_header.dart').readAsStringSync();
      expect(src, isNot(contains("Text('A'")));
      expect(src, contains('CloudLadderMark('));
    });
  });

  testWidgets('페인터가 구름과 사다리를 칠한다(512px 픽셀 표본)', (tester) async {
    const fg = Color(0xFFFFFFFF);
    const bg = Color(0xFF0E8175);
    final key = GlobalKey();
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: key,
          child: const SizedBox(
            width: 512,
            height: 512,
            child: CloudLadderMark(
                background: bg, foreground: fg, cornerRadius: 0),
          ),
        ),
      ),
    ));
    late List<int> rgba;
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      rgba = data!.buffer.asUint8List().toList();
    });
    Color at(int x, int y) {
      final i = (y * 512 + x) * 4;
      return Color.fromARGB(rgba[i + 3], rgba[i], rgba[i + 1], rgba[i + 2]);
    }

    // 표본은 도형 한가운데만 고른다(가장자리 안티에일리어싱을 피한다). 좌표는 512 단위 그대로다
    // — 박스가 512 이고 글리프를 512 아이콘과 같은 크기로 그리기 때문이다.
    expect(at(10, 10), bg, reason: '대조군: 모서리는 배경이다');
    expect(at(262, 130), fg, reason: '가운데 구름 원');
    expect(at(120, 220), fg, reason: '왼쪽 구름 원');
    expect(at(256, 210), bg, reason: '구름에 뚫린 입구(배경색)');
    expect(at(210, 320), fg, reason: '왼쪽 레일');
    expect(at(302, 380), fg, reason: '오른쪽 레일');
    expect(at(256, 306), fg, reason: '둘째 발판');
    expect(at(256, 337), bg, reason: '발판 사이');
    expect(at(256, 440), bg, reason: '사다리 아래');
  });
}
