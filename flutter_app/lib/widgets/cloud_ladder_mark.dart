import 'package:flutter/widgets.dart';

/// 브랜드 마크 「구름사다리」의 도형(512 단위).
///
/// ⚠️ `tool/make_app_icon.py` 와 **같은 수치**여야 한다 — 그 생성기가 런처·알림·웹·스토어
/// 아이콘을 그리고 이 위젯이 앱 헤더의 마크를 그린다. `cloud_ladder_mark_test.dart` 가 두
/// 파일의 수치를 맞댄다. 원안은 Antigravity CLI 의 A안(2026-12-03, 사용자 선택)이다.
abstract final class CloudLadderGeometry {
  /// 구름을 이루는 원 세 개: [cx, cy, r].
  static const cloudCircles = [
    [160, 204, 56],
    [262, 184, 76],
    [358, 210, 50],
  ];

  /// 구름의 평평한 밑면: [left, top, right, bottom].
  static const cloudBase = [160, 204, 358, 260];

  /// 사다리가 들어가는 입구(위 두 모서리만 둥근 사각형): [left, top, right, bottom, radius].
  /// 이 영역은 배경으로 **뚫린다** — 투명 배경이면 투명하게 남는다.
  static const gate = [176, 188, 336, 262, 34];

  /// 레일 두 개: [left, top, right, bottom]. 양 끝이 [railRadius] 로 둥글다.
  static const rails = [
    [196, 208, 224, 406],
    [288, 208, 316, 406],
  ];
  static const railRadius = 14;

  /// 발판 세 개: [left, top, right, bottom].
  static const rungs = [
    [210, 232, 302, 256],
    [210, 294, 302, 318],
    [210, 356, 302, 380],
  ];

  /// 글리프 전체의 외곽 상자: [left, top, right, bottom]. 이 상자를 마크 한가운데에 둔다.
  static const glyphBox = [104, 108, 408, 406];

  /// 마크 한 변에 대한 글리프 너비의 비율 — 512 아이콘에서 글리프가 차지하는 너비다.
  static const double glyphWidthRatio = (408 - 104) / 512;
}

/// 둥근 사각형 바탕 위의 구름사다리 마크.
///
/// [background] 가 null 이면 바탕을 칠하지 않고 글리프만 그린다(입구는 투명하게 뚫린다).
class CloudLadderMark extends StatelessWidget {
  const CloudLadderMark({
    super.key,
    required this.foreground,
    this.background,
    this.cornerRadius = 0,
    this.glyphWidthRatio = CloudLadderGeometry.glyphWidthRatio,
  });

  final Color foreground;
  final Color? background;
  final double cornerRadius;
  final double glyphWidthRatio;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _CloudLadderPainter(
            foreground, background, cornerRadius, glyphWidthRatio),
      );
}

class _CloudLadderPainter extends CustomPainter {
  _CloudLadderPainter(
      this.foreground, this.background, this.cornerRadius, this.glyphWidthRatio);

  final Color foreground;
  final Color? background;
  final double cornerRadius;
  final double glyphWidthRatio;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final bg = background;
    if (bg != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(cornerRadius)),
        Paint()..color = bg,
      );
    }
    const g = CloudLadderGeometry.glyphBox;
    final glyphW = (g[2] - g[0]).toDouble();
    final glyphH = (g[3] - g[1]).toDouble();
    final s = side * glyphWidthRatio / glyphW;
    canvas.save();
    canvas.translate((size.width - glyphW * s) / 2 - g[0] * s,
        (size.height - glyphH * s) / 2 - g[1] * s);
    canvas.scale(s);

    final fill = Paint()..color = foreground;
    Rect r(List<int> v) => Rect.fromLTRB(
        v[0].toDouble(), v[1].toDouble(), v[2].toDouble(), v[3].toDouble());

    // 입구를 뚫으려면 구름과 같은 레이어에서 clear 로 지워야 한다(바탕은 건드리지 않는다).
    canvas.saveLayer(Rect.fromLTRB(0, 0, 512, 512), Paint());
    for (final c in CloudLadderGeometry.cloudCircles) {
      canvas.drawCircle(
          Offset(c[0].toDouble(), c[1].toDouble()), c[2].toDouble(), fill);
    }
    canvas.drawRect(r(CloudLadderGeometry.cloudBase), fill);
    const gate = CloudLadderGeometry.gate;
    final gr = Radius.circular(gate[4].toDouble());
    canvas.drawRRect(
      RRect.fromRectAndCorners(r(gate), topLeft: gr, topRight: gr),
      Paint()..blendMode = BlendMode.clear,
    );
    const rr = CloudLadderGeometry.railRadius;
    for (final rail in CloudLadderGeometry.rails) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(r(rail), const Radius.circular(rr * 1.0)), fill);
    }
    for (final rung in CloudLadderGeometry.rungs) {
      canvas.drawRect(r(rung), fill);
    }
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CloudLadderPainter old) =>
      old.foreground != foreground ||
      old.background != background ||
      old.cornerRadius != cornerRadius ||
      old.glyphWidthRatio != glyphWidthRatio;
}
